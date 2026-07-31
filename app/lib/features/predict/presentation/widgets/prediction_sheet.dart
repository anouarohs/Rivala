import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/models/prediction.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/theme/app_spacing.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/predict/data/prediction_repository.dart';
import 'package:rivala/features/store/presentation/widgets/booster_selector.dart';
import 'package:rivala/shared/dopamine/streak_multiplier_badge.dart';
import 'package:rivala/shared/primitives/minted_stub.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/rivala_button.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';

// ─── Entry point ──────────────────────────────────────────────────────────────

/// Shows the prediction bottom sheet for [match].
/// Returns the submitted [Prediction] if successful, or null if dismissed.
/// Opens the prediction sheet for [match].
///
/// v18.3.1 — Optional [initialPickType] + [initialSide] pre-fill the
/// sheet (the reusable "copy pick" / "stake it for real" infrastructure).
/// e.g. the Derby of the Day card passes the user's free combo pick so a
/// single tap escalates it into a real staked prediction. Also the future
/// tipster copy-pick (BetMines-style, S89 §1.3) will reuse this once
/// structured tipster picks are exposed.
///
/// [initialPickType] accepts the wire ids: '1x2' | 'exact_score' |
/// 'over_under_25' | 'btts'. [initialSide] is the 1X2 side ('home' |
/// 'draw' | 'away') when the type is 1x2.
Future<Prediction?> showPredictionSheet(
  BuildContext context, {
  required RivalaMatch match,
  String? initialPickType,
  String? initialSide,
}) {
  return showModalBottomSheet<Prediction>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _PredictionSheet(
      match: match,
      initialPickType: initialPickType,
      initialSide: initialSide,
    ),
  );
}

// ─── Pick types ───────────────────────────────────────────────────────────────

enum _PickType {
  type1x2,
  exactScore,
  overUnder25,
  btts,
}

extension _PickTypeExt on _PickType {
  String get id {
    switch (this) {
      case _PickType.type1x2:
        return '1x2';
      case _PickType.exactScore:
        return 'exact_score';
      case _PickType.overUnder25:
        return 'over_under_25';
      case _PickType.btts:
        return 'btts';
    }
  }

  String get shortLabel {
    switch (this) {
      case _PickType.type1x2:
        return '1X2';
      case _PickType.exactScore:
        return 'Score';
      case _PickType.overUnder25:
        return '+/- 2.5';
      case _PickType.btts:
        return 'BTTS';
    }
  }

  IconData get icon {
    switch (this) {
      case _PickType.type1x2:
        return Icons.sports_soccer;
      case _PickType.exactScore:
        return Icons.scoreboard_outlined;
      case _PickType.overUnder25:
        return Icons.show_chart;
      case _PickType.btts:
        return Icons.people_outline;
    }
  }
}

// ─── Constants ────────────────────────────────────────────────────────────────

const _kMinStake = 10;
const _kMaxStake = 1000;

// LES MULTIPLICATEURS DU DEVIS — un MIROIR du serveur, pas une source.
//
// Ces quatre valeurs sont identiques à `BASE_MULTIPLIERS` dans
// `supabase/functions/submit-prediction/index.ts:61`. Le gain affiché avant
// l'envoi est donc EXACTEMENT celui que le serveur écrira dans
// `potential_reward` — vérifié en S120, ligne à ligne.
//
// PIÈGE DORMANT, à connaître avant de « améliorer » ce devis :
// le serveur prétend préférer une cote réelle —
//   getOddsForPick(pick_type, pick_value, oddsSnapshot) ?? BASE_MULTIPLIERS[...]
// — mais il lit `odds_snapshot` sur la ligne du MATCH, or (a) sa requête ne
// sélectionne que `id, status, kickoff_at` et (b) `matches` n'a pas cette
// colonne : `odds_snapshot` appartient à `predictions` (migration 0006).
// Cette branche ne peut donc jamais s'exécuter, et les deux côtés s'accordent
// par accident.
//
// Le jour où de vraies cotes arrivent, le serveur paiera autre chose que ce
// qui a été promis ici, en silence. À ce moment-là le devis ne doit PAS être
// deviné plus finement côté client : il doit VENIR du serveur. Un écran qui
// annonce un gain et une base qui en verse un autre, c'est la confiance du
// joueur, pas un détail d'implémentation.
const _kBaseMultipliers = {
  '1x2': 2.0,
  'exact_score': 8.0,
  'over_under_25': 1.8,
  'btts': 1.75,
};

