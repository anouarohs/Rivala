import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/demo/demo_fixtures.dart';
import 'package:rivala/core/demo/demo_mode.dart';
import 'package:rivala/core/models/chat_message.dart';
import 'package:rivala/core/models/chat_message_pin.dart';
import 'package:rivala/core/models/chat_room.dart';
import 'package:rivala/core/models/coin_drop.dart';
import 'package:rivala/core/models/reaction_boost.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ─── Repository ───────────────────────────────────────────────────────────────

class ChatRepository {
  ChatRepository(this._client);

  final SupabaseClient _client;

  // ── Rooms ──────────────────────────────────────────────────────────────────

  /// All active permanent rooms (general, country, regional, league, transverse).
  Future<List<ChatRoom>> getPermanentRooms() async {
    final response = await _client
        .from('chat_rooms')
        .select()
        .eq('is_active', true)
        .eq('is_archived', false)
        .inFilter('type', [
      'general',
      'country',
      'regional',
      'league',
      'transverse',
    ]).order('created_at', ascending: true);

    return (response as List<dynamic>)
        .map((r) => ChatRoom.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  /// All active match rooms (sorted by created_at desc — most recent first).
  Future<List<ChatRoom>> getMatchRooms() async {
    final response = await _client
        .from('chat_rooms')
        .select()
        .eq('is_active', true)
        .eq('is_archived', false)
        .eq('type', 'match')
        .order('created_at', ascending: false)
        .limit(20);

    return (response as List<dynamic>)
        .map((r) => ChatRoom.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  /// Fetch a single room by scope key (e.g. 'general_fr', 'country_MA').
  Future<ChatRoom?> getRoomByScope(String scope) async {
    final response = await _client
        .from('chat_rooms')
        .select()
        .eq('scope', scope)
        .eq('is_active', true)
        .maybeSingle();

    if (response == null) return null;
    return ChatRoom.fromJson(response);
  }

  /// Fetch a single room by id.
  Future<ChatRoom?> getRoomById(String roomId) async {
    final response = await _client
        .from('chat_rooms')
        .select()
        .eq('id', roomId)
        .maybeSingle();

    if (response == null) return null;
    return ChatRoom.fromJson(response);
  }

  /// Fetch the chat room linked to a match (S74.4 — embedded preview).
  /// Returns null when no room exists yet (the `create-match-room` EF
  /// hasn't fired). Never throws — the UI falls back to a "Join the
  /// match chat" CTA on null.
  Future<ChatRoom?> getRoomByMatch(String matchId) async {
    if (matchId.isEmpty) return null;
    try {
      final response = await _client
          .from('chat_rooms')
          .select()
          .eq('match_id', matchId)
          .eq('is_active', true)
          .maybeSingle();
      if (response == null) return null;
      return ChatRoom.fromJson(response);
    } on Object {
      return null;
    }
  }

  // ── Messages ───────────────────────────────────────────────────────────────

  /// Last [limit] messages for a room, with author profile joined.
  /// Returns oldest→newest so list can be reversed for chat display.
  Future<List<ChatMessage>> getMessages(
    String roomId, {
    int limit = 50,
    String? beforeId,
  }) async {
    var query = _client.from('chat_messages').select('''
          id, room_id, user_id, content, type, reply_to_id,
          is_flagged, is_deleted, moderation_result, created_at,
          profiles:user_id (
            username,
            avatar_url,
            role,
            premium_until,
            country_code,
            division,
            club:club_id (
              name,
              short_name,
              logo_url
            )
          )
        ''').eq('room_id', roomId);

    if (beforeId != null) {
      // cursor-based pagination — not used in MVP but wired
      query = query.lt('id', beforeId);
    }

    final response =
        await query.order('created_at', ascending: false).limit(limit);

    final blockedIds = await getBlockedUserIds();
    final messages = (response as List<dynamic>).where((r) {
      final row = r as Map<String, dynamic>;
      return !blockedIds.contains(row['user_id']);
    }).map((r) {
      final row = r as Map<String, dynamic>;
      final profile = row['profiles'] as Map<String, dynamic>?;
      final club = profile?['club'] as Map<String, dynamic>?;
      return ChatMessage.fromJson({
        ...row,
        'author_username': profile?['username'],
        'author_avatar_url': profile?['avatar_url'],
        'author_role': profile?['role'],
        'author_premium_until': profile?['premium_until'],
        'author_country': profile?['country_code'],
        'author_club': club?['short_name'] ?? club?['name'],
        'metadata': _mergeAuthorMetadata(
          row['metadata'],
          division: profile?['division'] as String?,
          clubBadgeUrl: club?['logo_url'] as String?,
        ),
      });
    }).toList();

    // Reverse so oldest is first (natural chat order)
    return messages.reversed.toList();
  }

  /// Realtime stream of new messages for a room.
  Stream<ChatMessage> watchNewMessages(String roomId) {
    final controller = StreamController<ChatMessage>.broadcast();

    final channel = _client
        .channel('chat:$roomId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'chat_messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'room_id',
            value: roomId,
          ),
          callback: (payload) {
            final newRecord = payload.newRecord;
            if (newRecord.isEmpty) return;
            // Enrich profile data asynchronously
            _enrichAndEmit(newRecord, controller);
          },
        )
        .subscribe();

    controller.onCancel = () {
      _client.removeChannel(channel);
      unawaited(controller.close());
    };

    return controller.stream;
  }

  Future<void> _enrichAndEmit(
    Map<String, dynamic> row,
    StreamController<ChatMessage> controller,
  ) async {
    try {
      final userId = row['user_id'] as String?;
      if (userId == null) return;

      final profile = await _client.from('profiles').select('''
            username,
            avatar_url,
            role,
            premium_until,
            country_code,
            division,
            club:club_id (
              name,
              short_name,
              logo_url
            )
          ''').eq('id', userId).maybeSingle();

      if (!controller.isClosed) {
        final club = profile?['club'] as Map<String, dynamic>?;
        controller.add(
          ChatMessage.fromJson({
            ...row,
            'author_username': profile?['username'],
            'author_avatar_url': profile?['avatar_url'],
            'author_role': profile?['role'],
            'author_premium_until': profile?['premium_until'],
            'author_country': profile?['country_code'],
            'author_club': club?['short_name'] ?? club?['name'],
            'metadata': _mergeAuthorMetadata(
              row['metadata'],
              division: profile?['division'] as String?,
              clubBadgeUrl: club?['logo_url'] as String?,
            ),
          }),
        );
      }
    } on Object {
      // Emit without profile enrichment on failure
      if (!controller.isClosed) {
        controller.add(ChatMessage.fromJson(row));
      }
    }
  }

  // ── Send message ───────────────────────────────────────────────────────────

  Future<ChatMessage> sendMessage({
    required String roomId,
    required String content,
    String? replyToId,
    String type = 'text',
    Map<String, dynamic>? metadata,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('not_authenticated');

    final response = await _client.from('chat_messages').insert({
      'room_id': roomId,
      'user_id': userId,
      'content': content,
      'type': type,
      if (replyToId != null) 'reply_to_id': replyToId,
      if (metadata != null) 'metadata': metadata,
    }).select('''
          id, room_id, user_id, content, type, reply_to_id, metadata,
          is_flagged, is_deleted, created_at,
          profiles:user_id (
            username,
            avatar_url,
            role,
            country_code,
            division,
            club:club_id (
              name,
              short_name,
              logo_url
            )
          )
        ''').single();

    final profile = response['profiles'] as Map<String, dynamic>?;
    final club = profile?['club'] as Map<String, dynamic>?;
    return ChatMessage.fromJson({
      ...response,
      'author_username': profile?['username'],
      'author_avatar_url': profile?['avatar_url'],
      'author_role': profile?['role'],
      'author_country': profile?['country_code'],
      'author_club': club?['short_name'] ?? club?['name'],
      'metadata': _mergeAuthorMetadata(
        response['metadata'],
        division: profile?['division'] as String?,
        clubBadgeUrl: club?['logo_url'] as String?,
      ),
    });
  }

  // ── Soft delete ─────────────────────────────────────────────────────────────

  Future<void> deleteMessage(String messageId, DateTime createdAt) async {
    await _client
        .from('chat_messages')
        .update({'is_deleted': true})
        .eq('id', messageId)
        .eq('created_at', createdAt.toIso8601String());
  }

  // ── Reactions ──────────────────────────────────────────────────────────────

  /// Reaction counts for a set of message ids.
  Future<Map<String, Map<String, int>>> getReactionCounts(
    List<String> messageIds,
  ) async {
    if (messageIds.isEmpty) return {};

    final response = await _client
        .from('chat_reactions')
        .select('message_id, reaction')
        .inFilter('message_id', messageIds);

    final result = <String, Map<String, int>>{};
    for (final row in response as List<dynamic>) {
      final msgId = row['message_id'] as String;
      final reaction = row['reaction'] as String;
      result.putIfAbsent(msgId, () => {});
      result[msgId]![reaction] = (result[msgId]![reaction] ?? 0) + 1;
    }
    return result;
  }

  /// My reactions in a room (to show toggle state).
  Future<Set<String>> getMyReactionsForMessages(
    List<String> messageIds,
  ) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null || messageIds.isEmpty) return {};

    final response = await _client
        .from('chat_reactions')
        .select('message_id, reaction')
        .eq('user_id', userId)
        .inFilter('message_id', messageIds);

    return {
      for (final row in response as List<dynamic>)
        '${row['message_id']}:${row['reaction']}',
    };
  }

  Future<void> addReaction({
    required String messageId,
    required DateTime messageCreatedAt,
    required String roomId,
    required String reaction,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    await _client.from('chat_reactions').upsert({
      'message_id': messageId,
      'message_created_at': messageCreatedAt.toIso8601String(),
      'room_id': roomId,
      'user_id': userId,
      'reaction': reaction,
    });
  }

  Future<void> removeReaction({
    required String messageId,
    required String reaction,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    await _client
        .from('chat_reactions')
        .delete()
        .eq('message_id', messageId)
        .eq('user_id', userId)
        .eq('reaction', reaction);
  }

  // â”€â”€ Pins â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Future<ReactionBoost?> getActiveReactionBoost(String roomId) async {
    final response = await _client
        .from('v_active_reaction_boosts')
        .select()
        .eq('room_id', roomId)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    if (response == null) return null;
    return ReactionBoost.fromJson(response);
  }

  Stream<ReactionBoost?> watchActiveReactionBoost(String roomId) {
    // ignore: close_sinks - closed in onCancel after removing the realtime channel.
    final controller = StreamController<ReactionBoost?>.broadcast();

    Future<void> refresh() async {
      try {
        final boost = await getActiveReactionBoost(roomId);
        if (!controller.isClosed) controller.add(boost);
      } on Object {
        if (!controller.isClosed) controller.add(null);
      }
    }

    final channel = _client
        .channel('reaction-boost:$roomId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'reaction_boosts',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'room_id',
            value: roomId,
          ),
          callback: (_) => unawaited(refresh()),
        )
        .subscribe();

    unawaited(refresh());

    controller.onCancel = () {
      _client.removeChannel(channel);
    };

    return controller.stream;
  }

  Future<ReactionBoostAwardResult> awardReactionBoost({
    required String roomId,
    required String messageId,
    required DateTime messageCreatedAt,
    required String reaction,
  }) async {
    final response = await _client.functions.invoke(
      'award-reaction-boost',
      body: {
        'room_id': roomId,
        'message_id': messageId,
        'message_created_at': messageCreatedAt.toIso8601String(),
        'reaction': reaction,
      },
    );

    final data = response.data;
    if (data is Map) {
      return ReactionBoostAwardResult.fromJson(data.cast<String, dynamic>());
    }
    return const ReactionBoostAwardResult(
      awarded: false,
      coinsAwarded: 0,
      position: 0,
      reason: 'empty_response',
    );
  }

  Future<CoinDrop?> getActiveCoinDrop(String roomId) async {
    final response = await _client
        .from('v_active_coin_drops')
        .select()
        .eq('room_id', roomId)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    if (response == null) return null;
    return CoinDrop.fromJson(response);
  }

  Stream<CoinDrop?> watchActiveCoinDrop(String roomId) {
    // ignore: close_sinks - closed in onCancel after removing the realtime channel.
    final controller = StreamController<CoinDrop?>.broadcast();

    Future<void> refresh() async {
      try {
        final drop = await getActiveCoinDrop(roomId);
        if (!controller.isClosed) controller.add(drop);
      } on Object {
        if (!controller.isClosed) controller.add(null);
      }
    }

    final channel = _client
        .channel('coin-drop:$roomId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'coin_drops',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'room_id',
            value: roomId,
          ),
          callback: (_) => unawaited(refresh()),
        )
        .subscribe();

    unawaited(refresh());

    controller.onCancel = () {
      _client.removeChannel(channel);
    };

    return controller.stream;
  }

  Future<CoinDropClaimResult> claimCoinDrop({
    required String roomId,
    required String messageId,
    required DateTime messageCreatedAt,
    required String reaction,
  }) async {
    final response = await _client.rpc<dynamic>(
      'claim_coin_drop_v1',
      params: {
        'p_room_id': roomId,
        'p_message_id': messageId,
        'p_message_created_at': messageCreatedAt.toIso8601String(),
        'p_reaction': reaction,
      },
    );

    if (response is Map) {
      return CoinDropClaimResult.fromJson(response.cast<String, dynamic>());
    }
    return const CoinDropClaimResult(
      claimed: false,
      coinsAwarded: 0,
      position: 0,
      reason: 'empty_response',
    );
  }

  Future<List<PinnedChatMessage>> getActivePins(String roomId) async {
    final response = await _client
        .from('v_active_chat_message_pins')
        .select()
        .eq('room_id', roomId)
        .order('expires_at');

    return (response as List<dynamic>)
        .map((row) => PinnedChatMessage.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Stream<List<PinnedChatMessage>> watchActivePins(String roomId) {
    // ignore: close_sinks - closed in onCancel after removing the realtime channel.
    final controller = StreamController<List<PinnedChatMessage>>.broadcast();

    Future<void> refresh() async {
      try {
        final pins = await getActivePins(roomId);
        if (!controller.isClosed) controller.add(pins);
      } on Object {
        if (!controller.isClosed) controller.add(const <PinnedChatMessage>[]);
      }
    }

    final channel = _client
        .channel('chat-pins:$roomId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'chat_message_pins',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'room_id',
            value: roomId,
          ),
          callback: (_) => unawaited(refresh()),
        )
        .subscribe();

    unawaited(refresh());

    controller.onCancel = () {
      _client.removeChannel(channel);
    };

    return controller.stream;
  }

  Future<ChatPinPurchaseResult> pinMessage({
    required String roomId,
    required String messageId,
    required DateTime messageCreatedAt,
    required ChatPinTier tier,
  }) async {
    try {
      final response = await _client.rpc<dynamic>(
        'pin_message_v1',
        params: {
          'p_room_id': roomId,
          'p_message_id': messageId,
          'p_message_created_at': messageCreatedAt.toIso8601String(),
          'p_tier': tier.code,
        },
      );
      return ChatPinPurchaseResult.fromJson(
        (response as Map).cast<String, dynamic>(),
      );
    } on PostgrestException catch (e) {
      throw ChatPinException(e.message, e.details?.toString());
    }
  }

  Future<void> unpinMessage(String pinId) async {
    try {
      await _client.rpc<dynamic>(
        'unpin_message_v1',
        params: {'p_pin_id': pinId},
      );
    } on PostgrestException catch (e) {
      throw ChatPinException(e.message, e.details?.toString());
    }
  }

  // ── Presence ───────────────────────────────────────────────────────────────

  /// Returns a [RealtimeChannel] with presence tracking.
  /// Caller is responsible for calling [channel.subscribe()] and tracking.
  RealtimeChannel createPresenceChannel(String roomId) {
    final userId = _client.auth.currentUser?.id ?? 'anon';
    final channel = _client.channel(
      'presence:$roomId',
      opts: const RealtimeChannelConfig(ack: true),
    );

    channel.subscribe((status, _) {
      if (status == RealtimeSubscribeStatus.subscribed) {
        channel.track({
          'user_id': userId,
          'joined_at': DateTime.now().toIso8601String(),
          'is_typing': false,
        });
      }
    });

    return channel;
  }

  /// Broadcast typing status to the room.
  Future<void> updateTypingStatus(
    RealtimeChannel channel, {
    required bool isTyping,
  }) async {
    final userId = _client.auth.currentUser?.id ?? 'anon';
    await channel.track({
      'user_id': userId,
      'is_typing': isTyping,
      'joined_at': DateTime.now().toIso8601String(),
    });
  }

  // ── Report ─────────────────────────────────────────────────────────────────

  /// File a moderation report against a chat message.
  ///
  /// `reason` must match the moderation_reports CHECK list:
  /// `spam | harassment | gambling_ad | hate_speech | scam | inappropriate | other`.
  /// Throws on auth/network failure so the UI can surface an error.
  Future<void> reportMessage({
    required String messageId,
    required String reason,
    String? detail,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw ChatException('not_authenticated');
    }
    await _client.from('moderation_reports').insert({
      'reporter_id': userId,
      'target_type': 'message',
      'target_id': messageId,
      'reason': reason,
      if (detail != null && detail.isNotEmpty) 'detail': detail,
    });
  }

  // ── Block / unblock ────────────────────────────────────────────────────────

  /// Block another user. Hides their messages and prevents them from
  /// surfacing in feeds. Idempotent — calling twice is a no-op.
  Future<void> blockUser(String blockedUserId) async {
    await _client.rpc<void>(
      'block_user_v1',
      params: {'p_blocked': blockedUserId},
    );
  }

  /// Reverse a previous block.
  Future<void> unblockUser(String blockedUserId) async {
    await _client.rpc<void>(
      'unblock_user_v1',
      params: {'p_blocked': blockedUserId},
    );
  }

  /// Set of user ids that the current user has blocked.
  Future<Set<String>> getBlockedUserIds() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return const {};
    final response = await _client
        .from('blocked_users')
        .select('blocked_id')
        .eq('blocker_id', userId);
    return {
      for (final row in response as List<dynamic>)
        (row as Map<String, dynamic>)['blocked_id'] as String,
    };
  }
}

Map<String, dynamic>? _mergeAuthorMetadata(
  dynamic rawMetadata, {
  String? division,
  String? clubBadgeUrl,
}) {
  final metadata = <String, dynamic>{};

  if (rawMetadata is Map) {
    metadata.addAll(rawMetadata.cast<String, dynamic>());
  }
  if (division != null && division.isNotEmpty) {
    metadata['division'] = division;
  }
  if (clubBadgeUrl != null && clubBadgeUrl.isNotEmpty) {
    metadata['club_badge_url'] = clubBadgeUrl;
  }

  return metadata.isEmpty ? null : metadata;
}

// ─── Exception ────────────────────────────────────────────────────────────────

class ChatException implements Exception {
  ChatException(this.message);
  final String message;

