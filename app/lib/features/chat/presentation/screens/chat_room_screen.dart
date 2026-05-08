import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/chat_message.dart';
import 'package:rivala/core/models/chat_message_pin.dart';
import 'package:rivala/core/models/chat_room.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/admin/data/moderation_repository.dart';
import 'package:rivala/features/chat/data/chat_repository.dart';
import 'package:rivala/features/chat/presentation/widgets/coin_drop_banner.dart';
import 'package:rivala/features/chat/presentation/widgets/emoji_rain_effect.dart';
import 'package:rivala/features/chat/presentation/widgets/pin_message_sheet.dart';
import 'package:rivala/features/chat/presentation/widgets/pinned_messages_strip.dart';
import 'package:rivala/features/chat/presentation/widgets/reaction_boost_banner.dart';
import 'package:rivala/features/chat/presentation/widgets/shared_content_bubble.dart';
import 'package:rivala/features/chat/presentation/widgets/voice_room_action.dart';
import 'package:rivala/features/stands/presentation/widgets/stand_widgets.dart';
import 'package:rivala/shared/dopamine/haptic.dart';
import 'package:rivala/shared/widgets/floating_reward_overlay.dart';

// ─── Screen ───────────────────────────────────────────────────────────────────

class ChatRoomScreen extends ConsumerStatefulWidget {
  const ChatRoomScreen({required this.roomId, super.key, this.room});

  final String roomId;
  final ChatRoom? room;

