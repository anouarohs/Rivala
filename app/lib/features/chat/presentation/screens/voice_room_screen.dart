import 'package:easy_localization/easy_localization.dart';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/chat/data/voice_provider.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';

class VoiceRoomScreen extends ConsumerStatefulWidget {
  const VoiceRoomScreen({required this.roomId, super.key});
  final String roomId;

  @override
  ConsumerState<VoiceRoomScreen> createState() => _VoiceRoomScreenState();
}

class _VoiceRoomScreenState extends ConsumerState<VoiceRoomScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveCtrl;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(vsync: this, duration: 1.seconds)..repeat();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final voiceEnabled =
          ref.read(featureFlagProvider('voice_rooms_enabled')).valueOrNull ==
              'true';
      if (voiceEnabled) {
        ref.read(voiceProvider(widget.roomId).notifier).connect(widget.roomId);
      }
    });
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final voiceEnabled =
        ref.watch(featureFlagProvider('voice_rooms_enabled')).valueOrNull ==
            'true';
    final state = ref.watch(voiceProvider(widget.roomId));

    if (!voiceEnabled) {
      return ArenaScaffold(
        showBackButton: true,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.mic_off_outlined,
                color: AppColors.mutedForeground,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                'SALONS VOCAUX',
                style: BrandTypography.display(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: AppColors.foreground,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'voice_room.coming_soon'.tr(),
                style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ArenaScaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Perspective Background (Deep Arena)
          _buildBackground(),

          // 2. Main Content
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context, state),
                const Spacer(),

                // 3. Central Voice Pulse & Participants
                _ArenaVoiceHub(state: state, waveCtrl: _waveCtrl),

                const Spacer(),

                // 4. Luxury Controls
                _VoiceControls(roomId: widget.roomId, state: state),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          radius: 1.2,
          colors: [
            AppColors.leaderboardRadialOuter,
            AppColors.leaderboardRadialInner,
          ],
        ),
      ),
      child: Opacity(
        opacity: 0.05,
        child: CustomPaint(painter: _GridPainter()),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, VoiceRoomState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              ref.read(voiceProvider(widget.roomId).notifier).disconnect();
              context.pop();
            },
            icon: const Icon(Icons.close, color: AppColors.foreground),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SALON VOCAL ELITE'.toUpperCase(),
                style: BrandTypography.display(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  color: AppColors.foreground,
                  letterSpacing: 2,
                ),
              ),
              Row(
                children: [
                  Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                              color: AppColors.primary, shape: BoxShape.circle))
                      .animate(onPlay: (c) => c.repeat())
                      .shimmer(),
                  const SizedBox(width: 8),
                  Text(
                      'voice_room.members_connected'.tr(
                          args: <String>['${state.participantCount}']),
                      style: const TextStyle(
                          color: AppColors.mutedForeground,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ArenaVoiceHub extends StatelessWidget {
  const _ArenaVoiceHub({required this.state, required this.waveCtrl});
  final VoiceRoomState state;
  final AnimationController waveCtrl;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 350,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Glow
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.05),
              boxShadow: [
                BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    blurRadius: 100,
                    spreadRadius: 20)
              ],
            ),
          ),

          // Audio Wave Visualizer
          _UHDWaveVisualizer(
            controller: waveCtrl,
            active: state.connectionState == VoiceConnectionState.connected &&
                !state.isMuted,
            volume: state.currentVolume,
          ),

          // Participant Circle (Mock)
          ...List.generate(6, (i) {
            final angle = (i * 60) * (pi / 180);
            return _ParticipantNode(
              isSpeaking: state.activeSpeakingUserIds.contains('user_${i % 2}'),
              angle: angle,
            );
          }),
        ],
      ),
    );
  }
}

class _UHDWaveVisualizer extends StatelessWidget {
  const _UHDWaveVisualizer(
      {required this.controller, required this.active, required this.volume});
  final AnimationController controller;
  final bool active;
  final double volume;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return CustomPaint(
          size: const Size(220, 220),
          painter: _WavePainter(
              progress: controller.value, active: active, volume: volume),
        );
      },
    );
  }
}

class _ParticipantNode extends StatelessWidget {
  const _ParticipantNode({required this.isSpeaking, required this.angle});
  final bool isSpeaking;
  final double angle;

  @override
  Widget build(BuildContext context) {
    const double radius = 120;
    final x = cos(angle) * radius;
    final y = sin(angle) * radius;

    return Transform.translate(
      offset: Offset(x, y),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
              color: isSpeaking ? AppColors.primary : Colors.white24,
              width: isSpeaking ? 3 : 1),
          boxShadow: isSpeaking
              ? [
                  BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.4),
                      blurRadius: 15)
                ]
              : null,
        ),
        child: ClipOval(
            child: Container(
                color: AppColors.surface3,
                child: const Center(
                    child:
                        Icon(Icons.person, color: Colors.white24, size: 24)))),
      ).animate(target: isSpeaking ? 1 : 0).scale(
          begin: const Offset(1, 1),
          end: const Offset(1.15, 1.15),
          duration: 200.ms,
          curve: Curves.easeOutBack),
    );
  }
}

class _VoiceControls extends StatelessWidget {
  const _VoiceControls({required this.roomId, required this.state});
  final String roomId;
  final VoiceRoomState state;

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ControlButton(icon: Icons.settings_outlined, onTap: () {}),
            const SizedBox(width: 32),
            _ControlButton(
              icon: state.isMuted ? Icons.mic_off : Icons.mic,
              color: state.isMuted ? AppColors.loss : AppColors.primary,
              onTap: () =>
                  ref.read(voiceProvider(roomId).notifier).toggleMute(),
              isLarge: true,
            ),
            const SizedBox(width: 32),
            _ControlButton(
              icon: Icons.exit_to_app,
              color: AppColors.loss.withValues(alpha: 0.8),
              onTap: () {
                ref.read(voiceProvider(roomId).notifier).disconnect();
                context.pop();
              },
            ),
          ],
        );
      },
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton(
      {required this.icon,
      required this.onTap,
      this.color,
      this.isLarge = false});
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;
  final bool isLarge;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: isLarge ? 72 : 56,
        height: isLarge ? 72 : 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: (color ?? Colors.white10).withValues(alpha: 0.1),
          border: Border.all(
              color: (color ?? Colors.white24).withValues(alpha: 0.3)),
          boxShadow: isLarge
              ? [
                  BoxShadow(
                      color:
                          (color ?? AppColors.primary).withValues(alpha: 0.1),
                      blurRadius: 20)
                ]
              : null,
        ),
        child:
            Icon(icon, color: color ?? Colors.white70, size: isLarge ? 32 : 24),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter(
      {required this.progress, required this.active, required this.volume});
  final double progress;
  final bool active;
  final double volume;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = AppColors.primary.withValues(alpha: active ? 0.3 : 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    if (!active) {
      canvas.drawCircle(center, 80, paint);
      return;
    }

    // Adjust base radius and expansion based on real volume
    final baseRadius = 60 + (20 * volume);
    final maxExpansion = 80 + (40 * volume);

    for (var i = 0; i < 3; i++) {
      final currentProgress = (progress + (i * 0.3)) % 1.0;
      final radius = baseRadius + (maxExpansion * currentProgress);
      final opacity = 1.0 - currentProgress;
      paint.color = AppColors.primary
          .withValues(alpha: opacity * 0.4 * volume.clamp(0.2, 1.0));
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) => true;
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 0.5;
    for (double i = 0; i < size.width; i += 40) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += 40) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
