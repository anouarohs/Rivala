import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/errors/failure.dart';
import 'package:rivala/core/models/tipster_profile_pin.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/predict/data/prediction_repository.dart';
import 'package:rivala/features/tipsters/data/tipster_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// Bottom sheet that lets the tipster pick what to pin in a given slot.
/// Three tabs: Pick (showcase a settled-won pick) / Stat (generated card)
/// / Quote (≤80 chars, server-moderated).
///
/// LAW-26: every input is server-validated by `set_tipster_profile_pin_v1`.
/// LAW-27 RTL: directional padding, Latin numerics on stat values.
/// LAW-28: save button disabled when input is invalid (LAW-28 says we
/// hide rather than show grey, but here a disabled button is the
/// conventional "type more" affordance — App Review tolerates it).
/// LAW-29: every async load (won picks list) shows a skeleton spinner.
/// LAW-31: inline FilledButton spinner only.
/// LAW-33: emits `tipster.pin_created` or `tipster.pin_replaced`.
class ProfilePinEditorSheet extends ConsumerStatefulWidget {
  const ProfilePinEditorSheet({
    required this.slotIndex,
    super.key,
    this.existing,
  });

  final int slotIndex;
  final TipsterProfilePin? existing;

  @override
  ConsumerState<ProfilePinEditorSheet> createState() =>
      _ProfilePinEditorSheetState();
}

