import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/tipster_profile_pin.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/features/tipsters/presentation/widgets/profile_pin_editor_sheet.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// "Highlights" section on a tipster's profile. Shows up to 3 pin slots
/// (pick / stat / quote). Owner sees an Edit / Remove control on each
/// slot; public viewers see only approved content.
///
/// LAW-26: every slot's content shape is server-validated; the widget
/// only renders.
/// LAW-27 RTL: directional padding everywhere.
/// LAW-28: empty slots show a tappable placeholder for the owner only.
/// LAW-29: server-pending quotes show a "pending moderation" hint to
/// the owner instead of a blank slot.
class ProfilePinsSection extends ConsumerWidget {
  const ProfilePinsSection({
    required this.tipsterId,
    required this.isOwner,
    super.key,
  });

  final String tipsterId;
  final bool isOwner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pinsAsync = ref.watch(tipsterProfilePinsProvider(tipsterId));

    return pinsAsync.when(
      data: (pins) {
        // Public viewers should only see approved pins. Owner sees all.
        final visible = isOwner
            ? pins
            : pins.where((p) => p.isApproved).toList(growable: false);

        // Hide the entire section for public viewers when there is
        // nothing approved (LAW-28: render nothing rather than fake).
        if (!isOwner && visible.isEmpty) return const SizedBox.shrink();

        final pinBySlot = <int, TipsterProfilePin>{
          for (final p in visible) p.slotIndex: p,
        };

        return Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'tipsters.pins.section_title'.tr(),
                style: BrandTypography.mono(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: AppColors.foreground,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isOwner
                    ? 'tipsters.pins.section_subtitle_owner'.tr()
                    : 'tipsters.pins.section_subtitle_public'.tr(),
                style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 12),
              for (var i = 1; i <= 3; i++)
                Padding(
                  padding: const EdgeInsetsDirectional.only(bottom: 10),
                  child: _PinSlot(
                    slotIndex: i,
                    pin: pinBySlot[i],
                    isOwner: isOwner,
                    tipsterId: tipsterId,
                  ),
                ),
            ],
          ),
        );
      },
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _PinSlot extends ConsumerWidget {
  const _PinSlot({
    required this.slotIndex,
    required this.pin,
    required this.isOwner,
    required this.tipsterId,
  });

  final int slotIndex;
  final TipsterProfilePin? pin;
  final bool isOwner;
  final String tipsterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (pin == null) {
      // Public viewers don't see empty slots (filtered out by parent).
      return _EmptySlot(
        slotIndex: slotIndex,
        onTap: () => _openEditor(context, ref, null),
      );
    }

    final p = pin!;
    final accent = _accentFor(p.contentType);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isOwner ? () => _openEditor(context, ref, p) : null,
        borderRadius: BorderRadius.circular(14),
        // v18.2.11 P1.13 — Premium pin row container with accent-tinted
        // gradient backdrop + outer shadow. Matches the chrome framing
        // language from ClubCrestPremium + TipsterCard + MatchCard.
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 12, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.surface3.withValues(alpha: 0.72),
                AppColors.surface2.withValues(alpha: 0.55),
              ],
            ),
            border: Border.all(color: accent.withValues(alpha: 0.45)),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.12),
                blurRadius: 12,
                spreadRadius: -3,
              ),
            ],
          ),
          child: Row(
            children: [
              // v18.2.11 P1.13 — Premium slot number badge with accent
              // chrome ring + radial gradient inner backdrop. Per-content-
              // type accent (primary for pick, accent for stat, divElite
              // for quote) preserved.
              _PremiumSlotBadge(slotIndex: slotIndex, accent: accent),
              const SizedBox(width: 12),
              Expanded(child: _slotPreview(p)),
              if (isOwner) ...[
                const SizedBox(width: 8),
                _OwnerActions(pin: p),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _slotPreview(TipsterProfilePin p) {
    switch (p.contentType) {
      case ProfilePinContentType.pick:
        return _PickPreview(pin: p);
      case ProfilePinContentType.stat:
        return _StatPreview(pin: p);
      case ProfilePinContentType.quote:
        return _QuotePreview(pin: p);
    }
  }

  Color _accentFor(ProfilePinContentType type) {
    switch (type) {
      case ProfilePinContentType.pick:
        return AppColors.primary;
      case ProfilePinContentType.stat:
        return AppColors.accent;
      case ProfilePinContentType.quote:
        return AppColors.divElite;
    }
  }

  Future<void> _openEditor(
    BuildContext context,
    WidgetRef ref,
    TipsterProfilePin? existing,
  ) async {
    if (!isOwner) return;
    final result = await showModalBottomSheet<ProfilePinEditorResult?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ProfilePinEditorSheet(
        slotIndex: slotIndex,
        existing: existing,
      ),
    );
    if (result == null || !context.mounted) return;
    if (result.shouldRefresh) {
      ref.invalidate(tipsterProfilePinsProvider(tipsterId));
    }
  }
}

class _EmptySlot extends StatelessWidget {
  const _EmptySlot({required this.slotIndex, required this.onTap});

  final int slotIndex;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: DottedBorderContainer(
          slotIndex: slotIndex,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 14,
              vertical: 16,
            ),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.mutedForeground.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$slotIndex',
                    style: BrandTypography.mono(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: AppColors.mutedForeground,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'tipsters.pins.empty_owner'.tr(),
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
                const Icon(
                  Icons.add_rounded,
                  color: AppColors.mutedForeground,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Soft dashed border placeholder. We avoid a full custom painter since
/// the dashed look is achievable with a translucent border on the
/// surface-3 background.
class DottedBorderContainer extends StatelessWidget {
  const DottedBorderContainer({
    required this.slotIndex,
    required this.child,
    super.key,
  });

  final int slotIndex;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface3.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.mutedForeground.withValues(alpha: 0.3),
        ),
      ),
      child: child,
    );
  }
}