// ─── Sheet ────────────────────────────────────────────────────────────────────

class _PredictionSheet extends ConsumerStatefulWidget {
  const _PredictionSheet({
    required this.match,
    this.initialPickType,
    this.initialSide,
  });
  final RivalaMatch match;
  final String? initialPickType;
  final String? initialSide;

  @override
  ConsumerState<_PredictionSheet> createState() => _PredictionSheetState();
}

class _PredictionSheetState extends ConsumerState<_PredictionSheet> {
  _PickType _pickType = _PickType.type1x2;
  int _stake = 100;
  String? _boosterItemId;
  double _boosterMultiplier = 1;

  // 1X2 selection
  String _pick1x2 = 'home'; // 'home' | 'draw' | 'away'

  @override
  void initState() {
    super.initState();
    // v18.3.1 — apply optional pre-fill (copy pick / stake-it-for-real).
    final t = widget.initialPickType;
    if (t != null) {
      _pickType = switch (t) {
        'exact_score' => _PickType.exactScore,
        'over_under_25' => _PickType.overUnder25,
        'btts' => _PickType.btts,
        _ => _PickType.type1x2,
      };
    }
    final side = widget.initialSide;
    if (side != null && (side == 'home' || side == 'draw' || side == 'away')) {
      _pick1x2 = side;
    }
  }

  // Exact score
  int _homeGoals = 1;
  int _awayGoals = 0;

  // Over/Under
  String _pickOU = 'over'; // 'over' | 'under'

  // BTTS
  String _pickBTTS = 'yes'; // 'yes' | 'no'

  Map<String, dynamic> get _currentPickValue {
    switch (_pickType) {
      case _PickType.type1x2:
        return {'side': _pick1x2};
      case _PickType.exactScore:
        return {'score': '$_homeGoals-$_awayGoals'};
      case _PickType.overUnder25:
        return {'side': _pickOU};
      case _PickType.btts:
        return {'answer': _pickBTTS};
    }
  }

  double get _oddsMultiplier => _kBaseMultipliers[_pickType.id] ?? 2.0;

  int get _boosterCost => 0; // Simplified for now since we use inventory items

  int get _potentialReward =>
      (_stake * _oddsMultiplier * _boosterMultiplier).round();

  int get _totalCost => _stake;

  bool get _matchIsLocked {
    final now = DateTime.now();
    return widget.match.kickoffAt
        .subtract(const Duration(minutes: 5))
        .isBefore(now);
  }

  Future<void> _onConfirm() async {
    final notifier = ref.read(predictionSubmitProvider.notifier);
    final ok = await notifier.submit(
      matchId: widget.match.id,
      pickType: _pickType.id,
      pickValue: _currentPickValue,
      stakeCoins: _stake,
      inventoryItemId: _boosterItemId,
    );
    if (!mounted) return;
    if (ok == true) {
      final state = ref.read(predictionSubmitProvider);
      // [P12] Show success state and offer sharing
      if (state.submitted != null) {
        _showSuccessDialog(state.submitted as Prediction);
      }
    }
  }