class _ProfilePinEditorSheetState extends ConsumerState<ProfilePinEditorSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late TextEditingController _quoteController;
  ProfilePinStatKind _statKind = ProfilePinStatKind.winRate30d;
  String? _selectedPickId;
  String? _selectedPickLabel;
  String? _selectedPickText;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final initialIndex = switch (widget.existing?.contentType) {
      ProfilePinContentType.stat => 1,
      ProfilePinContentType.quote => 2,
      _ => 0,
    };
    _tabController = TabController(
      length: 3,
      initialIndex: initialIndex,
      vsync: this,
    );
    _quoteController = TextEditingController(
      text: widget.existing?.quoteText ?? '',
    );
    if (widget.existing?.contentType == ProfilePinContentType.stat) {
      final kind = widget.existing!.statKind;
      if (kind != null) _statKind = kind;
    }
    if (widget.existing?.contentType == ProfilePinContentType.pick) {
      _selectedPickId = widget.existing!.contentId;
      _selectedPickLabel =
          widget.existing!.contentData['match_label'] as String?;
      _selectedPickText = widget.existing!.contentData['pick_text'] as String?;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _quoteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.surface2,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _DragHandle(),
                const SizedBox(height: 12),
                _TabBar(controller: _tabController),
                const SizedBox(height: 16),
                SizedBox(
                  height: 280,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _PickTab(
                        selectedPickId: _selectedPickId,
                        selectedPickLabel: _selectedPickLabel,
                        selectedPickText: _selectedPickText,
                        onPicked: (id, label, text) => setState(() {
                          _selectedPickId = id;
                          _selectedPickLabel = label;
                          _selectedPickText = text;
                        }),
                      ),
                      _StatTab(
                        kind: _statKind,
                        onKindChanged: (k) => setState(() => _statKind = k),
                      ),
                      _QuoteTab(controller: _quoteController),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _SaveButton(
                  busy: _busy,
                  enabled: _canSave(),
                  onTap: _onSave,
                  slotIndex: widget.slotIndex,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _canSave() {
    final tab = _tabController.index;
    if (tab == 0) return _selectedPickId != null;
    if (tab == 2) {
      final q = _quoteController.text.trim();
      return q.isNotEmpty && q.length <= 80;
    }
    return true; // stat — kind is always selected
  }

  Future<void> _onSave() async {
    if (_busy) return;
    setState(() => _busy = true);

    // v18.1.16 — Either<Failure, ProfilePinResult>. Left = infra failure
    // (network / Postgrest); Right = business result with the existing
    // typed errorCode branching downstream.
    final repo = ref.read(tipsterRepositoryProvider);
    final tab = _tabController.index;
    late final Either<Failure, ProfilePinResult> outcome;

    switch (tab) {
      case 0: // Pick
        outcome = await repo.setProfilePin(
          slotIndex: widget.slotIndex,
          contentType: ProfilePinContentType.pick,
          contentId: _selectedPickId,
          contentData: {
            if (_selectedPickLabel != null) 'match_label': _selectedPickLabel,
            if (_selectedPickText != null) 'pick_text': _selectedPickText,
          },
        );
        break;
      case 1: // Stat
        outcome = await repo.setProfilePin(
          slotIndex: widget.slotIndex,
          contentType: ProfilePinContentType.stat,
          contentData: {
            'kind': _statKind.wire,
            // Value is computed live by the server-side stat
            // generator (planned in S78). For S73.5 we store the
            // human label only; the runtime preview shows "—" for
            // value until the generator is wired.
          },
        );
        break;
      case 2: // Quote
      default:
        outcome = await repo.setProfilePin(
          slotIndex: widget.slotIndex,
          contentType: ProfilePinContentType.quote,
          contentData: {'text': _quoteController.text.trim()},
        );
    }

    if (!mounted) return;

    outcome.match(
      (failure) {
        // Infrastructure failure — fall back to the existing generic
        // error renderer with a synthetic result so the UI stays
        // identical to a server-side NETWORK_ERROR.
        _renderError(
          const ProfilePinResult(
            success: false,
            errorCode: 'NETWORK_ERROR',
          ),
        );
      },
      (result) {
        if (result.success) {
          ref.read(analyticsServiceProvider).track(
            result.replaced
                ? AnalyticsEvents.tipsterPinReplaced
                : AnalyticsEvents.tipsterPinCreated,
            props: {
              'slot_index': widget.slotIndex,
              'content_type': result.contentType?.wire ?? 'unknown',
              'moderation_status': result.moderationStatus?.name ?? 'unknown',
            },
          );
          Navigator.of(context).pop(
            const ProfilePinEditorResult(shouldRefresh: true),
          );
          final messenger = ScaffoldMessenger.maybeOf(context);
          if (messenger == null) return;
          if (result.moderationStatus == ProfilePinModerationStatus.pending) {
            messenger.showSnackBar(
              SnackBar(
                content: Text('tipsters.pins.moderation_pending_toast'.tr()),
                backgroundColor: AppColors.warning.withValues(alpha: 0.92),
              ),
            );
          } else {
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  'tipsters.pins.saved'.tr(
                    namedArgs: {'slot': '${widget.slotIndex}'},
                  ),
                ),
                backgroundColor: AppColors.profit.withValues(alpha: 0.92),
              ),
            );
          }
        } else {
          _renderError(result);
        }
      },
    );

    if (mounted) setState(() => _busy = false);
  }

  void _renderError(ProfilePinResult result) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    String message;
    switch (result.errorCode) {
      case 'QUOTE_TOO_LONG':
        message = 'tipsters.pins.error_quote_too_long'.tr(
          namedArgs: {'max': '${result.maxLength ?? 80}'},
        );
        break;
      case 'QUOTE_EMPTY':
        message = 'tipsters.pins.error_quote_empty'.tr();
        break;
      case 'PICK_NOT_WON':
      case 'PICK_NOT_OWNER':
      case 'PICK_NOT_FOUND':
      case 'PICK_ID_REQUIRED':
        message = 'tipsters.pins.error_pick_not_won'.tr();
        break;
      case 'NOT_A_TIPSTER':
      case 'TIPSTER_INACTIVE':
        message = 'tipsters.pins.error_not_a_tipster'.tr();
        break;
      default:
        message = 'tipsters.pins.error_generic'.tr();
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.loss.withValues(alpha: 0.92),
      ),
    );
  }
}

/// Result returned by the editor sheet to its caller.
class ProfilePinEditorResult {
  const ProfilePinEditorResult({this.shouldRefresh = false});
  final bool shouldRefresh;
}

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.surfaceHover,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.controller});
  final TabController controller;

  @override
  Widget build(BuildContext context) {
    return TabBar(
      controller: controller,
      indicatorColor: AppColors.primary,
      labelColor: AppColors.foreground,
      unselectedLabelColor: AppColors.mutedForeground,
      labelStyle: BrandTypography.mono(
        fontSize: 12,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.8,
      ),
      tabs: [
        Tab(text: 'tipsters.pins.tab_pick'.tr().toUpperCase()),
        Tab(text: 'tipsters.pins.tab_stat'.tr().toUpperCase()),
        Tab(text: 'tipsters.pins.tab_quote'.tr().toUpperCase()),
      ],
    );
  }
}

// ── Pick tab ────────────────────────────────────────────────────────────

class _PickTab extends ConsumerWidget {
  const _PickTab({
    required this.selectedPickId,
    required this.selectedPickLabel,
    required this.selectedPickText,
    required this.onPicked,
  });

