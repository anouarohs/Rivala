import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/home/presentation/widgets/activity_feed.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';

class GlobalActivityScreen extends StatelessWidget {
  const GlobalActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ArenaScaffold(
      showBackButton: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 60, 24, 24),
            child: Text(
              'ACTIVITÉ GLOBALE'.toUpperCase(),
              style: BrandTypography.display(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: AppColors.foreground,
                letterSpacing: 2,
              ),
            ),
          ),
          const Expanded(
            child: ActivityFeed(),
          ),
        ],
      ),
    );
  }
}