  @override
  ConsumerState<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends ConsumerState<ChatRoomScreen> {
  final _scrollController = ScrollController();
  final _inputController = TextEditingController();
  final _inputFocus = FocusNode();

  ChatMessage? _replyTo;
  String? _rainEmoji;
  final Set<String> _announcedCoinDropIds = {};

  @override
  void initState() {
    super.initState();
    _inputController.addListener(_handleInputChanged);
  }

  @override
  void dispose() {
    _inputController.removeListener(_handleInputChanged);
    _scrollController.dispose();
    _inputController.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  void _handleInputChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _send() async {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;

    unawaited(HapticFeedback.selectionClick());
    _inputController.clear();
    final replyId = _replyTo?.id;
    setState(() => _replyTo = null);

    await ref
        .read(chatRoomNotifierProvider(widget.roomId).notifier)
        .sendMessage(text, replyToId: replyId);

    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  @override
  Widget build(BuildContext context) {
    // Logic to handle missing room during deep linking
    final room = widget.room;
    if (room == null) {
      // In a real app, I'd fetch it here. For MVP, we need a room object for UI.
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final state = ref.watch(chatRoomNotifierProvider(room.id));
    final activePins = ref.watch(activePinsProvider(room.id)).valueOrNull ??
        const <PinnedChatMessage>[];
    final activeReactionBoost =
        ref.watch(activeReactionBoostProvider(room.id)).valueOrNull;
    final activeCoinDrop =
        ref.watch(activeCoinDropProvider(room.id)).valueOrNull;
    final currentUserId = ref.read(currentUserProvider)?.id;

    ref.listen<ChatRoomState>(
      chatRoomNotifierProvider(room.id),
      (prev, next) {
        if (prev != null && next.messages.length > prev.messages.length) {
          final newMsg = next.messages.last;
          _checkEmojiRain(newMsg.content);
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _scrollToBottom());
        }
      },
    );

    ref.listen(
      activeCoinDropProvider(room.id),
      (_, next) {
        final drop = next.valueOrNull;
        if (drop == null || _announcedCoinDropIds.contains(drop.id)) return;
        _announcedCoinDropIds.add(drop.id);
        ref.read(analyticsServiceProvider).track(
          AnalyticsEvents.boostCoinDropAnnounced,
          props: {
            'room_id': room.id,
            'drop_id': drop.id,
            'coins': drop.rewardCoins,
            'max_claims': drop.maxClaims,
          },
        );
        unawaited(Haptic.trigger(DopamineHaptic.gain));
      },
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _AppBar(
        room: room,
        onlineCount: state.onlineCount,
      ),
      body: Column(
        children: [
          // Pinned Sponsor Stand
          StandChatPin(zone: 'chat_room_pin_${room.scope.split('_').last}'),

          // Voice Action Banner (UHD Feature Flagged - Bug #4)
          if (ref
                  .watch(featureFlagProvider('voice_rooms_enabled'))
                  .valueOrNull ==
              'true')
            VoiceRoomAction(roomId: room.id),

          PinnedMessagesStrip(
            pins: activePins,
            onPinTap: (pin) {
              ref.read(analyticsServiceProvider).track(
                AnalyticsEvents.chatPinnedMessageTapped,
                props: {
                  'room_id': room.id,
                  'pin_id': pin.id,
                  'tier': pin.tier.code,
                },
              );
              _showPinnedMessage(pin);
            },
          ),

          if (activeReactionBoost != null)
            ReactionBoostBanner(boost: activeReactionBoost),

          if (activeCoinDrop != null) CoinDropBanner(drop: activeCoinDrop),

          // Message list
          Expanded(
            child: Stack(
              children: [
                if (state.isLoading)
                  const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                else
                  _MessageList(
                    messages: state.messages,
                    currentUserId: currentUserId,
                    roomId: room.id,
                    scrollController: _scrollController,
                    onReply: (msg) {
                      setState(() => _replyTo = msg);
                      _inputFocus.requestFocus();
                    },
                  ),
                if (_rainEmoji != null)
                  EmojiRainEffect(
                    emoji: _rainEmoji!,
                    onFinished: () => setState(() => _rainEmoji = null),
                  ),
              ],
            ),
          ),

          // Typing Indicator Overlay
          if (state.typingUsers.isNotEmpty)
            _TypingIndicator(typingUsers: state.typingUsers, roomId: room.id),

          // Lounge write restriction banner
          if (room.isLounge) const _LoungeRestrictedBanner(),

          // Reply preview
          if (_replyTo != null)
            _ReplyPreview(
              message: _replyTo!,
              onClose: () => setState(() => _replyTo = null),
            ),

          // Input bar (hidden for archived rooms)
          if (!room.isArchived && !room.isLounge)
            _InputBar(
              controller: _inputController,
              focusNode: _inputFocus,
              hasText: _inputController.text.trim().isNotEmpty,
              isSending: state.isSending,
              onSend: _send,
              onChanged: (val) {
                ref
                    .read(chatRoomNotifierProvider(room.id).notifier)
                    .setTyping(isTyping: val.isNotEmpty);
              },
            ),
        ],
      ),
    );
  }

  void _checkEmojiRain(String content) {
    // Only trigger on explicit goal keywords — not on reconnect or generic messages
    final lower = content.toLowerCase();
    final isGoal = lower.contains('⚽') ||
        (lower.contains('but') && lower.length < 20) ||
        (lower.contains('goal') && lower.length < 20);
    if (isGoal) {
      setState(() => _rainEmoji = '⚽');
    } else if (lower.contains('🎯')) {
      setState(() => _rainEmoji = '🎯');
    }
  }

  void _showPinnedMessage(PinnedChatMessage pin) {
    final currentUserId = ref.read(currentUserProvider)?.id;
    final canUnpin = currentUserId != null && pin.pinnedBy == currentUserId;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                pin.authorUsername ?? 'Rivala',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                pin.messageContent.isEmpty ? '-' : pin.messageContent,
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (canUnpin)
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        unawaited(_unpinPinnedMessage(pin));
                      },
                      icon: const Icon(Icons.push_pin_outlined, size: 18),
                      label: Text('chat.pin.unpin'.tr()),
                    ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    icon: const Icon(Icons.check, size: 18),
                    label: Text('common.close'.tr()),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _unpinPinnedMessage(PinnedChatMessage pin) async {
    try {
      await ref.read(chatRepositoryProvider).unpinMessage(pin.id);
      ref.read(analyticsServiceProvider).track(
        AnalyticsEvents.chatPinEarlyUnpin,
        props: {
          'room_id': pin.roomId,
          'pin_id': pin.id,
          'tier': pin.tier.code,
        },
      );
      unawaited(Haptic.trigger(DopamineHaptic.micro));
      ref.invalidate(activePinsProvider(pin.roomId));
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('chat.action_failed'.tr()),
            backgroundColor: AppColors.surface3,
          ),
        );
      }
    }
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator({required this.typingUsers, required this.roomId});
  final Set<String> typingUsers;
  final String roomId;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      alignment: Alignment.centerLeft,
      child: Text(
        '${typingUsers.length} Rivala ${typingUsers.length > 1 ? 'écrivent' : 'écrit'}...',
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 10,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}

// ─── AppBar ───────────────────────────────────────────────────────────────────

class _AppBar extends StatelessWidget implements PreferredSizeWidget {
  const _AppBar({required this.room, required this.onlineCount});

  final ChatRoom room;
  final int onlineCount;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.surface2,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new,
          color: AppColors.foreground,
          size: 18,
        ),
        onPressed: () => context.pop(),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.getLocalizedChatRoomName(room),
            style: const TextStyle(
              color: AppColors.foreground,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          if (onlineCount > 0)
            Text(
              'chat.online_count'.tr(namedArgs: {'count': '$onlineCount'}),
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 10,
                fontFamily: 'JetBrainsMono',
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
        ],
      ),
      actions: const [],
    );
  }
}

