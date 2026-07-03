import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_card.dart';

final tournamentEndDateProvider = FutureProvider<DateTime?>((ref) async {
  final supabase = ref.watch(supabaseClientProvider);

  try {
    final response = await supabase
        .from('feature_flags')
        .select('value')
        .eq('key', 'tournament_end_date')
        .maybeSingle();

    final rawValue = response?['value'] as String?;
    if (rawValue == null || rawValue.isEmpty) {
      return null;
    }

    return DateTime.tryParse(rawValue);
  } on Object {
    return null;
  }
});

class TournamentBanner extends StatefulWidget {
  const TournamentBanner({
    required this.endDate,
    super.key,
  });

  final DateTime endDate;

  @override
  State<TournamentBanner> createState() => _TournamentBannerState();
}

class _TournamentBannerState extends State<TournamentBanner> {
  late Timer _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remaining = widget.endDate.difference(_now);
    if (remaining.isNegative) {
      return const SizedBox.shrink();
    }

    final days = remaining.inDays;
    final hours = remaining.inHours.remainder(24);
    final minutes = remaining.inMinutes.remainder(60);

    return GestureDetector(
      onTap: () => context.push('/tournament-hub'),
      child: ArenaCard(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        borderColor: AppColors.primary.withValues(alpha: 0.5),
        glowColor: AppColors.primary.withValues(alpha: 0.1),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              top: -20,
              child: const Icon(
                Icons.emoji_events,
                size: 100,
                color: Color(0x0D00F2FF),
              ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 3.seconds),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                    )
                        .animate(onPlay: (c) => c.repeat())
                        .fade(duration: 1.seconds, curve: Curves.easeInOut),
                    const SizedBox(width: 8),
                    // S100 Speed Slant + speed type: live = in motion.
                    Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.skewX(-8 * 3.14159 / 180),
                      child: Text(
                        'tournament.banner_live'.tr().toUpperCase(),
                        style: BrandTypography.speed(
                          color: Colors.redAccent,
                          fontSize: 11,
                          letterSpacing: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'tournament.banner_title'.tr().toUpperCase(),
                  style: BrandTypography.swagger(
                    color: AppColors.foreground,
                    fontSize: 24,
                  ),
                ),
                const Text(
                  'Le Top 10 recevra des Badges Légendaires uniques.',
                  style: TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _TimerSegment(value: _formatUnit(days), label: 'DAYS'),
                    const _TimerSeparator(),
                    _TimerSegment(value: _formatUnit(hours), label: 'HRS'),
                    const _TimerSeparator(),
                    _TimerSegment(value: _formatUnit(minutes), label: 'MIN'),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatUnit(int value) => value.toString().padLeft(2, '0');
}

class _TimerSegment extends StatelessWidget {
  const _TimerSegment({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: BrandTypography.mono(
            color: AppColors.primary,
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontSize: 8,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}

class _TimerSeparator extends StatelessWidget {
  const _TimerSeparator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 12),
      child: Text(
        ':',
        style: TextStyle(
          color: AppColors.mutedForeground,
          fontSize: 20,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