  @override
  String toString() => message;
}

// ─── Providers ────────────────────────────────────────────────────────────────

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(ref.watch(supabaseClientProvider));
});

/// All permanent chat rooms
// S118 — demo wiring: the Social tab showed an empty room list in
// LOCAL_VIEW. `groupedRoomsProvider` below derives from this one, so both
// fill from a single branch.
final permanentRoomsProvider = FutureProvider<List<ChatRoom>>((ref) {
  return ref.demoData(
    demo: () => DemoFixtures.chatRooms,
    live: () => ref.watch(chatRepositoryProvider).getPermanentRooms(),
  );
});

/// Rooms grouped by type for the RoomsScreen
final groupedRoomsProvider =
    FutureProvider<Map<String, List<ChatRoom>>>((ref) async {
  final rooms = await ref.watch(permanentRoomsProvider.future);
  final grouped = <String, List<ChatRoom>>{};
  for (final room in rooms) {
    grouped.putIfAbsent(room.type, () => []).add(room);
  }
  return grouped;
});

/// Messages for a given room (initial fetch)
final roomMessagesProvider =
    FutureProvider.family<List<ChatMessage>, String>((ref, roomId) {
  return ref.demoData(
    demo: () => DemoFixtures.messagesForRoom(roomId),
    live: () => ref.watch(chatRepositoryProvider).getMessages(roomId),
  );
});

