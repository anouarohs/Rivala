import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/models/chat_room.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/chat/data/chat_repository.dart';
import 'package:rivala/features/home/presentation/widgets/section_header.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';

/// Two-card row showcasing the two most-active permanent chat rooms.
/// Tapping a card pushes /chat/room/<id>.
///
/// Extracted from home_screen.dart in v18.0.10 (pure cut). Companion:
/// [ActiveRoomCard].
class ActiveRoomsRow extends ConsumerWidget {
  const ActiveRoomsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomsAsync = ref.watch(permanentRoomsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          'home.rooms_section'.tr(),
          onAction: () => context.push('/chat'),
        ),
        roomsAsync.when(
          data: (rooms) {
            if (rooms.isEmpty) {
              return const SizedBox.shrink();
            }

            final activeRooms = [...rooms]
              ..sort((a, b) => b.memberCount.compareTo(a.memberCount));

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: activeRooms.take(2).map((room) {
                  final isLast = room == activeRooms.take(2).last;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: isLast ? 0 : 12),
                      child: ActiveRoomCard(room: room),
                    ),
                  );
                }).toList(),
              ),
            );
          },
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: ShimmerCard(
                    height: 106,
                    margin: EdgeInsets.zero,
                    borderRadius: 18,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ShimmerCard(
                    height: 106,
                    margin: EdgeInsets.zero,
                    borderRadius: 18,
                  ),
                ),
              ],
            ),
          ),
          error: (_, __) => const SizedBox.shrink(),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

/// Single compact chat-room card for the home rail. Tap routes to the
/// room. Renders display name + online member count + scope label.
class ActiveRoomCard extends StatelessWidget {
  const ActiveRoomCard({super.key, required this.room});

  final ChatRoom room;

  @override
  Widget build(BuildContext context) {
    return ArenaCard(
      level: ArenaCardLevel.subtle,
      padding: const EdgeInsets.all(16),
      borderRadius: 18,
      borderColor: AppColors.border,
      onTap: () => context.push('/chat/room/${room.id}', extra: room),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            // S118 — displayName is hardcoded FR-first (chat_room.dart:61),
            // so on the default EN locale the Home rail leaked French
            // ("SALON GÉNÉRAL"). The locale-correct helper picks the right
            // language and gracefully falls back.
            context.getLocalizedChatRoomName(room).toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: BrandTypography.display(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.foreground,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'chat.online_count'.tr(namedArgs: {'count': '${room.memberCount}'}),
            style: BrandTypography.mono(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            room.scope.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: BrandTypography.mono(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}
