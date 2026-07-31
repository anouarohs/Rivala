import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/models/chat_room.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/primitives/v4_glass.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/chat/data/chat_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/empty_state_premium.dart';
import 'package:rivala/shared/widgets/error_state_widget.dart';
import 'package:rivala/shared/primitives/pressable.dart';

/// S75.v11 — Chat Rooms Screen (Salons).
///
/// Design v11 spec: filter chips (All/Live/National/Leagues),
/// grouped sections, glassmorphism cards, live indicators,
/// search bar, last message preview.
class RoomsScreen extends ConsumerStatefulWidget {
  const RoomsScreen({super.key});

  @override
  ConsumerState<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends ConsumerState<RoomsScreen> {
  String _filter = 'all';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final groupedAsync = ref.watch(groupedRoomsProvider);

    return ArenaScaffold(
      showFieldPattern: true,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            _buildHeader(groupedAsync),
            // Search bar
            _buildSearchBar(),
            // Filter chips
            _buildFilterChips(),
            // Room list
            Expanded(
              child: groupedAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
                error: (e, _) => _buildError(),
                data: (grouped) => _buildRoomList(grouped),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AsyncValue<Map<String, List<ChatRoom>>> groupedAsync) {
    final liveCount = groupedAsync.valueOrNull?['match']
            ?.where((r) => r.type == 'match')
            .length ??
        0;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'nav.chat'.tr(),
                  style: BrandTypography.display(
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'chat.transverse_desc'.tr(),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          if (liveCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.loss.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.loss.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.loss,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.loss.withValues(alpha: 0.6),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$liveCount live',
                    style: BrandTypography.mono(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.loss,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.search,
                size: 16, color: AppColors.mutedForeground),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                ),
                decoration: InputDecoration(
                  hintText:
                      '${'common.search'.tr()} ${'nav.chat'.tr().toLowerCase()}…',
                  hintStyle: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 13,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    // S120 — les quatre libellés étaient en dur, et le premier était en
    // FRANÇAIS (« Tous ») au milieu d'un écran anglais. Le gate ne l'avait
    // pas vu : son détecteur de français cherche des accents, et « Tous »
    // n'en a pas. Motif désormais appris à `copy_audit`.
    final chips = <(String, String)>[
      ('all', 'chat.filter.all'.tr()),
      ('live', 'chat.filter.live'.tr()),
      ('national', 'chat.filter.national'.tr()),
      ('leagues', 'chat.filter.leagues'.tr()),
    ];

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: chips.map((chip) {
            final isActive = _filter == chip.$1;
            return Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Pressable(
                onTap: () => setState(() => _filter = chip.$1),
                scale: 0.94,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.primary.withValues(alpha: 0.15)
                        : Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isActive ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Text(
                    chip.$2,
                    style: BrandTypography.display(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isActive
                          ? AppColors.primary
                          : AppColors.mutedForeground,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // S106 — branded error state (was an ad-hoc red icon + plain retry).
  Widget _buildError() {
    return ErrorStateWidget.network(
      onRetry: () => ref.invalidate(groupedRoomsProvider),
    );
  }

  Widget _buildRoomList(Map<String, List<ChatRoom>> grouped) {
    // Build filtered groups from grouped rooms map
    final liveRooms = (grouped['match'] ?? <ChatRoom>[])
        .where((r) => r.type == 'match')
        .toList();
    final nationalRooms = grouped['country'] ?? <ChatRoom>[];
    final leagueRooms = <ChatRoom>[
      ...(grouped['league'] ?? <ChatRoom>[]),
      ...(grouped['regional'] ?? <ChatRoom>[]),
    ];
    final generalRooms = <ChatRoom>[
      ...(grouped['general'] ?? <ChatRoom>[]),
      ...(grouped['transverse'] ?? <ChatRoom>[]),
    ];

    // Apply search filter — S118: match against EVERY seeded locale, not
    // just name_fr. Before, typing "morocco" or "المغرب" returned zero
    // rooms because both fell through the FR-first chain, even though the
    // room cards themselves rendered the localized name.
    List<ChatRoom> applySearch(List<ChatRoom> rooms) {
      if (_query.isEmpty) return rooms;
      final q = _query.toLowerCase();
      return rooms.where((r) {
        for (final field in [r.nameFr, r.nameEn, r.nameAr, r.scope]) {
          if (field != null && field.toLowerCase().contains(q)) return true;
        }
        return false;
      }).toList();
    }

    // Build sections based on filter
    final sections = <_RoomSection>[];

    if (_filter == 'all' || _filter == 'live') {
      final filtered = applySearch(liveRooms);
      if (filtered.isNotEmpty) {
        sections.add(_RoomSection(
          title: 'chat.match'.tr(),
          isLive: true,
          rooms: filtered,
        ));
      }
    }

    if (_filter == 'all' || _filter == 'national') {
      final filtered = applySearch(nationalRooms);
      if (filtered.isNotEmpty) {
        sections.add(_RoomSection(
          title: 'chat.country'.tr(),
          rooms: filtered,
        ));
      }
    }

    if (_filter == 'all' || _filter == 'leagues') {
      final filtered = applySearch(leagueRooms);
      if (filtered.isNotEmpty) {
        sections.add(_RoomSection(
          title: 'chat.league'.tr(),
          rooms: filtered,
        ));
      }
    }

    if (_filter == 'all') {
      final filtered = applySearch(generalRooms);
      if (filtered.isNotEmpty) {
        sections.add(_RoomSection(
          title: 'chat.transverse'.tr(),
          rooms: filtered,
        ));
      }
    }

    if (sections.isEmpty) {
      return EmptyStatePremium(
        svgAsset: 'assets/badges/glyphs/users.svg',
        headline: 'chat.empty_title'.tr(),
        subline: 'chat.empty_subtitle'.tr(),
        primaryCta: 'chat.empty_cta'.tr(),
        onPrimary: () => ref.invalidate(groupedRoomsProvider),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface2,
      onRefresh: () async {
        ref.invalidate(groupedRoomsProvider);
        await ref.read(groupedRoomsProvider.future);
      },
      child: ListView.builder(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 120),
        itemCount: sections.length,
        // D5.020: stateless rows  no auto keep-alive overhead.
        // D2.007: prefetch 800px ahead for smoother scroll.
        addAutomaticKeepAlives: false,
        cacheExtent: 800,
        itemBuilder: (context, i) => _buildSection(sections[i]),
      ),
    );
  }

  Widget _buildSection(_RoomSection section) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 10),
          child: Row(
            children: [
              if (section.isLive) ...[
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.loss,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.loss.withValues(alpha: 0.6),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                section.title.toUpperCase(),
                style: BrandTypography.display(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: section.isLive
                      ? AppColors.loss
                      : AppColors.mutedForeground,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
        ...section.rooms.map((room) => _ChatRoomCard(room: room)),
      ],
    );
  }
}

class _RoomSection {
  const _RoomSection({
    required this.title,
    required this.rooms,
    this.isLive = false,
  });
  final String title;
  final List<ChatRoom> rooms;
  final bool isLive;
}

/// v11 Chat Room Card — glassmorphism tile with live indicator,
/// emoji/flag icon, room name, subtitle, member count, unread badge.
class _ChatRoomCard extends StatelessWidget {
  const _ChatRoomCard({required this.room});
  final ChatRoom room;

  @override
  Widget build(BuildContext context) {
    final isLive = room.type == 'match';
    final accent = isLive
        ? AppColors.loss
        : room.type == 'country'
            ? AppColors.warning
            : room.type == 'league'
                ? AppColors.accent
                : AppColors.primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () => context.push('/chat/room/${room.id}', extra: room),
        // S119 — le hub Social était le SEUL des cinq sans une seule surface
        // de verre : neuf aplats `surface2 .75` et zéro `BackdropFilter`
        // (relevé par la matrice de couverture). La carte de salon adopte
        // la recette `V4Glass.card`, avec la bordure rouge « live » gardée
        // en surcharge — le rouge signale le direct (COLORS.md).
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(V4Glass.card.radius),
            boxShadow: [
              BoxShadow(
                color: isLive
                    ? AppColors.loss.withValues(alpha: 0.10)
                    : Colors.black.withValues(alpha: 0.22),
                blurRadius: isLive ? 20 : 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: V4GlassSurface(
            recipe: V4Glass.card,
            padding: const EdgeInsets.all(12),
            borderColor: isLive
                ? AppColors.loss.withValues(alpha: 0.35)
                : null,
            child: Row(
            children: [
              // Icon block
              _buildIcon(accent),
              const SizedBox(width: 12),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name + live badge
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            context.getLocalizedChatRoomName(room),
                            style: BrandTypography.display(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: Colors.white,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isLive) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.loss.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'LIVE',
                              style: BrandTypography.mono(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: AppColors.loss,
                              ),
                            ),
                          ),
                        ],
                        if (room.isLounge) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'TIPSTERS',
                              style: BrandTypography.mono(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: AppColors.warning,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    // Subtitle
                    Text(
                      _roomSubtitle(),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.mutedForeground,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Chevron
              const Icon(
                Icons.chevron_right,
                color: AppColors.mutedForeground,
                size: 18,
              ),
            ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(Color accent) {
    // v18.0.4 — replace OS emoji (⚽ 🌍 🏆 🎯 🏳 ⭐) with bundled SVG
    // glyphs from the badge library so cross-platform rendering is
    // identical (Apple emoji vs Noto vs Twemoji vs system fallbacks
    // make rooms list look amateur on web). Lucide-stroke language
    // matches the rest of the app.
    final asset = _roomGlyph();
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      alignment: Alignment.center,
      child: SvgPicture.asset(
        asset,
        width: 22,
        height: 22,
        colorFilter: ColorFilter.mode(accent, BlendMode.srcIn),
      ),
    );
  }

  String _roomGlyph() {
    const root = 'assets/badges/glyphs';
    switch (room.type) {
      case 'general':
        return '$root/users.svg';
      case 'transverse':
        return room.isLounge ? '$root/trophy.svg' : '$root/target.svg';
      case 'regional':
        return '$root/globe.svg';
      case 'country':
        return '$root/flag.svg';
      case 'league':
        if (room.scope.contains('champions')) return '$root/sparkle.svg';
        if (room.scope.contains('wc')) return '$root/trophy.svg';
        return '$root/medal.svg';
      case 'match':
        return '$root/bolt.svg';
      default:
        return '$root/users.svg';
    }
  }

  String _roomSubtitle() {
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
