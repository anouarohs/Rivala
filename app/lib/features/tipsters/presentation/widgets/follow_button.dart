import 'package:easy_localization/easy_localization.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:rivala/core/errors/failure.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';

/// Follow/Following toggle button on the tipster surface.
///
/// v18.0.16 — premium polish per the design inspiration brief
/// (directives #2 microinteraction haptic and animation):
///   - Optimistic UI (state flips immediately, reverts on error) — kept
///   - Compound haptic: selectionClick on tap, mediumImpact on success,
///     lightImpact on revert (so the thumb registers the outcome
///     before the eye does, per the Android haptic UX 2026 spec)
///   - 250ms cross-fade between FOLLOW <-> FOLLOWING labels
///   - 0.95 press-scale pulse via AnimatedScale (260ms easeOutCubic)
///   - Pending state still uses a spinner (CTA is non-interactive)
class FollowButton extends ConsumerStatefulWidget {
  const FollowButton({
    required this.tipster,
    super.key,
    this.isFullWidth = false,
  });

  final TipsterProfile tipster;
  final bool isFullWidth;

  @override
  ConsumerState<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends ConsumerState<FollowButton> {
  bool? _isFollowedOverride;
  bool _isPending = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isFollowed = _isFollowedOverride ?? widget.tipster.isFollowedByMe;

    final button = SizedBox(
      height: widget.isFullWidth ? 44 : 32,
      width: widget.isFullWidth ? double.infinity : null,
      child: ElevatedButton(
        onPressed: _isPending ? null : _toggleFollow,
        onLongPress: () {}, // suppresses default long-press tooltip behaviour
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) =>
              isFollowed ? AppColors.surface3 : AppColors.primary),
          foregroundColor: WidgetStateProperty.resolveWith((states) =>
              isFollowed ? AppColors.foreground : Colors.black),
          elevation: WidgetStateProperty.all(0),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius:
                  BorderRadius.circular(widget.isFullWidth ? 12 : 16),
            ),
          ),
          padding: WidgetStateProperty.all(
            EdgeInsets.symmetric(horizontal: widget.isFullWidth ? 0 : 16),
          ),
        ),
        child: _isPending
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.foreground,
                ),
              )
            : AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, anim) {
                  return FadeTransition(
                    opacity: anim,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.92, end: 1.0).animate(
                        CurvedAnimation(parent: anim, curve: Curves.easeOut),
                      ),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  isFollowed ? 'tipsters.following'.tr() : 'tipsters.follow_cta'.tr(),
                  // Key on the label so AnimatedSwitcher actually swaps.
                  key: ValueKey<bool>(isFollowed),
                  style: BrandTypography.display(
                    fontSize: widget.isFullWidth ? 14 : 12,
                    fontWeight: FontWeight.w800,
                    color: isFollowed ? AppColors.foreground : Colors.black,
                    letterSpacing: widget.isFullWidth ? 1.0 : 0,
                  ),
                ),
              ),
      ),
    );

    return Listener(
      onPointerDown: (_) => setState(() => _isPressed = true),
      onPointerUp: (_) => setState(() => _isPressed = false),
      onPointerCancel: (_) => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: button,
      ),
    );
  }

  Future<void> _toggleFollow() async {
    final repo = ref.read(tipsterRepositoryProvider);
    final wasFollowing = _isFollowedOverride ?? widget.tipster.isFollowedByMe;

    setState(() {
      _isPending = true;
      _isFollowedOverride = !wasFollowing;
    });

    // Tap acknowledgement haptic — fires immediately so the thumb gets
    // confirmation even before the network roundtrip.
    unawaited(HapticFeedback.selectionClick());

    // v18.1.9 — fpdart Either<Failure, Unit> pattern. We fold instead of
    // try/catch so failure types are exhaustive at the call site.
    final result = wasFollowing
        ? await repo.unfollowTipster(widget.tipster.userId)
        : await repo.followTipster(widget.tipster.userId);

    if (!mounted) return;

    result.match(
      // ── Failure branch — pattern-match on the typed Failure subtype
      // so the snackbar copy reflects the actual cause.
      (failure) {
        // Revert optimistic state
        setState(() => _isFollowedOverride = wasFollowing);
        unawaited(HapticFeedback.lightImpact());
        final message = switch (failure) {
          NetworkFailure() => 'tipsters.follow_error.network'.tr(),
          AuthFailure() => 'tipsters.follow_error.auth'.tr(),
          ValidationFailure() => 'tipsters.follow_error.in_flight'.tr(),
          ServerFailure() => 'tipsters.follow_error.server'.tr(),
        };
        RivalaSnackbar.error(context, message);
      },
      // ── Success branch — heavier haptic "ack" telling the user it landed.
      (_) => unawaited(HapticFeedback.mediumImpact()),
    );

    if (mounted) {
      setState(() => _isPending = false);
    }
  }
}
