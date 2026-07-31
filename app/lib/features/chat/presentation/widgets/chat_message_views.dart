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
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/admin/data/moderation_repository.dart';
import 'package:rivala/features/chat/data/chat_repository.dart';
import 'package:rivala/features/chat/presentation/widgets/pin_message_sheet.dart';
import 'package:rivala/features/chat/presentation/widgets/shared_content_bubble.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/dopamine/haptic.dart';
import 'package:rivala/shared/widgets/badge_rail.dart';
import 'package:rivala/shared/widgets/country_flag.dart';
import 'package:rivala/shared/primitives/team_crest.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';
import 'package:rivala/shared/widgets/verification_badge.dart';
import 'package:rivala/shared/widgets/floating_reward_overlay.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';

/// Chat message-rendering module — extracted from chat_room_screen.dart in
/// v18.0.13 (pure cut, no behavioural change).
///
/// Eleven widgets + two helper functions + one constant, kept together
/// because the message bubble depends on most of the others (Avatar,
/// ReplyContext, ReactionBar, MessageMenu, MenuAction, DeletedMessage,
/// SystemMessage, DateDivider) via private cross-references that we
/// preserve as file-private rather than scatter across multiple files.
///
/// Public surface (only what crosses the file boundary):
///   - [ChatMessageList]    consumed by ChatRoomScreen body
///   - [ChatReplyPreview]   consumed by ChatRoomScreen above-composer slot
///
/// Everything else stays underscore-prefixed and file-scoped.

// ─── Message list ───────────────────────────────────────────────────────

class ChatMessageList extends StatelessWidget {
  const ChatMessageList({
    super.key,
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

// ─── Message bubble ─────────────────────────────────────────────────────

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
                            message.authorUsername ??
                                'chat.default_username'.tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: BrandTypography.body(
                              color: AppColors.foreground,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          // v18.3.37 S94-P1 — the SAME verified/premium
                          // visual as leaderboard/tipster (identity
                          // coherence): shared VerificationBadgeInline.
                          if (message.authorIsVerified ||
                              message.authorIsPremium) ...[
                            const SizedBox(width: 4),
                            VerificationBadgeInline(
                              isVerified: message.authorIsVerified,
                              isPremium: message.authorIsPremium,
                            ),
                          ],
                          // v17.BADGE-RAIL — X-style stackable badges next to name.
                          if (message.userId.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            BadgeRail(
                              userId: message.userId,
                              maxVisible: 3,
                            ),
                          ],
                          if (clubBadgeUrl != null) ...[
                            const SizedBox(width: 5),
                            // v18.3.39 S94 — was a raw CachedNetworkImage (no
                            // fallback = broken 16px gap on error). Now the
                            // shared TeamCrest: real logo → painter monogram
                            // fallback, consistent with the hero card.
                            TeamCrest(
                              code: _clubMonogram(message.authorClub),
                              logoUrl: clubBadgeUrl,
                              primaryColor: AppColors.surface3,
                              size: 16,
                              showHalo: false,
                            ),
                          ],
                          if ((message.authorCountry ?? '').isNotEmpty) ...[
                            const SizedBox(width: 4),
                            CountryFlag(code: message.authorCountry!, size: 11),
                          ],
                          const SizedBox(width: 6),
                          Text(
                            _formatTime(message.createdAt),
                            style: BrandTypography.mono(
                              color: AppColors.mutedForeground,
                              fontSize: 10,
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
                      style: BrandTypography.body(
                        color: AppColors.foreground,
                        fontSize: 14,
                        height: 1.4,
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
                    RivalaSnackbar.success(
                      context,
                      'chat.blocked_success'.tr(),
                    );
                  }
                } on Object {
                  if (context.mounted) {
                    RivalaSnackbar.error(
                      context,
                      'chat.action_failed'.tr(),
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
              RivalaSnackbar.success(
                context,
                'chat.reported_success'.tr(),
              );
            }
          } on Object {
            if (context.mounted) {
              RivalaSnackbar.error(context, 'chat.action_failed'.tr());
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
        RivalaSnackbar.success(
          context,
          'chat.coin_drop.toast_claimed'.tr(
            namedArgs: {'coins': result.coinsAwarded.toString()},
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
        RivalaSnackbar.warning(context, 'chat.coin_drop.toast_full'.tr());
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
      RivalaSnackbar.success(
        context,
        (result.position == 1
                ? 'chat.boost.toast_first'
                : 'chat.boost.toast_awarded')
            .tr(namedArgs: {'coins': result.coinsAwarded.toString()}),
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
                RivalaSnackbar.success(
                  context,
                  'chat.pin.success'.tr(
                    namedArgs: {'time': _formatPinTime(result.expiresAt)},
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
                RivalaSnackbar.error(context, _pinFailureMessage(e).tr());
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

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

// ─── Reaction bar ───────────────────────────────────────────────────────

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

// ─── Message menu ───────────────────────────────────────────────────────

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
        padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 8),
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
                // Le libellé modérateur était en dur, en français, juste
                // à côté de son jumeau localisé — la variante la plus
                // discrète : elle ne s'affiche que pour les modérateurs.
                label: isAdmin && message.userId != currentUserId
                    ? 'chat.menu_delete_mod'.tr()
                    : 'chat.menu_delete'.tr(),
                color: AppColors.loss,
                onTap: onDelete!,
              ),
            if (isAdmin && onMute != null)
              _MenuAction(
                icon: Icons.volume_off_outlined,
                label: 'MUTER L' 'UTILISATEUR',
                color: AppColors.warning,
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

// ─── Report reason picker ───────────────────────────────────────────────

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
        padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 8),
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

/// v18.3.39 — 2-3 letter monogram for the TeamCrest painter fallback.
String _clubMonogram(String? name) {
  final n = (name ?? '').trim();
  if (n.isEmpty) return 'FC';
  final words = n.split(' ').where((w) => w.isNotEmpty).toList();
  if (words.length >= 2) return (words[0][0] + words[1][0]).toUpperCase();
  return n.substring(0, n.length.clamp(0, 3)).toUpperCase();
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

// ─── Avatar ─────────────────────────────────────────────────────────────

class _Avatar extends StatelessWidget {
  const _Avatar({this.username, this.avatarUrl, this.role});

  final String? username;
  final String? avatarUrl;
  final String? role;

  @override
  Widget build(BuildContext context) {
    // v18.3.11 — premium identity: custom avatar, else a deterministic
    // DiceBear avatar (no more flat initial). Cached to disk. Role-colored
    // ring kept for at-a-glance founder/tipster/sponsor recognition.
    final seed = (username == null || username!.isEmpty) ? 'rivala' : username!;
    final imageUrl = (avatarUrl != null && avatarUrl!.isNotEmpty)
        ? avatarUrl!
        : RivalaAvatar.dicebearUrl(seed);
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: _roleColor(role),
          width: 1.5,
        ),
        image: DecorationImage(
          image: CachedNetworkImageProvider(imageUrl),
          fit: BoxFit.cover,
        ),
        color: AppColors.surface3,
      ),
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

// ─── Deleted message ────────────────────────────────────────────────────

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

// ─── System message ─────────────────────────────────────────────────────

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

// ─── Date divider ───────────────────────────────────────────────────────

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

// ─── Reply context ──────────────────────────────────────────────────────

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

// ─── Reply preview (above input) ────────────────────────────────────────

class ChatReplyPreview extends StatelessWidget {
  const ChatReplyPreview({
    super.key,
    required this.message,
    required this.onClose,
  });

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
                  message.authorUsername ?? 'chat.default_username'.tr(),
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