/// Match-scoped chat room (S74.4 — embedded preview). autoDispose so
/// leaving the match-detail screen frees the row state.
/// S119 — recupere un salon par son id.
///
/// `getRoomById` existait dans le repository mais n'avait aucun provider :
/// `ChatRoomScreen` recevait le salon en `extra` de go_router, et rendait un
/// spinner INFINI quand il etait absent — c'est-a-dire pour tout utilisateur
/// arrivant par notification push ou deep link, alors meme que les push
/// pointent sur des salons.
final roomByIdProvider =
    FutureProvider.family.autoDispose<ChatRoom?, String>((ref, roomId) {
  return ref.watch(chatRepositoryProvider).getRoomById(roomId);
});

final matchRoomProvider =
    FutureProvider.family.autoDispose<ChatRoom?, String>((ref, matchId) {
  return ref.watch(chatRepositoryProvider).getRoomByMatch(matchId);
});

/// Realtime new messages stream for a room
final newMessageStreamProvider =
    StreamProvider.family<ChatMessage, String>((ref, roomId) {
  return ref.watch(chatRepositoryProvider).watchNewMessages(roomId);
});

final activePinsProvider =
    StreamProvider.family<List<PinnedChatMessage>, String>((ref, roomId) {
  return ref.watch(chatRepositoryProvider).watchActivePins(roomId);
});