// ─── Message list ─────────────────────────────────────────────────────────────

class _MessageList extends StatelessWidget {
  const _MessageList({
    required this.messages,
    required this.currentUserId,
    required this.roomId,
    required this.scrollController,
    required this.onReply,
  });

  final List<ChatMessage> messages;
  final String? currentUserId;
  final String roomId;
  final ScrollController scrollController;
  final ValueChanged<ChatMessage> onReply;

  @override
  Widget build(BuildContext context) {
    if (messages.isEmpty) {
      return Center(
        child: Text(
          'chat.no_messages'.tr(),
          style:
              const TextStyle(color: AppColors.mutedForeground, fontSize: 14),
        ),
      );
    }

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final msg = messages[index];

        // Date divider
        final showDate = index == 0 ||
            !_sameDay(messages[index - 1].createdAt, msg.createdAt);

        return Column(
          children: [
            if (showDate) _DateDivider(date: msg.createdAt),
            if (msg.isSystem)
              _SystemMessage(content: msg.content)
            else if (msg.isRichMessage)
              SharedContentBubble(message: msg)
            else
              _MessageBubble(
                message: msg,
                isOwn: msg.userId == currentUserId,
                roomId: roomId,
                onReply: () => onReply(msg),
              ),
          ],
        );
      },
    );
  }

  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

// ─── Message bubble ───────────────────────────────────────────────────────────

class _MessageBubble extends ConsumerWidget {
  const _MessageBubble({
    required this.message,
    required this.isOwn,
    required this.roomId,
    required this.onReply,
  });

  final ChatMessage message;
  final bool isOwn;
  final String roomId;
  final VoidCallback onReply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metadata = message.metadata ?? const <String, dynamic>{};
    final clubBadgeUrl = metadata['club_badge_url'] as String?;
    final userDivision = metadata['division'] as String?;

    if (message.isDeleted) {
      return _DeletedMessage(isOwn: isOwn);
    }