class _PickPreview extends StatelessWidget {
  const _PickPreview({required this.pin});

  final TipsterProfilePin pin;

  @override
  Widget build(BuildContext context) {
    final teams = pin.contentData['match_label'] as String? ??
        pin.contentData['headline'] as String? ??
        pin.contentId ??
        '';
    final pickText = pin.contentData['pick_text'] as String?;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'tipsters.pins.tab_pick'.tr().toUpperCase(),
          style: BrandTypography.mono(
            fontSize: 9,
            fontWeight: FontWeight.w900,
            color: AppColors.primary,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          teams.isEmpty ? '—' : teams,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.foreground,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
        if (pickText != null && pickText.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            pickText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: BrandTypography.mono(
              fontSize: 11,
              color: AppColors.mutedForeground,
            ),
          ),
        ],
      ],
    );
  }
}

class _StatPreview extends StatelessWidget {
  const _StatPreview({required this.pin});

  final TipsterProfilePin pin;

  @override
  Widget build(BuildContext context) {
    final kind = pin.statKind;
    final value = pin.statValue ?? '—';
    final kindLabel = kind == null
        ? 'tipsters.pins.tab_stat'.tr()
        : 'tipsters.pins.stat_kind.${kind.wire}'.tr();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          kindLabel.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: BrandTypography.mono(
            fontSize: 9,
            fontWeight: FontWeight.w900,
            color: AppColors.accent,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: BrandTypography.mono(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: AppColors.foreground,
          ),
        ),
      ],
    );
  }
}

class _QuotePreview extends StatelessWidget {
  const _QuotePreview({required this.pin});

  final TipsterProfilePin pin;