final activeReactionBoostProvider =
    StreamProvider.family<ReactionBoost?, String>((ref, roomId) {
  return ref.watch(chatRepositoryProvider).watchActiveReactionBoost(roomId);
});

final activeCoinDropProvider =
    StreamProvider.family<CoinDrop?, String>((ref, roomId) {
  return ref.watch(chatRepositoryProvider).watchActiveCoinDrop(roomId);
});

// ─── Chat Room Notifier ───────────────────────────────────────────────────────

/// Manages the live message list for a chat room:
/// - Initial load
/// - Appending realtime inserts
/// - Optimistic soft delete
/// - Reaction updates
class ChatRoomState {
  const ChatRoomState({
    this.messages = const [],
    this.isLoading = true,
    this.error,
    this.onlineCount = 0,
    this.typingUsers = const {},
    this.isSending = false,
  });

  final List<ChatMessage> messages;
  final bool isLoading;
  final String? error;
  final int onlineCount;
  final Set<String> typingUsers; // IDs/Usernames of people typing
  final bool isSending;

  ChatRoomState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? error,
    int? onlineCount,
    Set<String>? typingUsers,
    bool? isSending,
  }) {
    return ChatRoomState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      onlineCount: onlineCount ?? this.onlineCount,
      typingUsers: typingUsers ?? this.typingUsers,
      isSending: isSending ?? this.isSending,
    );
  }
}

