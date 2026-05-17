import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';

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

  @override
  Widget build(BuildContext context) {
    final isFollowed = _isFollowedOverride ?? widget.tipster.isFollowedByMe;

    return SizedBox(
      height: widget.isFullWidth ? 44 : 32,
      width: widget.isFullWidth ? double.infinity : null,
      child: ElevatedButton(
        onPressed: _isPending ? null : _toggleFollow,
        style: ElevatedButton.styleFrom(
          backgroundColor: isFollowed ? AppColors.surface3 : AppColors.primary,
          foregroundColor: isFollowed ? AppColors.foreground : Colors.black,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(widget.isFullWidth ? 12 : 16),
          ),
          padding:
              EdgeInsets.symmetric(horizontal: widget.isFullWidth ? 0 : 16),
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
            : Text(
                isFollowed ? 'FOLLOWING' : 'FOLLOW',
                style: BrandTypography.display(
                  fontSize: widget.isFullWidth ? 14 : 12,
                  fontWeight: FontWeight.w800,
                  color: isFollowed ? AppColors.foreground : Colors.black,
                  letterSpacing: widget.isFullWidth ? 1.0 : 0,
                ),
              ),
      ),
    );
  }

  Future<void> _toggleFollow() async {
    final repo = ref.read(tipsterRepositoryProvider);
    final isFollowing = _isFollowedOverride ?? widget.tipster.isFollowedByMe;

    setState(() {
      _isPending = true;
      _isFollowedOverride = !isFollowing;
    });

    unawaited(HapticFeedback.selectionClick());

    try {
      if (isFollowing) {
        await repo.unfollowTipster(widget.tipster.userId);
      } else {
        await repo.followTipster(widget.tipster.userId);
      }
    } on Exception catch (e) {
      // Revert on error
      setState(() {
        _isFollowedOverride = isFollowing;
      });
      if (mounted) {
        RivalaSnackbar.error(context, e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isPending = false);
      }
    }
  }
}
