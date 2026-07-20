import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/theme/app_spacing.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/dopamine/dopamine_specs.dart';
import 'package:rivala/shared/identity/rivala_icons.dart';

/// S112 — the MINING HERO: the big gold coin the founder kept missing
/// ("je ne vois pas le bouton de mining"). Replaces the buried, error-
/// hiding `HomePowerChip`. Recipe from the tap-to-earn research (Notcoin/
/// Hamster) + doctrine: coin = GOLD (value), glow = TEAL (brand), never
/// violet. Full juice: breathing idle · squash on tap (elasticOut) · ring
/// shockwave · haptic · energy bar. ALWAYS renders — offline degrades to a
/// calm "ready" state, it never vanishes.
class MiningHero extends StatefulWidget {
  const MiningHero({
    required this.energy,
    required this.ready,
    required this.label,
    super.key,
    this.onCharge,
    this.coinSize = 168,
  });

  /// Energy fill 0..1 (drives the bar).
  final double energy;

  /// Ready to charge → the coin pulses and taps fire [onCharge].
  final bool ready;

  /// State line under the bar ("CHARGE NOW" / countdown "02:14:33").
  final String label;

  final VoidCallback? onCharge;
  final double coinSize;

  @override
  State<MiningHero> createState() => _MiningHeroState();
}

class _MiningHeroState extends State<MiningHero>
    with TickerProviderStateMixin {
  late final AnimationController _breathe;
  late final AnimationController _shock;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    // S116 Passe 2 — timings from DopamineSpecs (Claude Design library),
    // no longer invented per surface.
    _breathe = AnimationController(
      vsync: this,
      duration: DopamineSpecs.coinBreathe,
    )..repeat(reverse: true);
    _shock = AnimationController(
      vsync: this,
      duration: DopamineSpecs.coinShockwave,
    );
  }

  @override
  void dispose() {
    _breathe.dispose();
    _shock.dispose();
    super.dispose();
  }

  void _tap() {
    if (!widget.ready || widget.onCharge == null) return;
    HapticFeedback.lightImpact();
    _shock.forward(from: 0);
    widget.onCharge!.call();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    final size = widget.coinSize;
    final ready = widget.ready;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── The coin + glow + shockwave ──────────────────────────────
        SizedBox(
          width: size * 1.7,
          height: size * 1.7,
          child: GestureDetector(
            onTapDown: ready ? (_) => setState(() => _pressed = true) : null,
            onTapUp: ready ? (_) => setState(() => _pressed = false) : null,
            onTapCancel: ready ? () => setState(() => _pressed = false) : null,
            onTap: _tap,
            child: AnimatedBuilder(
              animation: Listenable.merge([_breathe, _shock]),
              builder: (context, _) {
                final breath = reduce ? 0.0 : _breathe.value;
                final glow = 0.28 + 0.14 * breath;
                final idleScale = reduce ? 1.0 : (1.0 + 0.03 * breath);
                final pressScale =
                    _pressed ? DopamineSpecs.coinTapScale : 1.0;
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // shockwave ring (only while _shock runs)
                    if (_shock.isAnimating)
                      CustomPaint(
                        size: Size(size * 1.7, size * 1.7),
                        painter: _ShockRingPainter(
                          t: _shock.value,
                          color: AppColors.primary,
                        ),
                      ),
                    // glow halo — teal (brand) + gold warmth
                    Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: ready
                            ? [
                                BoxShadow(
                                  color: AppColors.primary
                                      .withValues(alpha: glow),
                                  blurRadius: 56,
                                  spreadRadius: 4,
                                ),
                                BoxShadow(
                                  color: AppColors.goldBrand
                                      .withValues(alpha: 0.22),
                                  blurRadius: 22,
                                ),
                              ]
                            : [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.4),
                                  blurRadius: 24,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                      ),
                    ),
                    // the coin
                    AnimatedScale(
                      scale: idleScale * pressScale,
                      duration: DopamineSpecs.coinTap,
                      curve: DopamineSpecs.coinTapCurve,
                      child: Opacity(
                        opacity: ready ? 1 : 0.5,
                        child: RivalaIcons.coin(size: size),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.x4),

        // ── Energy bar ───────────────────────────────────────────────
        SizedBox(
          width: size * 1.5,
          child: Column(
            children: [
              Container(
                height: 12,
                decoration: BoxDecoration(
                  color: const Color(0xFF0B1620),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: widget.energy.clamp(0.02, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.goldBrand],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.7),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.x3),
              // state line
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    ready ? Icons.bolt_rounded : Icons.schedule_rounded,
                    size: 16,
                    color: ready ? AppColors.primary : AppColors.mutedForeground,
                  ),
                  const SizedBox(width: AppSpacing.x2),
                  // S114 — Flexible + ellipsis: the state line takes real
                  // i18n strings now ("Next reward · +20 R-Coins", Arabic),
                  // and an unbounded Text overflowed the 1.5×coin bar.
                  Flexible(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BrandTypography.speed(
                        fontSize: 15,
                        color: ready
                            ? AppColors.primary
                            : AppColors.mutedForeground,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Expanding + fading ring emitted on a successful charge tap.
class _ShockRingPainter extends CustomPainter {
  _ShockRingPainter({required this.t, required this.color});
  final double t; // 0..1
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    // S116 Passe 2 — the ring expands .3 → 2.2 of the coin radius (design
    // spec). It used to stop at half the widget width, so it died just
    // inside the halo instead of visibly escaping the coin.
    final coinRadius = size.width / 2 / 1.7; // widget box is 1.7× the coin
    final scale = DopamineSpecs.coinShockFrom +
        (DopamineSpecs.coinShockTo - DopamineSpecs.coinShockFrom) *
            Curves.easeOut.transform(t);
    final r = coinRadius * scale;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * (1 - t)
        ..color = color.withValues(alpha: 0.6 * (1 - t)),
    );
  }

  @override
  bool shouldRepaint(covariant _ShockRingPainter old) => old.t != t;
}