    return GestureDetector(
      onLongPress: () {
        HapticFeedback.selectionClick();
        _showMessageMenu(context, ref);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isOwn) ...[
              _Avatar(
                username: message.authorUsername,
                avatarUrl: message.authorAvatarUrl,
                role: message.authorRole,
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment:
                    isOwn ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  // Author + time
                  if (!isOwn)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: AppColors.divisionColor(userDivision),
                              shape: BoxShape.circle,
                            ),
                          ),
                          Text(
                            message.authorUsername ?? 'Utilisateur',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.foreground,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              fontFamily: 'Inter',
                            ),
                          ),
                          if (clubBadgeUrl != null) ...[
                            const SizedBox(width: 5),
                            CachedNetworkImage(
                              imageUrl: clubBadgeUrl,
                              width: 16,
                              height: 16,
                              memCacheWidth: 80,
                              maxWidthDiskCache: 160,
                              fadeInDuration: const Duration(milliseconds: 200),
                              placeholder: (_, __) =>
                                  const SizedBox(width: 16, height: 16),
                              errorWidget: (_, __, ___) =>
                                  const SizedBox(width: 16, height: 16),
                            ),
                          ],
                          if (message.authorCountry != null) ...[
                            const SizedBox(width: 4),
                            Text(
                              _countryFlag(message.authorCountry!),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                          const SizedBox(width: 6),
                          Text(
                            _formatTime(message.createdAt),
                            style: const TextStyle(
                              color: AppColors.mutedForeground,
                              fontSize: 10,
                              fontFamily: 'JetBrainsMono',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Reply context
                  if (message.replyToId != null &&
                      message.replyToContent != null)
                    _ReplyContext(
                      author: message.replyToAuthor,
                      content: message.replyToContent!,
                    ),

                  // Bubble
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isOwn
                          ? AppColors.primary.withValues(alpha: 0.09)
                          : AppColors.surface3,
                      border: Border.all(
                        color: isOwn
                            ? AppColors.primary.withValues(alpha: 0.18)
                            : AppColors.border.withValues(alpha: 0.45),
                      ),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(isOwn ? 18 : 4),
                        topRight: Radius.circular(isOwn ? 4 : 18),
                        bottomLeft: const Radius.circular(18),
                        bottomRight: const Radius.circular(18),
                      ),
                    ),
                    child: Text(
                      message.content,
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontSize: 14,
                        height: 1.4,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),

                  // Reactions
                  if (message.reactions.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: _ReactionBar(
                        message: message,
                        roomId: roomId,
                      ),
                    ),
                ],
              ),
            ),
            if (isOwn) ...[
              const SizedBox(width: 8),
              _Avatar(
                username: message.authorUsername,
                avatarUrl: message.authorAvatarUrl,
                role: message.authorRole,
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showMessageMenu(BuildContext context, WidgetRef ref) {
    final currentUserId = ref.read(currentUserProvider)?.id;
    final isOwn = message.userId == currentUserId;
    final canDelete =
        isOwn && DateTime.now().difference(message.createdAt).inSeconds < 120;

    final isAdmin = ref.read(isAdminProvider).valueOrNull ?? false;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _MessageMenu(
        message: message,
        roomId: roomId,
        canDelete: canDelete,
        isAdmin: isAdmin,
        canBlock: !isOwn && message.userId.isNotEmpty,
        currentUserId: currentUserId,
        onReply: () {
          context.pop();
          onReply();
        },
        onPin: () {
          context.pop();
          unawaited(_showPinSheet(context, ref));
        },
        onDelete: canDelete || isAdmin
            ? () async {
                context.pop();
                if (isAdmin && !isOwn) {
                  await ref.read(moderationRepositoryProvider).executeAction(
                        targetType: 'message',
                        targetId: message.id,
                        actionType: 'delete',
                        reason: 'Admin moderation',
                      );
                } else {
                  await ref
                      .read(chatRoomNotifierProvider(roomId).notifier)
                      .deleteMessage(message.id, message.createdAt);
                }
              }
            : null,
        onMute: (isAdmin && !isOwn)
            ? () async {
                context.pop();
                await ref.read(moderationRepositoryProvider).executeAction(
                      targetType: 'user',
                      targetId: message.userId,
                      actionType: 'mute',
                      reason: 'Toxicity',
                    );
              }
            : null,
        onBlock: !isOwn
            ? () async {
                context.pop();
                final confirmed = await _confirmBlock(
                  context,
                  message.authorUsername,
                );
                if (!confirmed) return;
                try {
                  await ref
                      .read(chatRoomNotifierProvider(roomId).notifier)
                      .blockUser(message.userId);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('chat.blocked_success'.tr()),
                        backgroundColor: AppColors.surface3,
                      ),
                    );
                  }
                } on Object {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('chat.action_failed'.tr()),
                        backgroundColor: AppColors.surface3,
                      ),
                    );
                  }
                }
              }
            : null,
        onReport: () async {
          context.pop();
          final reason = await _pickReportReason(context);
          if (reason == null) return;
          try {
            await ref.read(chatRepositoryProvider).reportMessage(
                  messageId: message.id,
                  reason: reason,
                );
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('chat.reported_success'.tr()),
                  backgroundColor: AppColors.surface3,
                ),
              );
            }
          } on Object {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('chat.action_failed'.tr()),
                  backgroundColor: AppColors.surface3,
                ),
              );
            }
          }
        },
        onReact: (reaction) async {
          context.pop();
          unawaited(HapticFeedback.selectionClick());
          final myReactions = await ref
              .read(chatRepositoryProvider)
              .getMyReactionsForMessages([message.id]);
          final key = '${message.id}:$reaction';
          final alreadyReacted = myReactions.contains(key);
          await ref
              .read(chatRoomNotifierProvider(roomId).notifier)
              .toggleReaction(
                messageId: message.id,
                messageCreatedAt: message.createdAt,
                reaction: reaction,
                currentlyReacted: alreadyReacted,
              );
          if (!context.mounted) return;
          if (!alreadyReacted) {
            await _maybeClaimCoinDrop(context, ref, reaction);
            if (!context.mounted) return;
            await _maybeAwardReactionBoost(context, ref, reaction);
          }
        },
      ),
    );
  }

  Future<void> _maybeClaimCoinDrop(
    BuildContext context,
    WidgetRef ref,
    String reaction,
  ) async {
    try {
      final result = await ref.read(chatRepositoryProvider).claimCoinDrop(
            roomId: roomId,
            messageId: message.id,
            messageCreatedAt: message.createdAt,
            reaction: reaction,
          );
      if (!context.mounted) return;

      if (result.claimed) {
        ref.read(analyticsServiceProvider).track(
          AnalyticsEvents.boostCoinDropClaimed,
          props: {
            'room_id': roomId,
            'message_id': message.id,
            'coins': result.coinsAwarded,
            'position': result.position,
          },
        );
        FloatingRewardOverlay.show(
          context,
          amount: result.coinsAwarded,
          type: RewardType.coins,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'chat.coin_drop.toast_claimed'.tr(
                namedArgs: {'coins': result.coinsAwarded.toString()},
              ),
            ),
            backgroundColor: AppColors.surface3,
          ),
        );
      } else if (result.reason == 'drop_full') {
        ref.read(analyticsServiceProvider).track(
          AnalyticsEvents.boostCoinDropFull,
          props: {
            'room_id': roomId,
            'message_id': message.id,
          },
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('chat.coin_drop.toast_full'.tr()),
            backgroundColor: AppColors.surface3,
          ),
        );
      }
    } on Object {
      // Coin drops are opportunistic; the reaction itself should still land.
    }
  }

  Future<void> _maybeAwardReactionBoost(
    BuildContext context,
    WidgetRef ref,
    String reaction,
  ) async {
    try {
      final result = await ref.read(chatRepositoryProvider).awardReactionBoost(
            roomId: roomId,
            messageId: message.id,
            messageCreatedAt: message.createdAt,
            reaction: reaction,
          );
      if (!result.awarded || !context.mounted) return;

      ref.read(analyticsServiceProvider).track(
        AnalyticsEvents.boostReactionAwarded,
        props: {
          'room_id': roomId,
          'message_id': message.id,
          'coins': result.coinsAwarded,
          'position': result.position,
        },
      );
      ref.read(analyticsServiceProvider).track(
        AnalyticsEvents.boostPosition,
        props: {
          'room_id': roomId,
          'position_bucket': result.positionBucket,
        },
      );
      FloatingRewardOverlay.show(
        context,
        amount: result.coinsAwarded,
        type: RewardType.coins,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            (result.position == 1
                    ? 'chat.boost.toast_first'
                    : 'chat.boost.toast_awarded')
                .tr(
              namedArgs: {'coins': result.coinsAwarded.toString()},
            ),
          ),
          backgroundColor: AppColors.surface3,
        ),
      );
    } on Object {
      // Boosts are opportunistic. If the function is down or the race is lost,
      // the reaction itself should still feel successful.
    }
  }

  Future<void> _showPinSheet(BuildContext context, WidgetRef ref) async {
    final analytics = ref.read(analyticsServiceProvider);
    analytics.track(
      AnalyticsEvents.chatPinSheetOpened,
      props: {
        'room_id': roomId,
        'message_id': message.id,
      },
    );
    unawaited(Haptic.trigger(DopamineHaptic.micro));

    final repo = ref.read(chatRepositoryProvider);
    final activePins = ref.read(activePinsProvider(roomId)).valueOrNull ??
        await repo.getActivePins(roomId);
    final coinBalance = ref.read(watchCoinBalanceProvider).valueOrNull ?? 0;

    if (!context.mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return PinMessageSheet(
          activePins: activePins,
          coinBalance: coinBalance,
          onTierSelected: (tier) {
            analytics.track(
              AnalyticsEvents.chatPinTierSelected,
              props: {
                'room_id': roomId,
                'message_id': message.id,
                'tier': tier.code,
                'coin_cost': tier.coinCost,
              },
            );
            unawaited(Haptic.trigger(DopamineHaptic.micro));
          },
          onConfirm: (tier) async {
            try {
              final result = await repo.pinMessage(
                roomId: roomId,
                messageId: message.id,
                messageCreatedAt: message.createdAt,
                tier: tier,
              );
              analytics.track(
                AnalyticsEvents.chatPinPurchased,
                props: {
                  'room_id': roomId,
                  'message_id': message.id,
                  'tier': tier.code,
                  'coin_cost': tier.coinCost,
                  'pin_id': result.pinId,
                },
              );
              unawaited(Haptic.trigger(DopamineHaptic.gain));
              ref.invalidate(activePinsProvider(roomId));
              if (sheetContext.mounted) {
                Navigator.of(sheetContext).pop();
              }
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'chat.pin.success'.tr(
                        namedArgs: {'time': _formatPinTime(result.expiresAt)},
                      ),
                    ),
                    backgroundColor: AppColors.surface3,
                  ),
                );
              }
            } on ChatPinException catch (e) {
              analytics.track(
                AnalyticsEvents.chatPinPurchaseFailed,
                props: {
                  'room_id': roomId,
                  'message_id': message.id,
                  'tier': tier.code,
                  'code': e.code,
                },
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(_pinFailureMessage(e).tr()),
                    backgroundColor: AppColors.surface3,
                  ),
                );
              }
            }
          },
        );
      },
    );
  }

  String _formatPinTime(DateTime expiresAt) {
    final minutes = expiresAt.difference(DateTime.now()).inMinutes;
    if (minutes < 60) return '${minutes < 1 ? 1 : minutes}m';
    final hours = (minutes / 60).ceil();
    return '${hours}h';
  }

  String _pinFailureMessage(ChatPinException error) {
    return switch (error.code) {
      'INSUFFICIENT_COINS' => 'chat.pin.purchase_failed_insufficient',
      'PIN_TIER_FULL' => 'chat.pin.purchase_failed_full',
      'PIN_RACE_LOST' => 'chat.pin.purchase_failed_race',
      _ => 'chat.pin.purchase_failed',
    };
  }

  String _countryFlag(String countryCode) {
    // Convert 2-letter code to flag emoji
    if (countryCode.length != 2) return '';
    const offset = 0x1F1E6 - 0x41;
    final chars = countryCode.toUpperCase().codeUnits;
    return String.fromCharCode(chars[0] + offset) +
        String.fromCharCode(chars[1] + offset);
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

// ─── Reaction bar ─────────────────────────────────────────────────────────────

class _ReactionBar extends StatelessWidget {
  const _ReactionBar({required this.message, required this.roomId});

  final ChatMessage message;
  final String roomId;

  @override
  Widget build(BuildContext context) {
    final nonZero =
        message.reactions.entries.where((e) => e.value > 0).toList();

    return Wrap(
      spacing: 4,
      children: nonZero.map((entry) {
        final emoji = ChatReaction.emoji[entry.key] ?? '•';
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.surfaceHover,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 13)),
              const SizedBox(width: 3),
              Text(
                '${entry.value}',
                style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ─── Message menu ─────────────────────────────────────────────────────────────

class _MessageMenu extends StatelessWidget {
  const _MessageMenu({
    required this.message,
    required this.roomId,
    required this.canDelete,
    required this.isAdmin,
    required this.canBlock,
    required this.currentUserId,
    required this.onReply,
    required this.onPin,
    required this.onReport,
    required this.onReact,
    this.onDelete,
    this.onMute,
    this.onBlock,
  });

  final ChatMessage message;
  final String roomId;
  final bool canDelete;
  final bool isAdmin;
  final bool canBlock;
  final String? currentUserId;
  final VoidCallback onReply;
  final VoidCallback onPin;
  final VoidCallback onReport;
  final ValueChanged<String> onReact;
  final VoidCallback? onDelete;
  final VoidCallback? onMute;
  final VoidCallback? onBlock;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Reaction row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: ChatReaction.all.map((r) {
                final emoji = ChatReaction.emoji[r] ?? '•';
                return GestureDetector(
                  onTap: () => onReact(r),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(emoji, style: const TextStyle(fontSize: 26)),
                      const SizedBox(height: 4),
                      Text(
                        r,
                        style: const TextStyle(
                          color: AppColors.mutedForeground,
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Divider(color: Color(0x1AFFFFFF), height: 1),
            const SizedBox(height: 8),
            // Actions
            _MenuAction(
              icon: Icons.reply_outlined,
              label: 'chat.menu_reply'.tr(),
              onTap: onReply,
            ),
            _MenuAction(
              icon: Icons.push_pin_outlined,
              label: 'chat.menu_pin'.tr(),
              color: AppColors.primary,
              onTap: onPin,
            ),
            if (canDelete || (isAdmin && onDelete != null))
              _MenuAction(
                icon: Icons.delete_outline,
                label: isAdmin && message.userId != currentUserId
                    ? 'SUPPRIMER (MODO)'
                    : 'chat.menu_delete'.tr(),
                color: AppColors.loss,
                onTap: onDelete!,
              ),
            if (isAdmin && onMute != null)
              _MenuAction(
                icon: Icons.volume_off_outlined,
                label: 'MUTER L' 'UTILISATEUR',
                color: Colors.orange,
                onTap: onMute!,
              ),
            _MenuAction(
              icon: Icons.flag_outlined,
              label: 'chat.menu_report'.tr(),
              color: AppColors.warning,
              onTap: onReport,
            ),
            if (canBlock && onBlock != null)
              _MenuAction(
                icon: Icons.block,
                label: 'chat.menu_block'.tr(),
                color: AppColors.loss,
                onTap: onBlock!,
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Report reason picker ─────────────────────────────────────────────────────

const _reportReasons = <String>[
  'harassment',
  'hate_speech',
  'spam',
  'gambling_ad',
  'scam',
  'inappropriate',
  'other',
];

Future<String?> _pickReportReason(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.surface2,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'chat.report_title'.tr(),
              style: const TextStyle(
                color: AppColors.foreground,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'chat.report_subtitle'.tr(),
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 12),
            const Divider(color: Color(0x1AFFFFFF), height: 1),
            const SizedBox(height: 4),
            for (final reason in _reportReasons)
              ListTile(
                dense: true,
                title: Text(
                  'chat.report_reason.$reason'.tr(),
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontSize: 14,
                  ),
                ),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: AppColors.mutedForeground,
                  size: 18,
                ),
                onTap: () => Navigator.of(sheetContext).pop(reason),
              ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    ),
  );
}

Future<bool> _confirmBlock(BuildContext context, String? username) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.surface2,
      title: Text(
        'chat.block_confirm_title'.tr(),
        style: const TextStyle(
          color: AppColors.foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Text(
        username != null && username.isNotEmpty
            ? 'chat.block_confirm_body'.tr(namedArgs: {'name': username})
            : 'chat.block_confirm_body_anon'.tr(),
        style: const TextStyle(
          color: AppColors.mutedForeground,
          fontSize: 14,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(
            'chat.block_cancel'.tr(),
            style: const TextStyle(color: AppColors.mutedForeground),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(
            'chat.block_confirm_cta'.tr(),
            style: const TextStyle(color: AppColors.loss),
          ),
        ),
      ],
    ),
  );
  return result ?? false;
}

class _MenuAction extends StatelessWidget {
  const _MenuAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.foreground;
    return ListTile(
      dense: true,
      leading: Icon(icon, color: c, size: 20),
      title: Text(label, style: TextStyle(color: c, fontSize: 14)),
      onTap: onTap,
    );
  }
}

// ─── Avatar ───────────────────────────────────────────────────────────────────

class _Avatar extends StatelessWidget {
  const _Avatar({this.username, this.avatarUrl, this.role});

  final String? username;
  final String? avatarUrl;
  final String? role;

  @override
  Widget build(BuildContext context) {
    final initial = (username ?? '?')[0].toUpperCase();
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: _roleColor(role),
          width: 1.5,
        ),
        image: avatarUrl != null
            ? DecorationImage(
                image: NetworkImage(avatarUrl!),
                fit: BoxFit.cover,
              )
            : null,
        color: AppColors.surface3,
      ),
      alignment: Alignment.center,
      child: avatarUrl == null
          ? Text(
              initial,
              style: const TextStyle(
                color: AppColors.foreground,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            )
          : null,
    );
  }

  Color _roleColor(String? role) {
    switch (role) {
      case 'verified_tipster':
        return AppColors.roleTipster;
      case 'sponsor':
        return AppColors.roleSponsor;
      case 'founder':
        return AppColors.roleFounder;
      default:
        return AppColors.surface3;
    }
  }
}

// ─── Deleted message ──────────────────────────────────────────────────────────

class _DeletedMessage extends StatelessWidget {
  const _DeletedMessage({required this.isOwn});

  final bool isOwn;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Align(
        alignment: isOwn ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surface3,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'chat.message_deleted'.tr(),
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontStyle: FontStyle.italic,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── System message ───────────────────────────────────────────────────────────

class _SystemMessage extends StatelessWidget {
  const _SystemMessage({required this.content});

  final String content;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.surfaceHover,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            content,
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Date divider ─────────────────────────────────────────────────────────────

class _DateDivider extends StatelessWidget {
  const _DateDivider({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    String label;
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      label = 'chat.today'.tr();
    } else if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day - 1) {
      label = 'chat.yesterday'.tr();
    } else {
      label = '${date.day}/${date.month}/${date.year}';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const Expanded(child: Divider(color: Color(0x1AFFFFFF))),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 11,
            ),
          ),
          const SizedBox(width: 8),
          const Expanded(child: Divider(color: Color(0x1AFFFFFF))),
        ],
      ),
    );
  }
}

// ─── Reply context ────────────────────────────────────────────────────────────

class _ReplyContext extends StatelessWidget {
  const _ReplyContext({required this.content, this.author});

  final String? author;
  final String content;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(8),
        border: const Border(
          left: BorderSide(color: AppColors.primary, width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (author != null)
            Text(
              author!,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          Text(
            content.length > 80 ? '${content.substring(0, 80)}…' : content,
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 12,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ─── Reply preview (above input) ──────────────────────────────────────────────

class _ReplyPreview extends StatelessWidget {
  const _ReplyPreview({required this.message, required this.onClose});

  final ChatMessage message;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(
        color: AppColors.surface3,
        border: Border(
          top: BorderSide(color: Color(0x1AFFFFFF), width: 0.5),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.reply, color: AppColors.primary, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.authorUsername ?? 'Utilisateur',
                  style:
                      const TextStyle(color: AppColors.primary, fontSize: 11),
                ),
                Text(
                  message.content.length > 60
                      ? '${message.content.substring(0, 60)}…'
                      : message.content,
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.close,
              color: AppColors.mutedForeground,
              size: 16,
            ),
            onPressed: onClose,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}

// ─── Input bar ────────────────────────────────────────────────────────────────

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.focusNode,
    required this.hasText,
    required this.isSending,
    required this.onSend,
    this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasText;
  final bool isSending;
  final VoidCallback onSend;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        8,
        12,
        8 + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface2,
        border: Border(
          top: BorderSide(color: Color(0x1AFFFFFF), width: 0.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                onChanged: onChanged,
                maxLength: 500,
                maxLines: 4,
                minLines: 1,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: 'Votre message…',
                  hintStyle: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: AppColors.surface3,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  counterText: '',
                ),
                onSubmitted: (_) {
                  if (hasText && !isSending) {
                    onSend();
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            _SendButton(
              isSending: isSending,
              hasText: hasText,
              onSend: onSend,
            ),
          ],
        ),
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({
    required this.isSending,
    required this.hasText,
    required this.onSend,
  });

  final bool isSending;
  final bool hasText;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final isEnabled = hasText && !isSending;

    return GestureDetector(
      onTap: isEnabled ? onSend : null,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isEnabled ? AppColors.primary : AppColors.surfaceHover,
          shape: BoxShape.circle,
        ),
        child: isSending
            ? const Padding(
                padding: EdgeInsets.all(10),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.background,
                ),
              )
            : Icon(
                Icons.send_rounded,
                color: isEnabled
                    ? AppColors.background
                    : AppColors.mutedForeground,
                size: 18,
              ),
      ),
    );
  }
}

// ─── Lounge restricted banner ─────────────────────────────────────────────────

class _LoungeRestrictedBanner extends StatelessWidget {
  const _LoungeRestrictedBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.warning.withValues(alpha: 0.08),
      child: const Row(
        children: [
          Icon(Icons.lock_outline, color: AppColors.warning, size: 16),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Écriture réservée aux tipsters vérifiés, sponsors et fondateurs.',
              style: TextStyle(color: AppColors.warning, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
