import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/services/audio_haptic_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/dopamine/confetti_overlay.dart';
import 'package:rivala/shared/dopamine/glow_pulse.dart';

class GoalCelebrationData {
  const GoalCelebrationData({
    required this.title,
    required this.teamName,
    this.teamLogo,
    this.minute,
    this.scorerName,
    this.pickStatusLabel,
  });

  final String title;
  final String teamName;
  final String? teamLogo;
  final int? minute;
  final String? scorerName;
  final String? pickStatusLabel;
}

/// D2.025 - Match goal choreography (2s).
///
/// Full sequence: flash (white overlay 100ms) + bump (scale 1.05 → 1.0) +
/// confetti (ConfettiPreset.bigWin, capped at 2s per D3.027) +
/// audio (playGoal) + haptic (heavyImpact).
///
/// The [WidgetRef] parameter is optional; when provided, fires
/// AudioHapticService.goalReceived() for the audio+haptic sync.
Future<void> showGoalCelebrationOverlay(
  BuildContext context, {
  required GoalCelebrationData data,
  VoidCallback? onDismissed,
  WidgetRef? ref,
}) {
  // D2.025: fire audio + haptic immediately on entry.
  if (ref != null) {
    ref.read(audioHapticServiceProvider).goalReceived();
  }

  final overlay = Overlay.of(context, rootOverlay: true);
  final completer = Completer<void>();
  late final OverlayEntry entry;

  void dismiss() {
    if (entry.mounted) entry.remove();
    onDismissed?.call();
    if (!completer.isCompleted) completer.complete();
  }

  entry = OverlayEntry(
    builder: (_) => GoalCelebrationOverlay(
      data: data,
      onDismissed: dismiss,
    ),
  );

  overlay.insert(entry);
  return completer.future;
}

class GoalCelebrationOverlay extends StatefulWidget {
  const GoalCelebrationOverlay({
    required this.data,
    this.onDismissed,
    super.key,
  });

  final GoalCelebrationData data;
  final VoidCallback? onDismissed;

  @override
  State<GoalCelebrationOverlay> createState() => _GoalCelebrationOverlayState();
}

class _GoalCelebrationOverlayState extends State<GoalCelebrationOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _autoDismissTimer;
  bool _dismissed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..forward();
    _autoDismissTimer = Timer(
      const Duration(milliseconds: 1800),
      _dismiss,
    );
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _dismiss() {
    if (_dismissed) return;
    _dismissed = true;
    widget.onDismissed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final motionDisabled = MediaQuery.disableAnimationsOf(context);

    return Directionality(
      textDirection: Directionality.of(context),
      child: Material(
        color: Colors.transparent,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _dismiss,
          child: ConfettiOverlay(
            preset: ConfettiPreset.bigWin,
            play: !motionDisabled,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final progress = motionDisabled ? 1.0 : _controller.value;
                final opacity = _opacityFor(progress);
                final scale = _scaleFor(progress);

                return Opacity(
                  opacity: opacity,
                  child: Transform.scale(
                    scale: scale,
                    child: child,
                  ),
                );
              },
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.background.withValues(alpha: 0.78),
                ),
                child: SafeArea(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 24,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _TeamMark(
                            logo: widget.data.teamLogo,
                            fallbackName: widget.data.teamName,
                          ),
                          const SizedBox(height: 22),
                          Text(
                            widget.data.title,
                            textDirection: ui.TextDirection.ltr,
                            textAlign: TextAlign.center,
                            style: BrandTypography.displayLarge.copyWith(
                              fontSize: 76,
                              height: 0.92,
                              letterSpacing: 0,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _headline,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: BrandTypography.displaySmall.copyWith(
                              color: AppColors.foreground,
                            ),
                          ),
                          if (widget.data.scorerName != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              widget.data.scorerName!,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: BrandTypography.bodyMedium.copyWith(
                                color: AppColors.secondaryForeground,
                              ),
                            ),
                          ],
                          if (widget.data.pickStatusLabel != null) ...[
                            const SizedBox(height: 18),
                            GlowPulse(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.32,
                                    ),
                                  ),
                                ),
                                child: Padding(
                                  padding:
                                      const EdgeInsetsDirectional.symmetric(
                                    horizontal: 14,
                                    vertical: 9,
                                  ),
                                  child: Text(
                                    widget.data.pickStatusLabel!,
                                    textAlign: TextAlign.center,
                                    style: BrandTypography.monoSmall.copyWith(
                                      color: AppColors.primary,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String get _headline {
    final minute = widget.data.minute;
    final minutePrefix = minute == null ? '' : "${_latinInt(minute)}' - ";
    return '$minutePrefix${widget.data.teamName}';
  }

  double _opacityFor(double progress) {
    if (progress < 0.18) {
      return Curves.easeOut.transform(progress / 0.18);
    }
    if (progress > 0.72) {
      final fade = ((progress - 0.72) / 0.28).clamp(0.0, 1.0);
      return 1 - Curves.easeIn.transform(fade);
    }
    return 1;
  }

  double _scaleFor(double progress) {
    if (progress < 0.18) {
      final enter = Curves.easeOutBack.transform(progress / 0.18);
      return 0.5 + 0.5 * enter;
    }
    if (progress > 0.72) {
      final exit = ((progress - 0.72) / 0.28).clamp(0.0, 1.0);
      return 1 - 0.05 * Curves.easeIn.transform(exit);
    }
    return 1;
  }
}

class _TeamMark extends StatelessWidget {
  const _TeamMark({
    required this.fallbackName,
    this.logo,
  });

  final String fallbackName;
  final String? logo;

  @override
  Widget build(BuildContext context) {
    final initials = fallbackName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part.characters.first.toUpperCase())
        .join();

    return GlowPulse(
      radius: 40,
      child: Container(
        width: 96,
        height: 96,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.34),
          ),
        ),
        child: logo == null || logo!.isEmpty
            ? Center(
                child: Text(
                  initials.isEmpty ? '-' : initials,
                  textAlign: TextAlign.center,
                  style: BrandTypography.displayMedium.copyWith(
                    color: AppColors.primary,
                    letterSpacing: 0,
                  ),
                ),
              )
            : CachedNetworkImage(
                imageUrl: logo!,
                fit: BoxFit.contain,
                fadeInDuration: const Duration(milliseconds: 120),
                errorWidget: (_, __, ___) => const Icon(
                  Icons.sports_soccer,
                  color: AppColors.primary,
                  size: 36,
                ),
              ),
      ),
    );
  }
}

String _latinInt(int value) {
  return math.max(value, 0).toString();
}
