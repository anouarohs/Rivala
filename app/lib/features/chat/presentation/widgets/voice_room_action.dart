import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/chat/data/voice_provider.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

class VoiceRoomAction extends ConsumerWidget {
  const VoiceRoomAction({required this.roomId, super.key});
  final String roomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(voiceProvider(roomId));
    final voiceEnabled =
        ref.watch(featureFlagProvider('voice_rooms_enabled')).valueOrNull ==
            'true';
    final participantCount = state.participantCount;

    return GestureDetector(
      onTap:
          voiceEnabled ? () => context.push('/chat/room/$roomId/voice') : null,
      child: Container(
        margin: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: (voiceEnabled ? AppColors.primary : AppColors.surface3)
              .withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: (voiceEnabled ? AppColors.primary : AppColors.surfaceHover)
                .withValues(alpha: 0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: (voiceEnabled ? AppColors.primary : AppColors.surfaceHover)
                  .withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            _LiveBadge(
                isActive:
                    state.connectionState == VoiceConnectionState.connected),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SALON VOCAL',
                    style: BrandTypography.mono(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: AppColors.foreground,
                      letterSpacing: 1,
                    ),
                  ),
                  Text(
                    voiceEnabled
                        ? 'voice_room.supporters_connected'.tr(args: <String>[
                            '${participantCount > 0 ? participantCount : 0}'
                          ])
                        : 'voice_room.coming_soon'.tr(),
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              voiceEnabled ? Icons.chevron_right : Icons.mic_off_outlined,
              color:
                  voiceEnabled ? AppColors.primary : AppColors.mutedForeground,
              size: 20,
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2, end: 0);
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge({required this.isActive});
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.2),
        shape: BoxShape.circle,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Icon(Icons.mic, color: AppColors.primary, size: 18),
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(
                    color: AppColors.leaderboardRadialInner, width: 2),
              ),
            ),
          ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1.seconds),
        ],
      ),
    );
  }
}