  void _showSuccessDialog(Prediction prediction) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Center(
          child: Icon(Icons.check_circle_outline,
              color: AppColors.primary, size: 64),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'predict.success.title'.tr(),
              style: const TextStyle(
                color: AppColors.foreground,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'predict.success.subtitle'.tr(namedArgs: {'stake': '$_stake'}),
              style: const TextStyle(color: AppColors.mutedForeground),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            // S102 P1 — Minted Stub, "committed" variant: the stake ledger
            // line in teal, WITHOUT a hash strip. No block exists at pick
            // time (mining happens at settlement) so the stub never claims
            // one — proof language stays cryptographically true.
            Center(
              child: MintedStub(
                amount: -_stake,
                blockHash: '',
                label: 'wallet.reason.pick_stake'.tr(),
                accentColor: AppColors.primary,
                timestamp: DateTime.now(),
                width: 240,
              ),
            ),
            const SizedBox(height: AppSpacing.x2),
            // SPECS §6 — « ENGAGER → check popIn + **Annuler 5 s** → toast ».
            // La confirmation existait déjà (le check, le talon, le partage) ;
            // la rétractation, non. Cinq secondes, puis l'affordance s'efface
            // d'elle-même : une porte de sortie qui reste ouverte n'est plus
            // une rétractation, c'est de l'indécision entretenue.
            _UndoRow(prediction: prediction, stake: _stake),
            const SizedBox(height: AppSpacing.x3),
            RivalaButton(
              label: 'common.share_bonus'.tr(namedArgs: {'bonus': '50'}),
              leadingIcon: Icons.share,
              size: RivalaButtonSize.medium,
              onPressed: () async {
                // 1. Trigger backend mission
                await ref
                    .read(predictionRepositoryProvider)
                    .trackShareActivity();
                // 2. We skip native share logic for now or use a mock
                if (context.mounted) {
                  RivalaSnackbar.success(
                      context, 'predict.success.shared'.tr());
                  context.pop(); // pop dialog
                  context.pop(prediction); // pop sheet
                }
              },
            ),
            const SizedBox(height: AppSpacing.x2),
            RivalaButton(
              label: 'common.close'.tr(),
              variant: RivalaButtonVariant.ghost,
              tone: AppColors.mutedForeground,
              size: RivalaButtonSize.medium,
              onPressed: () {
                context.pop();
                context.pop(prediction);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final submitState = ref.watch(predictionSubmitProvider);
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          const _SheetHandle(),

          // Header
          _SheetHeader(match: widget.match),

          const Divider(color: AppColors.surfaceHover, height: 1),

          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Pick type selector
                  _SectionTitle('predict.type_title'.tr()),
                  const SizedBox(height: 10),
                  _PickTypeSelector(
                    selected: _pickType,
                    onSelect: (t) => setState(() => _pickType = t),
                  ),
                  const SizedBox(height: 20),

                  // Pick value
                  _SectionTitle('predict.choice_title'.tr()),
                  const SizedBox(height: 10),
                  _PickValueSelector(
                    pickType: _pickType,
                    match: widget.match,
                    pick1x2: _pick1x2,
                    pickOU: _pickOU,
                    pickBTTS: _pickBTTS,
                    homeGoals: _homeGoals,
                    awayGoals: _awayGoals,
                    onPick1x2: (v) => setState(() => _pick1x2 = v),
                    onPickOU: (v) => setState(() => _pickOU = v),
                    onPickBTTS: (v) => setState(() => _pickBTTS = v),
                    onHomeGoals: (v) => setState(() => _homeGoals = v),
                    onAwayGoals: (v) => setState(() => _awayGoals = v),
                  ),
                  const SizedBox(height: 20),

                  // Stake slider
                  _SectionTitle('predict.stake_title'.tr()),
                  const SizedBox(height: 4),
                  _StakeSlider(
                    value: _stake,
                    onChange: (v) => setState(() => _stake = v),
                  ),
                  const SizedBox(height: 20),

                  _SectionTitle('predict.booster_title'.tr()),
                  const SizedBox(height: 10),
                  BoosterSelector(
                    selectedItemId: _boosterItemId,
                    onSelected: (id, mult) => setState(() {
                      _boosterItemId = id;
                      _boosterMultiplier = mult;
                    }),
                  ),
                  const SizedBox(height: 20),

                  // Reward preview
                  _RewardPreview(
                    stake: _stake,
                    boosterCost: _boosterCost,
                    potentialReward: _potentialReward,
                    totalCost: _totalCost,
                    booster: _boosterMultiplier,
                  ),
                  const SizedBox(height: 16),

                  // Error
                  if (submitState.hasError == true) ...[
                    _ErrorBanner(submitState.error as String),
                    const SizedBox(height: 12),
                  ],

                  // CTA
                  _ConfirmButton(
                    isLoading: submitState.isLoading == true,
                    isLocked: _matchIsLocked,
                    onConfirm: _onConfirm,
                  ),

                  const SizedBox(height: 16),

                  // Disclaimer — never use gambling vocabulary
                  const _Disclaimer(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Sheet Handle ─────────────────────────────────────────────────────────────

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Center(
        child: Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.surfaceHover,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}

// ─── Sheet Header ─────────────────────────────────────────────────────────────

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.match});
  final RivalaMatch match;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'predict.title'.tr(),
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${context.getLocalizedHomeTeamName(match)} vs ${context.getLocalizedAwayTeamName(match)}',
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // Coin wallet balance (live)
          _CoinBadge(match: match),
        ],
      ),
    );
  }
}

class _CoinBadge extends ConsumerWidget {
  const _CoinBadge({required this.match});

