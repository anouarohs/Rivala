import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/models/chat_room.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/chat/data/chat_repository.dart';

// ─── Category ordering and labels ─────────────────────────────────────────────

const _categoryOrder = [
  'general',
  'transverse',
  'regional',
  'country',
  'league',
  'match',
];

final _categoryLabels = {
  'general': 'nav.chat'.tr(),
  'transverse': 'chat.transverse'.tr(),
  'regional': 'chat.regional'.tr(),
  'country': 'chat.country'.tr(),
  'league': 'chat.league'.tr(),
  'match': 'chat.match'.tr(),
};

// ─── Screen ───────────────────────────────────────────────────────────────────

class RoomsScreen extends ConsumerWidget {
  const RoomsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupedAsync = ref.watch(groupedRoomsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface2,
        elevation: 0,
        title: Text(
          'nav.chat'.tr(),
          style: const TextStyle(
            color: AppColors.foreground,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.mutedForeground),
            onPressed: () {
              // TODO: search rooms
            },
          ),
        ],
      ),
      body: groupedAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: AppColors.loss, size: 40),
              const SizedBox(height: 12),
              const Text(
                'Unable to load rooms',
                style: TextStyle(color: AppColors.mutedForeground),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => ref.invalidate(groupedRoomsProvider),
                child: const Text('Retry',
                    style: TextStyle(color: AppColors.primary),),
              ),
            ],
          ),
        ),
        data: (grouped) {
          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.surface2,
            onRefresh: () async {
              ref.invalidate(groupedRoomsProvider);
              await ref.read(groupedRoomsProvider.future);
            },
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: _categoryOrder.length,
              itemBuilder: (context, i) {
                final category = _categoryOrder[i];
                final rooms = grouped[category];
                if (rooms == null || rooms.isEmpty) {
                  return const SizedBox.shrink();
                }
                return _CategorySection(
                  label: _categoryLabels[category] ?? category,
                  rooms: rooms,
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ─── Category section ─────────────────────────────────────────────────────────

class _CategorySection extends StatelessWidget {
  const _CategorySection({required this.label, required this.rooms});

  final String label;
  final List<ChatRoom> rooms;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
          child: Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
        ),
        ...rooms.map((room) => _RoomTile(room: room)),
      ],
    );
  }
}

// ─── Room tile ────────────────────────────────────────────────────────────────

class _RoomTile extends StatelessWidget {
  const _RoomTile({required this.room});

  final ChatRoom room;

  @override
  Widget build(BuildContext context) {
    final emoji = _roomEmoji(room);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          context.push('/chat/room/${room.id}', extra: room);
        },
        splashColor: AppColors.primary.withValues(alpha: 0.08),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Color(0x1AFFFFFF), width: 0.5),
            ),
          ),
          child: Row(
            children: [
              // Emoji avatar
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.surface3,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(emoji, style: const TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              // Name + lounge badge
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            context.getLocalizedChatRoomName(room),
                            style: const TextStyle(
                              color: AppColors.foreground,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (room.isLounge) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2,),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'TIPSTERS',
                              style: TextStyle(
                                color: AppColors.warning,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _roomSubtitle(room),
                      style: const TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // Online pill
              _OnlinePill(roomId: room.id),
            ],
          ),
        ),
      ),
    );
  }

  String _roomEmoji(ChatRoom room) {
    switch (room.type) {
      case 'general':
        return '💬';
      case 'transverse':
        return room.isLounge ? '🏆' : '🎯';
      case 'regional':
        if (room.scope.contains('maghreb')) return '🌍';
        if (room.scope.contains('afrique')) return '🌍';
        if (room.scope.contains('europe')) return '🌍';
        return '🌍';
      case 'country':
        // Extract flag from name_fr if it contains a flag emoji
        final name = room.nameFr ?? room.scope;
        final flagMatch = RegExp(r'[\u{1F1E0}-\u{1F1FF}]{2}', unicode: true)
            .firstMatch(name);
        if (flagMatch != null) return flagMatch.group(0)!;
        return '🏳';
      case 'league':
        if (room.scope.contains('champions')) return '⭐';
        if (room.scope.contains('wc')) return '🏆';
        if (room.scope.contains('caf')) return '🌍';
        return '⚽';
      case 'match':
        return '🔴';
      default:
        return '💬';
    }
  }

  String _roomSubtitle(ChatRoom room) {
    if (room.isLounge) return 'chat.lounge_desc'.tr();
    switch (room.type) {
      case 'general':
        return 'chat.general_desc'.tr();
      case 'regional':
        return 'chat.regional_desc'.tr();
      case 'country':
        return 'chat.country_desc'.tr();
      case 'league':
        return 'chat.league_desc'.tr();
      case 'transverse':
        return 'chat.transverse_desc'.tr();
      case 'match':
        return 'chat.match_desc'.tr();
      default:
        return '';
    }
  }
}

// ─── Online pill (presence count via stream) ──────────────────────────────────

class _OnlinePill extends ConsumerStatefulWidget {
  const _OnlinePill({required this.roomId});

  final String roomId;

  @override
  ConsumerState<_OnlinePill> createState() => _OnlinePillState();
}

class _OnlinePillState extends ConsumerState<_OnlinePill> {
  // We don't subscribe presence in the list to avoid creating 30+ channels.
  // Instead, show member_count from DB as approximate.
  @override
  Widget build(BuildContext context) {
    return const Icon(
      Icons.chevron_right,
      color: AppColors.mutedForeground,
      size: 20,
    );
  }
}

