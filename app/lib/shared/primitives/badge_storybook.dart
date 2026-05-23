// v18 D2.009 — BadgeStorybook: dev-only screen to preview all 38
// RivalaBadge instances in one scroll. Used to validate visual
// coherence across the registry without launching real screens.
//
// To wire up: add a route /dev/badges in app_router.dart and push
// from a debug tile in the profile settings.

import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/primitives/rivala_badge.dart';

class BadgeStorybook extends StatelessWidget {
  const BadgeStorybook({super.key});

  @override
  Widget build(BuildContext context) {
    final codes = RivalaBadge.allCodes.toList();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(
          'Badge Storybook · ${codes.length} codes',
          style: BrandTypography.display(fontSize: 16),
        ),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: codes.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.7,
        ),
        itemBuilder: (context, index) {
          final code = codes[index];
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RivalaBadge.fromCode(code, size: 96),
              const SizedBox(height: 8),
              Text(
                code,
                style: BrandTypography.mono(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.foreground,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          );
        },
      ),
    );
  }
}