  final RivalaMatch match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(watchCoinBalanceProvider);
    final balance = balanceAsync.valueOrNull ?? 0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        StreakMultiplierBadge(
          dense: true,
          matchHomeTeamName: context.getLocalizedHomeTeamName(match),
          matchAwayTeamName: context.getLocalizedAwayTeamName(match),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 10,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.toll_outlined,
                color: AppColors.primary,
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                '$balance',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Section Title ────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.mutedForeground,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );
  }
}

// ─── Pick Type Selector ───────────────────────────────────────────────────────

class _PickTypeSelector extends StatelessWidget {
  const _PickTypeSelector({
    required this.selected,
    required this.onSelect,
  });

  final _PickType selected;
  final ValueChanged<_PickType> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _PickType.values.map((t) {
        final isSelected = t == selected;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: t == _PickType.values.last ? 0 : 6,
            ),
            child: GestureDetector(
              onTap: () => onSelect(t),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withValues(alpha: 0.15)
                      : AppColors.surface3,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color:
                        isSelected ? AppColors.primary : AppColors.surfaceHover,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      t.icon,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.mutedForeground,
                      size: 18,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t.shortLabel,
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.mutedForeground,
                        fontSize: 10,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─── Pick Value Selector ──────────────────────────────────────────────────────

class _PickValueSelector extends StatelessWidget {
  const _PickValueSelector({
    required this.pickType,
    required this.match,
    required this.pick1x2,
    required this.pickOU,
    required this.pickBTTS,
    required this.homeGoals,
    required this.awayGoals,
    required this.onPick1x2,
    required this.onPickOU,
    required this.onPickBTTS,
    required this.onHomeGoals,
    required this.onAwayGoals,
  });

  final _PickType pickType;
  final RivalaMatch match;
  final String pick1x2;
  final String pickOU;
  final String pickBTTS;
  final int homeGoals;
  final int awayGoals;
  final ValueChanged<String> onPick1x2;
  final ValueChanged<String> onPickOU;
  final ValueChanged<String> onPickBTTS;
  final ValueChanged<int> onHomeGoals;
  final ValueChanged<int> onAwayGoals;

  @override
  Widget build(BuildContext context) {
    switch (pickType) {
      case _PickType.type1x2:
        return _Pick1X2Widget(
          match: match,
          selected: pick1x2,
          onSelect: onPick1x2,
        );
      case _PickType.exactScore:
        return _ExactScoreWidget(
          homeGoals: homeGoals,
          awayGoals: awayGoals,
          onHomeGoals: onHomeGoals,
          onAwayGoals: onAwayGoals,
          match: match,
        );
      case _PickType.overUnder25:
        return _OverUnderWidget(
          selected: pickOU,
          onSelect: onPickOU,
        );
      case _PickType.btts:
        return _BTTSWidget(
          selected: pickBTTS,
          onSelect: onPickBTTS,
        );
    }
  }
}

// ─ 1X2 ─

class _Pick1X2Widget extends StatelessWidget {
  const _Pick1X2Widget({
    required this.match,
    required this.selected,
    required this.onSelect,
  });

  final RivalaMatch match;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final home = context.getLocalizedHomeTeamName(match).split(' ').first;
    final away = context.getLocalizedAwayTeamName(match).split(' ').first;

    final options = [
      {'value': 'home', 'label': home.isNotEmpty ? home : '1'},
      {'value': 'draw', 'label': 'predict.labels.draw'.tr()},
      {'value': 'away', 'label': away.isNotEmpty ? away : '2'},
    ];

    return Row(
      children: options.map((o) {
        final val = o['value']!;
        final isSelected = val == selected;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: val == '2' ? 0 : 8,
            ),
            child: _PickOption(
              label: val,
              sublabel: o['label']!,
              isSelected: isSelected,
              onTap: () => onSelect(val),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─ Exact Score ─

class _ExactScoreWidget extends StatelessWidget {
  const _ExactScoreWidget({
    required this.homeGoals,
    required this.awayGoals,
    required this.onHomeGoals,
    required this.onAwayGoals,
    required this.match,
  });

  final int homeGoals;
  final int awayGoals;
  final ValueChanged<int> onHomeGoals;
  final ValueChanged<int> onAwayGoals;
  final RivalaMatch match;

  @override
  Widget build(BuildContext context) {
    final home = context.getLocalizedHomeTeamName(match).split(' ').first;
    final away = context.getLocalizedAwayTeamName(match).split(' ').first;

    return Row(
      children: [
        Expanded(
          child: _GoalStepper(
            label: home.isNotEmpty ? home : 'Dom.',
            value: homeGoals,
            onChanged: onHomeGoals,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            '-',
            style: TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: _GoalStepper(
            label: away.isNotEmpty ? away : 'Ext.',
            value: awayGoals,
            onChanged: onAwayGoals,
          ),
        ),
      ],
    );
  }
}

class _GoalStepper extends StatelessWidget {
  const _GoalStepper({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface3,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.surfaceHover),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 11,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _StepButton(
                icon: Icons.remove,
                onTap: () {
                  if (value > 0) onChanged(value - 1);
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '$value',
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              _StepButton(
                icon: Icons.add,
                onTap: () {
                  if (value < 9) onChanged(value + 1);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.surfaceHover,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.foreground, size: 16),
      ),
    );
  }
}

// ─ Over/Under ─

class _OverUnderWidget extends StatelessWidget {
  const _OverUnderWidget({
    required this.selected,
    required this.onSelect,
  });

  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _PickOption(
            label: '+2.5',
            sublabel: 'predict.labels.over'.tr(),
            isSelected: selected == 'over',
            onTap: () => onSelect('over'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _PickOption(
            label: '-2.5',
            sublabel: 'predict.labels.under_desc'.tr(),
            isSelected: selected == 'under',
            onTap: () => onSelect('under'),
          ),
        ),
      ],
    );
  }
}

// ─ BTTS ─

class _BTTSWidget extends StatelessWidget {
  const _BTTSWidget({
    required this.selected,
    required this.onSelect,
  });

  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _PickOption(
            label: 'predict.labels.yes'.tr(),
            sublabel: 'predict.labels.yes_desc'.tr(),
            isSelected: selected == 'yes',
            onTap: () => onSelect('yes'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _PickOption(
            label: 'predict.labels.no'.tr(),
            sublabel: 'predict.labels.no_desc'.tr(),
            isSelected: selected == 'no',
            onTap: () => onSelect('no'),
          ),
        ),
      ],
    );
  }
}

// ─ Generic pick option tile ─

class _PickOption extends StatelessWidget {
  const _PickOption({
    required this.label,
    required this.sublabel,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String sublabel;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.12)
              : AppColors.surface3,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.surfaceHover,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.primary : AppColors.foreground,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              sublabel,
              style: TextStyle(
                color: isSelected
                    ? AppColors.primary.withValues(alpha: 0.8)
                    : AppColors.mutedForeground,
                fontSize: 10,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Stake Slider ─────────────────────────────────────────────────────────────

class _StakeSlider extends StatelessWidget {
  const _StakeSlider({required this.value, required this.onChange});
  final int value;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$_kMinStake ${'common.coins_unit'.tr()}',
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 11,
              ),
            ),
            Row(
              children: [
                const Icon(
                  Icons.toll_outlined,
                  color: AppColors.primary,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Text(
                  '$value',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            Text(
              '$_kMaxStake ${'common.coins_unit'.tr()}',
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 11,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.surfaceHover,
            thumbColor: AppColors.primary,
            overlayColor: AppColors.primary.withValues(alpha: 0.12),
            trackHeight: 3,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
          ),
          child: Slider(
            value: value.toDouble(),
            min: _kMinStake.toDouble(),
            max: _kMaxStake.toDouble(),
            divisions: (_kMaxStake - _kMinStake) ~/ 10,
            onChanged: (v) {
              HapticFeedback.selectionClick();
              onChange(v.round());
            },
          ),
        ),
        // Quick stake buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [50, 100, 250, 500].map((amt) {
            final isSelected = value == amt;
            return GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onChange(amt);
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withValues(alpha: 0.15)
                      : AppColors.surface3,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color:
                        isSelected ? AppColors.primary : AppColors.surfaceHover,
                  ),
                ),
                child: Text(
                  '$amt',
                  style: TextStyle(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.mutedForeground,
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ─── Reward Preview ───────────────────────────────────────────────────────────

class _RewardPreview extends StatelessWidget {
  const _RewardPreview({
    required this.stake,
    required this.boosterCost,
    required this.potentialReward,
    required this.totalCost,
    required this.booster,
  });

  final int stake;
  final int boosterCost;
  final int potentialReward;
  final int totalCost;
  final double booster;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface3,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceHover),
      ),
      child: Column(
        children: [
          _PreviewRow(
              'predict.stake_title'.tr(), '$stake ${'common.coins_unit'.tr()}'),
          if (boosterCost > 0)
            _PreviewRow(
              '${'predict.booster_title'.tr()} ×$booster',
              '−$boosterCost ${'common.coins_unit'.tr()}',
              valueColor: AppColors.mutedForeground,
            ),
          const Divider(color: AppColors.surfaceHover, height: 16),
          _PreviewRow(
            'predict.cost_label'.tr(),
            '$totalCost ${'common.coins_unit'.tr()}',
            valueColor: AppColors.foreground,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'predict.reward_label'.tr(),
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Row(
                children: [
                  const Icon(
                    Icons.toll_outlined,
                    color: AppColors.primary,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$potentialReward',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border:
                  Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.security, color: AppColors.primary, size: 14),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'predict.cashback_info'.tr(),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow(this.label, this.value, {this.valueColor});
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 13,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? AppColors.secondaryForeground,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Error Banner ─────────────────────────────────────────────────────────────

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner(this.message);
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.loss.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.loss.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.loss, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.loss, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Confirm Button ───────────────────────────────────────────────────────────

class _ConfirmButton extends StatelessWidget {
  const _ConfirmButton({
    required this.isLoading,
    required this.isLocked,
    required this.onConfirm,
  });

  final bool isLoading;
  final bool isLocked;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final disabled = isLoading || isLocked;

    // S111 — canonical RivalaButton. Locked = secondary (disabled look);
    // active = teal primary. mediumImpact preserved (pick-lock = a domain
    // event per HAPTIC_TAXONOMY, stronger than the button's press feedback).
    return RivalaButton(
      label:
          isLocked ? 'predict.submit_disabled'.tr() : 'predict.submit'.tr(),
      onPressed: disabled
          ? null
          : () {
              HapticFeedback.mediumImpact();
              onConfirm();
            },
      isLoading: isLoading,
      variant: isLocked
          ? RivalaButtonVariant.secondary
          : RivalaButtonVariant.primary,
    );
  }
}

// ─── Disclaimer ───────────────────────────────────────────────────────────────

class _Disclaimer extends StatelessWidget {
  const _Disclaimer();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'disclaimer.tokens'.tr(),
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontSize: 10,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          'disclaimer.service'.tr(),
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontSize: 10,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// La fenêtre de rétractation de cinq secondes.
///
/// Deux décisions qui ne se voient pas :
///
/// 1. **Le décompte est cosmétique, la règle est serveur.** On affiche 5,
///    `cancel_prediction` en tolère 15 (migration 0165). Si on s'était fié à
///    ce compteur pour autoriser l'annulation, changer l'heure du téléphone
///    aurait suffi à rouvrir la fenêtre. L'horloge locale ne décide de rien.
///
/// 2. **L'affordance disparaît, elle ne se grise pas.** Un bouton désactivé
///    reste une invitation qui dit non. Passé le délai, l'engagement est
///    simplement pris — c'est le sens du geste.
class _UndoRow extends ConsumerStatefulWidget {
  const _UndoRow({required this.prediction, required this.stake});

  final Prediction prediction;
  final int stake;

  @override
  ConsumerState<_UndoRow> createState() => _UndoRowState();
}

class _UndoRowState extends ConsumerState<_UndoRow> {
  static const _window = 5;

  Timer? _ticker;
  int _left = _window;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _left--);
      if (_left <= 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _undo() async {
    setState(() => _busy = true);
    try {
      final refunded = await ref
          .read(predictionRepositoryProvider)
          .cancelPrediction(widget.prediction.id);
      if (!mounted) return;
      // Le solde et l'historique portent tous deux le prono : les deux
      // doivent oublier. Ne rafraîchir que l'un laisse un écran qui montre
      // une mise déjà rendue.
      ref
        ..invalidate(watchCoinBalanceProvider)
        ..invalidate(myPredictionHistoryProvider);
      Navigator.of(context).pop(); // le dialogue
      Navigator.of(context).pop(); // la feuille
      RivalaSnackbar.success(
        context,
        'predict.undo.done'.tr(namedArgs: {'coins': '$refunded'}),
      );
    } on PredictionException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      // On dit ce que le serveur a répondu — « fenêtre fermée », « match
      // commencé » — plutôt qu'un « échec » qui laisse le joueur croire à
      // un bug alors que la règle a simplement joué.
      RivalaSnackbar.error(context, e.localizedMessage());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_left <= 0) return const SizedBox.shrink();

    return TextButton(
      onPressed: _busy ? null : _undo,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.mutedForeground,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      child: Text(
        'predict.undo.cta'.tr(namedArgs: {'seconds': '$_left'}),
        style: BrandTypography.mono(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.mutedForeground,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