  @override
  Widget build(BuildContext context) {
    final text = pin.quoteText ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'tipsters.pins.tab_quote'.tr().toUpperCase(),
              style: BrandTypography.mono(
                fontSize: 9,
                fontWeight: FontWeight.w900,
                color: AppColors.divElite,
                letterSpacing: 1.2,
              ),
            ),
            if (pin.isPending) ...[
              const SizedBox(width: 6),
              _ModerationBadge(label: 'tipsters.pins.quote_pending'.tr()),
            ] else if (pin.isRejected) ...[
              const SizedBox(width: 6),
              _ModerationBadge(
                label: 'tipsters.pins.quote_rejected'.tr(),
                tone: _BadgeTone.error,
              ),
            ],
          ],
        ),
        const SizedBox(height: 2),
        Text(
          '"$text"',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.foreground,
            fontStyle: FontStyle.italic,
            fontSize: 13,
            height: 1.3,
          ),
        ),
      ],
    );
  }
}

enum _BadgeTone { warning, error }

class _ModerationBadge extends StatelessWidget {
  const _ModerationBadge({
    required this.label,
    this.tone = _BadgeTone.warning,
  });

  final String label;
  final _BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final color = tone == _BadgeTone.error ? AppColors.loss : AppColors.warning;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 6,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: BrandTypography.mono(
          fontSize: 8,
          fontWeight: FontWeight.w800,
          color: color,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

class _OwnerActions extends ConsumerWidget {
  const _OwnerActions({required this.pin});

  final TipsterProfilePin pin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Tap on the slot itself opens the editor; this menu handles only
    // Remove. Keeping it scoped means the popup never has a no-op
    // "Edit" entry (LAW-28: every menu item is wired or absent).
    return IconButton(
      tooltip: 'tipsters.pins.delete'.tr(),
      icon: const Icon(
        Icons.delete_outline,
        color: AppColors.loss,
        size: 18,
      ),
      onPressed: () async {
        // v18.1.10 — fpdart Either<Failure, Unit>. We fold so the analytics
        // event always fires, and the snackbar reflects the typed Failure
        // subtype instead of a stringly-typed bool.
        final result = await ref
            .read(tipsterRepositoryProvider)
            .deleteProfilePin(pin.slotIndex);
        if (!context.mounted) return;
        ref.read(analyticsServiceProvider).track(
          AnalyticsEvents.tipsterPinDeleted,
          props: {
            'slot_index': pin.slotIndex,
            'content_type': pin.contentType.wire,
          },
        );
        final messenger = ScaffoldMessenger.maybeOf(context);
        result.match(
          (_) {
            messenger?.showSnackBar(
              SnackBar(
                content: Text('tipsters.pins.error_generic'.tr()),
                backgroundColor: AppColors.loss.withValues(alpha: 0.92),
              ),
            );
          },
          (_) {
            messenger?.showSnackBar(
              SnackBar(
                content: Text(
                  'tipsters.pins.deleted'.tr(
                    namedArgs: {'slot': '${pin.slotIndex}'},
                  ),
                ),
                backgroundColor: AppColors.profit.withValues(alpha: 0.92),
              ),
            );
            ref.invalidate(tipsterProfilePinsProvider(pin.tipsterId));
          },
        );
      },
    );
  }
}

/// v18.2.11 P1.13 — Premium slot number badge with accent-tinted chrome
/// ring + radial gradient inner backdrop. Replaces the legacy flat
/// accent-colored container. Matches the chrome framing language from
/// ClubCrestPremium + TipsterCard + MatchCard + Onboarding club picker.
class _PremiumSlotBadge extends StatelessWidget {
  const _PremiumSlotBadge({required this.slotIndex, required this.accent});

  final int slotIndex;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    const size = 32.0;
    const ringWidth = 1.5;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9),
        // Accent-tinted chrome ring (gradient between accent variations
        // for richer surface depth than flat color).
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.72),
            accent.withValues(alpha: 0.40),
            accent.withValues(alpha: 0.58),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.28),
            blurRadius: 10,
            spreadRadius: -2,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(ringWidth),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(7.5),
            // Radial gradient inner backdrop for depth.
            gradient: RadialGradient(
              center: const Alignment(-0.3, -0.3),
              radius: 1.1,
              colors: [
                accent.withValues(alpha: 0.20),
                accent.withValues(alpha: 0.08),
              ],
            ),
          ),
          child: Center(
            child: Text(
              '$slotIndex',
              style: BrandTypography.mono(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: accent,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
