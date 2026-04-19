import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/football_field_pattern.dart';

/// A universal Scaffold wrapper that ensures visual consistency
/// across the "Arena" application.
class ArenaScaffold extends StatelessWidget {
  const ArenaScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.extendBodyBehindAppBar = true,
    this.extendBody = true,
    this.floatingActionButton,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final bool extendBodyBehindAppBar;
  final bool extendBody;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 1. Base Background DNA
        const Scaffold(
          backgroundColor: AppColors.background,
        ),
        
        // 2. Football Pattern Layer
        const Positioned.fill(
          child: FootballFieldPattern(
            opacity: 0.03,
            color: AppColors.primary,
          ),
        ),

        // 3. The Active Scaffold
        Scaffold(
          backgroundColor: Colors.transparent, // Let DNA show through
          extendBodyBehindAppBar: extendBodyBehindAppBar,
          extendBody: extendBody,
          appBar: appBar,
          body: body,
          bottomNavigationBar: bottomNavigationBar,
          floatingActionButton: floatingActionButton,
        ),
      ],
    );
  }
}