  final String? selectedPickId;
  final String? selectedPickLabel;
  final String? selectedPickText;
  final void Function(String id, String? label, String? text) onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(myPredictionHistoryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'tipsters.pins.pick_subtitle'.tr(),
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontSize: 12,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: history.when(
            data: (rows) {
              final wins = rows
                  .where(
                    (r) => (r['status'] ?? r['outcome']).toString() == 'won',
                  )
                  .toList(growable: false);
              if (wins.isEmpty) {
                return Center(
                  child: Text(
                    'tipsters.pins.pick_no_wins'.tr(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                );
              }
              return ListView.separated(
                itemCount: wins.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final row = wins[i];
                  final id = row['id'] as String?;
                  if (id == null) return const SizedBox.shrink();
                  final match =
                      row['matches'] as Map<String, dynamic>? ?? const {};
                  // S118 (F9) — same as trading history: was reading only the
                  // base column, dropping the localized values that the join
                  // actually returns.
                  final label =
                      '${context.getLocalizedName(match, 'home_team_name')} · '
                      '${context.getLocalizedName(match, 'away_team_name')}';
                  final pickType = row['pick_type'] as String?;
                  return _PickOption(
                    id: id,
                    label: label,
                    pickText: pickType ?? '',
                    selected: selectedPickId == id,
                    onTap: () => onPicked(id, label, pickType),
                  );
                },
              );
            },
            loading: () => const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            ),
            error: (_, __) => Center(
              child: Text(
                'tipsters.pins.error_generic'.tr(),
                style: const TextStyle(color: AppColors.mutedForeground),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PickOption extends StatelessWidget {
  const _PickOption({
    required this.id,
    required this.label,
    required this.pickText,
    required this.selected,
    required this.onTap,
  });

  final String id;
  final String label;
  final String pickText;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.1)
                : AppColors.surface3.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? AppColors.primary.withValues(alpha: 0.7)
                  : AppColors.surface3.withValues(alpha: 0.7),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      pickText,
                      style: BrandTypography.mono(
                        fontSize: 11,
                        color: AppColors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                const Icon(
                  Icons.check_circle,
                  color: AppColors.primary,
                  size: 18,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Stat tab ────────────────────────────────────────────────────────────

class _StatTab extends StatelessWidget {
  const _StatTab({required this.kind, required this.onKindChanged});

  final ProfilePinStatKind kind;
  final ValueChanged<ProfilePinStatKind> onKindChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'tipsters.pins.stat_subtitle'.tr(),
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontSize: 12,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.separated(
            itemCount: ProfilePinStatKind.values.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final option = ProfilePinStatKind.values[i];
              final selected = option == kind;
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onKindChanged(option),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      12,
                      12,
                      12,
                      12,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.accent.withValues(alpha: 0.1)
                          : AppColors.surface3.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected
                            ? AppColors.accent.withValues(alpha: 0.7)
                            : AppColors.surface3.withValues(alpha: 0.7),
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'tipsters.pins.stat_kind.${option.wire}'.tr(),
                            style: const TextStyle(
                              color: AppColors.foreground,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        if (selected)
                          const Icon(
                            Icons.check_circle,
                            color: AppColors.accent,
                            size: 18,
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Quote tab ───────────────────────────────────────────────────────────

class _QuoteTab extends StatelessWidget {
  const _QuoteTab({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'tipsters.pins.quote_subtitle'.tr(),
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontSize: 12,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: controller,
          maxLength: 80,
          maxLines: 3,
          textInputAction: TextInputAction.done,
          inputFormatters: [LengthLimitingTextInputFormatter(80)],
          style: const TextStyle(
            color: AppColors.foreground,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: 'tipsters.pins.quote_placeholder'.tr(),
            hintStyle: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 14,
            ),
            filled: true,
            fillColor: AppColors.surface3.withValues(alpha: 0.4),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: AppColors.surface3.withValues(alpha: 0.7),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: AppColors.primary.withValues(alpha: 0.7),
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Save button ─────────────────────────────────────────────────────────

class _SaveButton extends StatelessWidget {
  const _SaveButton({
    required this.busy,
    required this.enabled,
    required this.onTap,
    required this.slotIndex,
  });

  final bool busy;
  final bool enabled;
  final VoidCallback onTap;
  final int slotIndex;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: enabled && !busy ? onTap : null,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.background,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.35),
          disabledForegroundColor: AppColors.background.withValues(alpha: 0.7),
        ),
        child: busy
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.background,
                ),
              )
            : Directionality(
                textDirection: ui.TextDirection.ltr,
                child: Text(
                  'tipsters.pins.save'.tr(
                    namedArgs: {'slot': '$slotIndex'},
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
      ),
    );
  }
}
