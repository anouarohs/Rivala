import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/chat_message.dart';
import 'package:rivala/core/models/chat_room.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/chat/data/chat_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';

/// MatchChatPreview — embedded 3-message preview of the live match
/// chat room. Tap → routes to `/chat/room/<id>` with the room as
/// `extra` (matches the existing `RoomsScreen` → `ChatRoomScreen`
/// signature).
///
/// Shows the latest 3 messages newest-first stacked vertically, with
/// each row carrying avatar + author + content (truncated to 60
/// chars). Bottom CTA pill: "Join the chat · {N} online".
///
/// Three states:
///   1. Loading  → ShimmerCard 180 dp
///   2. Empty    → CTA pill ("Be the first to chime in")
///   3. Loaded   → 3 rows + CTA
///
/// LAW-31: 280 ms entry fade, gesture detector accepts taps at every
/// frame. LAW-33: emits `match.chat_preview_seen` once per mount;
/// `match.chat_preview_tapped` on every CTA tap.
/// iOS+Android: pure Material primitives, EdgeInsetsDirectional for
/// AR-RTL, no Cupertino branching.
class MatchChatPreview extends ConsumerStatefulWidget {
  const MatchChatPreview({required this.match, super.key});

  final RivalaMatch match;

  @override
  ConsumerState<MatchChatPreview> createState() => _MatchChatPreviewState();
}

class _MatchChatPreviewState extends ConsumerState<MatchChatPreview> {
  bool _viewedTracked = false;

  @override
  Widget build(BuildContext context) {
    final roomAsync = ref.watch(matchRoomProvider(widget.match.id));

    return roomAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ShimmerCard(
          height: 180,
          borderRadius: 18,
          margin: EdgeInsets.zero,
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (room) {
        if (room == null) {
          // No room yet — likely the `create-match-room` EF hasn't
          // fired (typically until 60 min before kickoff). Hide the
          // section instead of showing a CTA to a non-existent room.
          return const SizedBox.shrink();
        }

        if (!_viewedTracked) {
          _viewedTracked = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            ref.read(analyticsServiceProvider).track(
              AnalyticsEvents.matchChatPreviewSeen,
              props: {
                'match_id': widget.match.id,
                'room_id': room.id,
                'member_count': room.memberCount,
              },
            );
          });
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: _Card(match: widget.match, room: room),
        ).animate().fadeIn(duration: 280.ms);
      },
    );
  }
}

class _Card extends ConsumerWidget {
  const _Card({required this.match, required this.room});

  final RivalaMatch match;
  final ChatRoom room;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messagesAsync = ref.watch(roomMessagesProvider(room.id));
    final liveAsync = ref.watch(newMessageStreamProvider(room.id));

    // Liveliness — count realtime events as a hint, but the core
    // value is the persisted message list so the loaded state lands
    // immediately on cold open.
    final isLivelyHint = liveAsync.hasValue;

    return ArenaCard(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 14, 12),
      borderRadius: 18,
      onTap: () => _openRoom(context, ref),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(room: room, isLively: isLivelyHint),
          const SizedBox(height: 10),
          messagesAsync.when(
            loading: () => const _MessagesShimmer(),
            error: (_, __) => _EmptyMessages(
              text: 'common.connection_error'.tr(),
            ),
            data: (messages) {
              if (messages.isEmpty) {
                return _EmptyMessages(
                  text: 'match.chat_preview.empty'.tr(),
                );
              }
              // Show the latest 3 messages, newest at the top.
              final preview = messages.reversed.take(3).toList();
              return Column(
                children: [
                  for (var i = 0; i < preview.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: _MessageRow(
                        message: preview[i],
                        isFirst: i == 0,
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          _CtaPill(memberCount: room.memberCount),
        ],
      ),
    );
  }

  Future<void> _openRoom(BuildContext context, WidgetRef ref) async {
    unawaited(HapticFeedback.selectionClick());
    ref.read(analyticsServiceProvider).track(
      AnalyticsEvents.matchChatPreviewTapped,
      props: {
        'match_id': match.id,
        'room_id': room.id,
      },
    );
    if (!context.mounted) return;
    await context.push('/chat/room/${room.id}', extra: room);
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.room, required this.isLively});

  final ChatRoom room;
  final bool isLively;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
            border:
                Border.all(color: AppColors.primary.withValues(alpha: 0.32)),
          ),
          child: const Icon(
            Icons.forum_rounded,
            color: AppColors.primary,
            size: 16,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'match.chat_preview.title'.tr(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BrandTypography.display(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: AppColors.foreground,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                // S118 — same fix as active_rooms_row: displayName is
                // FR-first and leaks the French separator ('–' vs 'vs' vs
                // 'ضد') to EN/AR users.
                context.getLocalizedChatRoomName(room),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BrandTypography.mono(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mutedForeground,
                ),
              ),
            ],
          ),
        ),
        if (isLively)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AppColors.profit,
                  shape: BoxShape.circle,
                ),
              )
                  .animate(onPlay: (c) => c.repeat())
                  .fade(begin: 0.4, end: 1, duration: 900.ms),
              const SizedBox(width: 4),
              Text(
                'match.chat_preview.live'.tr().toUpperCase(),
                style: BrandTypography.mono(
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  color: AppColors.profit,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _MessageRow extends StatelessWidget {
  const _MessageRow({required this.message, required this.isFirst});

  final ChatMessage message;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RivalaAvatar(
          avatarUrl: message.authorAvatarUrl,
          seed: message.authorUsername,
          size: 22,
          showFrame: false,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.authorUsername ?? '—',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BrandTypography.display(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color:
                      isFirst ? AppColors.primary : AppColors.mutedForeground,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                _truncate(message.content, 60),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: BrandTypography.display(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.foreground,
                  height: 1.32,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _truncate(String s, int max) {
    if (s.length <= max) return s;
    return '${s.substring(0, max - 1)}…';
  }
}

class _CtaPill extends StatelessWidget {
  const _CtaPill({required this.memberCount});

  final int memberCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.36)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.send_rounded,
            color: AppColors.primary,
            size: 14,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'match.chat_preview.cta'.tr(
                namedArgs: {'count': '$memberCount'},
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: BrandTypography.display(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: AppColors.primary,
                letterSpacing: 0.4,
              ),
            ),
          ),
          const Icon(
            Icons.arrow_forward_rounded,
            color: AppColors.primary,
            size: 14,
          ),
        ],
      ),
    );
  }
}

class _MessagesShimmer extends StatelessWidget {
  const _MessagesShimmer();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        ShimmerCard(height: 28, margin: EdgeInsets.symmetric(vertical: 4)),
        ShimmerCard(height: 28, margin: EdgeInsets.symmetric(vertical: 4)),
        ShimmerCard(height: 28, margin: EdgeInsets.symmetric(vertical: 4)),
      ],
    );
  }
}

class _EmptyMessages extends StatelessWidget {
  const _EmptyMessages({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface3.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: BrandTypography.mono(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.mutedForeground,
        ),
      ),
    );
  }
}
