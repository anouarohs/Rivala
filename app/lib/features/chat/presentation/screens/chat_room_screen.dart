import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/chat_message.dart';
import 'package:rivala/core/models/chat_message_pin.dart';
import 'package:rivala/core/models/chat_room.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/chat/data/chat_repository.dart';
import 'package:rivala/features/chat/presentation/widgets/chat_composer.dart';
import 'package:rivala/features/chat/presentation/widgets/chat_message_views.dart';
import 'package:rivala/features/chat/presentation/widgets/chat_room_chrome.dart';
import 'package:rivala/features/chat/presentation/widgets/coin_drop_banner.dart';
import 'package:rivala/features/chat/presentation/widgets/emoji_rain_effect.dart';
import 'package:rivala/features/chat/presentation/widgets/pinned_messages_strip.dart';
import 'package:rivala/features/chat/presentation/widgets/reaction_boost_banner.dart';
import 'package:rivala/features/chat/presentation/widgets/voice_room_action.dart';
import 'package:rivala/features/stands/presentation/widgets/stand_widgets.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/dopamine/haptic.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';

// ─── Screen ───────────────────────────────────────────────────────────────────

class ChatRoomScreen extends ConsumerStatefulWidget {
  const ChatRoomScreen({required this.roomId, super.key, this.room});

  final String roomId;
  final ChatRoom? room;

  @override
  ConsumerState<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends ConsumerState<ChatRoomScreen> {
  /// Lounge write roles (mirrors RLS policy 0153).
  bool get _canWriteLounge {
    final role = ref.watch(myRoleProvider).valueOrNull;
    return role == 'verified_tipster' || role == 'sponsor' || role == 'founder';
  }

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

    // S100 Floodlight Material — aurora + grain via ArenaScaffold. Muted
    // intensity: chat is a dense reading surface, the backdrop should
    // whisper behind the bubbles, not compete with them.
    return ArenaScaffold(
      extendBodyBehindAppBar: false,
      auroraIntensity: 0.5,
      appBar: ChatRoomAppBar(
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
                  ChatMessageList(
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
            ChatTypingIndicator(
              typingUsers: state.typingUsers,
              roomId: room.id,
            ),

          // Lounge: banner ONLY for roles that can't write (S104 C07 —
          // it used to show for everyone, verified included).
          if (room.isLounge && !_canWriteLounge)
            const ChatLoungeRestrictedBanner(),

          // Reply preview
          if (_replyTo != null)
            ChatReplyPreview(
              message: _replyTo!,
              onClose: () => setState(() => _replyTo = null),
            ),

          // Input bar (hidden for archived rooms; lounge = verified
          // roles only — un-bricked in S104, the RLS 0153 backs it up)
          if (!room.isArchived && (!room.isLounge || _canWriteLounge))
            ChatComposer(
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
                style: BrandTypography.body(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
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
        RivalaSnackbar.error(context, 'chat.action_failed'.tr());
      }
    }
  }
}

// _TypingIndicator / _AppBar extracted to
// features/chat/presentation/widgets/chat_room_chrome.dart in v18.0.12.
// Public classes now: ChatTypingIndicator, ChatRoomAppBar.
// (_LoungeRestrictedBanner — same file — extracted below.)

// ─── Message rendering ────────────────────────────────────────────────────────

// 11 widgets + 2 helpers + 1 const previously inlined here extracted to
// features/chat/presentation/widgets/chat_message_views.dart in v18.0.13
// (pure cut, no behavioural change). Public classes now: ChatMessageList,
// ChatReplyPreview. The other 9 (_MessageBubble / _ReactionBar /
// _MessageMenu / _MenuAction / _Avatar / _DeletedMessage / _SystemMessage /
// _DateDivider / _ReplyContext) stay file-private inside that module.
// ─── Input bar ────────────────────────────────────────────────────────────────

// _InputBar / _SendButton extracted to
// features/chat/presentation/widgets/chat_composer.dart in v18.0.12.
// Public classes now: ChatComposer, ChatSendButton.

// ─── Lounge restricted banner ─────────────────────────────────────────────────

// _LoungeRestrictedBanner extracted to
// features/chat/presentation/widgets/chat_room_chrome.dart in v18.0.12.
// Public class now: ChatLoungeRestrictedBanner.
