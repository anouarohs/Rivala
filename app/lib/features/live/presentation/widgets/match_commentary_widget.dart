import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/models/match_commentary.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

class MatchCommentaryWidget extends StatelessWidget {
  const MatchCommentaryWidget({required this.commentaries, super.key});
  final List<MatchCommentary> commentaries;

  @override
  Widget build(BuildContext context) {
    return Column(
      children:
          commentaries.map((c) => _CommentaryItem(commentary: c)).toList(),
    );
  }
}

class _CommentaryItem extends StatelessWidget {
  const _CommentaryItem({required this.commentary});
  final MatchCommentary commentary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: commentary.isCritical
                  ? AppColors.primary.withValues(alpha: 0.1)
                  : AppColors.surface3,
              borderRadius: BorderRadius.circular(4),
              border: commentary.isCritical
                  ? Border.all(color: AppColors.primary.withValues(alpha: 0.3))
                  : null,
            ),
            child: Text(
              "${commentary.minute}'",
              style: BrandTypography.mono(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: commentary.isCritical
                    ? AppColors.primary
                    : AppColors.mutedForeground,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              commentary.text,
              style: TextStyle(
                color: commentary.isCritical
                    ? Colors.white
                    : AppColors.secondaryForeground,
                fontSize: 12,
                fontWeight:
                    commentary.isCritical ? FontWeight.w700 : FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.1, end: 0);
  }
}