class ChatRoomNotifier extends StateNotifier<ChatRoomState> {
  ChatRoomNotifier(this._repo, this._roomId) : super(const ChatRoomState()) {
    _init();
  }

  final ChatRepository _repo;
  final String _roomId;
  StreamSubscription<ChatMessage>? _msgSub;
  RealtimeChannel? _presenceChannel;
  Timer? _typingTimer;
  Set<String> _blockedIds = const {};

  Future<void> _init() async {
    try {
      _blockedIds = await _repo.getBlockedUserIds();
      final messages = await _repo.getMessages(_roomId);
      state = state.copyWith(messages: messages, isLoading: false);
    } on Object catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }

    // Subscribe to realtime new messages
    _msgSub = _repo.watchNewMessages(_roomId).listen((msg) {
      // Drop messages from blocked users (App Review 1.2 UGC compliance).
      if (_blockedIds.contains(msg.userId)) return;
      // Avoid duplicate if optimistic insert already added it
      final exists = state.messages.any((m) => m.id == msg.id);
      if (!exists) {
        state = state.copyWith(
          messages: [...state.messages, msg],
        );
      }
    });

    // Presence
    _presenceChannel = _repo.createPresenceChannel(_roomId);
    _presenceChannel!.onPresenceSync((_) {
      final presenceState = _presenceChannel!.presenceState();
      final count = presenceState.length;

      final typing = <String>{};
      for (final presence in presenceState) {
        for (final payload in (presence as dynamic).payloads as List) {
          if (payload['is_typing'] == true) {
            typing.add(payload['user_id'] as String);
          }
        }
      }

      state = state.copyWith(onlineCount: count, typingUsers: typing);
    });
  }

  /// Update typing status with a debounce/auto-stop
  void setTyping({required bool isTyping}) {
    if (_presenceChannel == null) return;

    _repo.updateTypingStatus(_presenceChannel!, isTyping: isTyping);

    if (isTyping) {
      _typingTimer?.cancel();
      _typingTimer = Timer(const Duration(seconds: 3), () {
        setTyping(isTyping: false);
      });
    }
  }

  Future<void> sendMessage(
    String content, {
    String? replyToId,
    String type = 'text',
    Map<String, dynamic>? metadata,
  }) async {
    if (content.trim().isEmpty && metadata == null) return;
    state = state.copyWith(isSending: true);

    setTyping(isTyping: false);

    try {
      final msg = await _repo.sendMessage(
        roomId: _roomId,
        content: content.trim(),
        replyToId: replyToId,
        type: type,
        metadata: metadata,
      );
      // Optimistic: add to list (realtime will also arrive, deduplicated)
      final exists = state.messages.any((m) => m.id == msg.id);
      if (!exists) {
        state = state.copyWith(
          messages: [...state.messages, msg],
          isSending: false,
        );
      } else {
        state = state.copyWith(isSending: false);
      }
    } on Object catch (e) {
      state = state.copyWith(isSending: false, error: e.toString());
    }
  }

  /// Block a user and remove their messages from the live list.
  Future<void> blockUser(String blockedUserId) async {
    await _repo.blockUser(blockedUserId);
    _blockedIds = {..._blockedIds, blockedUserId};
    state = state.copyWith(
      messages: state.messages.where((m) => m.userId != blockedUserId).toList(),
    );
  }

  Future<void> deleteMessage(String messageId, DateTime createdAt) async {
    // Optimistic update
    state = state.copyWith(
      messages: state.messages.map((m) {
        return m.id == messageId ? m.copyWith(isDeleted: true) : m;
      }).toList(),
    );
    try {
      await _repo.deleteMessage(messageId, createdAt);
    } on Object {
      // Revert on failure
      state = state.copyWith(
        messages: state.messages.map((m) {
          return m.id == messageId ? m.copyWith(isDeleted: false) : m;
        }).toList(),
      );
    }
  }

  Future<void> toggleReaction({
    required String messageId,
    required DateTime messageCreatedAt,
    required String reaction,
    required bool currentlyReacted,
  }) async {
    if (currentlyReacted) {
      await _repo.removeReaction(
        messageId: messageId,
        reaction: reaction,
      );
    } else {
      await _repo.addReaction(
        messageId: messageId,
        messageCreatedAt: messageCreatedAt,
        roomId: _roomId,
        reaction: reaction,
      );
    }
    // Reload reactions for this message (simple approach for MVP)
    final counts = await _repo.getReactionCounts([messageId]);
    final newReactions = counts[messageId] ?? {};
    state = state.copyWith(
      messages: state.messages.map((m) {
        return m.id == messageId ? m.copyWith(reactions: newReactions) : m;
      }).toList(),
    );
  }

  @override
  void dispose() {
    _msgSub?.cancel();
    if (_presenceChannel != null) {
      _repo._client.removeChannel(_presenceChannel!);
    }
    super.dispose();
  }
}

final chatRoomNotifierProvider = StateNotifierProvider.autoDispose
    .family<ChatRoomNotifier, ChatRoomState, String>((ref, roomId) {
  final repo = ref.watch(chatRepositoryProvider);
  return ChatRoomNotifier(repo, roomId);
});
