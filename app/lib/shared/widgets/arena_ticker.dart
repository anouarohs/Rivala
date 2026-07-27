import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/home/data/arena_pulse_provider.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

class ArenaTickerWidget extends ConsumerStatefulWidget {
  const ArenaTickerWidget({super.key});

  @override
  ConsumerState<ArenaTickerWidget> createState() => _ArenaTickerWidgetState();
}

class _ArenaTickerWidgetState extends ConsumerState<ArenaTickerWidget> {
  late ScrollController _scrollController;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startScrolling();
    });
  }

  void _startScrolling() {
    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (_scrollController.hasClients) {
        final maxScrollExtent = _scrollController.position.maxScrollExtent;
        final currentPosition = _scrollController.position.pixels;

        if (currentPosition >= maxScrollExtent) {
          _scrollController.jumpTo(0);
        } else {
          _scrollController.jumpTo(currentPosition + 1);
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pulseEvents = ref.watch(arenaPulseProvider);

    return Container(
      height: 30,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.05),
        border: Border(
          top: BorderSide(
              color: AppColors.primary.withValues(alpha: 0.1), width: 0.5),
          bottom: BorderSide(
              color: AppColors.primary.withValues(alpha: 0.1), width: 0.5),
        ),
      ),
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          final event = pulseEvents[index % pulseEvents.length];
          return _TickerItem(event: event);
        },
      ),
    );
  }
}

/// U+2068 FIRST STRONG ISOLATE — the wrapped run is laid out in its own
/// direction (a pure number or a latin pseudo resolves to LTR) and cannot
/// reorder the Arabic sentence around it. U+2069 POP DIRECTIONAL ISOLATE
/// closes it. Flutter equivalent of the prototype's
/// `direction:ltr; unicode-bidi:isolate` (SPECS §8 « chiffres LTR »).
/// Written as escapes on purpose: these code points are invisible, a literal
/// would be unreviewable and would die on the first editor that strips them.
const String _fsi = '\u2068';
const String _pdi = '\u2069';

class _TickerItem extends StatelessWidget {
  const _TickerItem({required this.event});
  final ArenaPulseEvent event;

  /// Resolves the event's i18n key. In RTL every injected datum (pseudo,
  /// score, amount, version) is isolated so it keeps its own direction; in LTR
  /// the line is upper-cased to keep the stadium-ticker look — Arabic has no
  /// case, so `toUpperCase()` is skipped there rather than being a no-op that
  /// hides the real intent.
  String _label(BuildContext context) {
    final isAr = context.isAr;
    final args = isAr
        ? <String, String>{
            for (final MapEntry<String, String> e in event.args.entries)
              e.key: '$_fsi${e.value}$_pdi',
          }
        : event.args;
    final line = event.messageKey.tr(namedArgs: args);
    return isAr ? line : line.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final isSocial = event.type == 'social' || event.type == 'win';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (event.userAvatarId != null) ...[
            _AvatarBubble(avatarId: event.userAvatarId!),
            const SizedBox(width: 8),
          ] else ...[
            Icon(_getIcon(event.type), color: _getColor(event.type), size: 10),
            const SizedBox(width: 10),
          ],
          Text(
            _label(context),
            // SPECS §8 — in AR: letter-spacing 0, +10% size/weight to
            // compensate the loss of latin CAPS, and the IBM Plex Arabic
            // fallback chain (JetBrainsMono carries no Arabic glyph).
            style: _tickerTextStyle(
              context,
              isSocial: isSocial,
            ).copyWith(
              shadows: isSocial
                  ? [
                      Shadow(
                          color: AppColors.primary.withValues(alpha: 0.5),
                          blurRadius: 4)
                    ]
                  : null,
            ),
          ).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(
              duration: 3.seconds, delay: isSocial ? 0.ms : 10.seconds),
        ],
      ),
    );
  }

  TextStyle _tickerTextStyle(BuildContext context, {required bool isSocial}) {
    final isAr = context.isAr;
    final base = BrandTypography.mono(
      fontSize: isAr ? 10 : 9,
      fontWeight: FontWeight.w900,
      color: isSocial
          ? AppColors.primary
          : AppColors.foreground.withValues(alpha: 0.8),
      letterSpacing: isAr ? 0 : 1,
    );
    return isAr ? BrandTypography.arabic(base) : base;
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'win':
        return Icons.emoji_events;
      case 'ia':
        return Icons.psychology;
      case 'voice':
        return Icons.graphic_eq;
      case 'social':
        return Icons.person_add;
      default:
        return Icons.info_outline;
    }
  }

  Color _getColor(String type) {
    switch (type) {
      case 'win':
        // COLORS.md — l'OR est LA VALEUR. `Colors.amber` (#FFC107) est un hex
        // Material brut hors palette : le token de marque est #F5C518.
        return AppColors.goldBrand;
      case 'ia':
        return AppColors.primary;
      case 'voice':
        return AppColors.accent;
      case 'social':
        return AppColors.primary;
      default:
        return AppColors.mutedForeground;
    }
  }
}

class _AvatarBubble extends StatelessWidget {
  const _AvatarBubble({required this.avatarId});
  final String avatarId;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.3), width: 0.5),
        image: DecorationImage(
          image: AssetImage('assets/images/avatars/$avatarId.png'),
          fit: BoxFit.cover,
          onError: (_, __) {},
        ),
      ),
      child: avatarId.isEmpty
          ? const Icon(Icons.person, size: 10, color: Colors.white24)
          : null,
    ).animate().fadeIn().scale(duration: 400.ms, curve: Curves.easeOutBack);
  }
}
