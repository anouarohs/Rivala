import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:confetti/confetti.dart';
import 'dart:ui' as ui;
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/models/prediction.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/core/utils/performance_utils.dart';
import 'package:rivala/features/predict/data/prediction_repository.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/features/store/presentation/widgets/booster_selector.dart';
import 'package:rivala/features/store/data/store_repository.dart';

// ─── Entry point ──────────────────────────────────────────────────────────────

/// Shows the prediction bottom sheet for [match].
/// Returns the submitted [Prediction] if successful, or null if dismissed.
Future<Prediction?> showPredictionSheet(
  BuildContext context, {
  required RivalaMatch match,
}) {
  return showModalBottomSheet<Prediction>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _PredictionSheet(match: match),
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
      case _PickType.type1x2: return '1x2';
      case _PickType.exactScore: return 'exact_score';
      case _PickType.overUnder25: return 'over_under_25';
      case _PickType.btts: return 'btts';
    }
  }

  String get label {
    switch (this) {
      case _PickType.type1x2: return 'predict.types.1x2'.tr();
      case _PickType.exactScore: return 'predict.types.score'.tr();
      case _PickType.overUnder25: return 'predict.types.ou25'.tr();
      case _PickType.btts: return 'predict.types.btts'.tr();
    }
  }

  String get shortLabel {
    switch (this) {
      case _PickType.type1x2: return '1X2';
      case _PickType.exactScore: return 'Score';
      case _PickType.overUnder25: return '+/- 2.5';
      case _PickType.btts: return 'BTTS';
    }
  }

  IconData get icon {
    switch (this) {
      case _PickType.type1x2: return Icons.sports_soccer;
      case _PickType.exactScore: return Icons.scoreboard_outlined;
      case _PickType.overUnder25: return Icons.show_chart;
      case _PickType.btts: return Icons.people_outline;
    }
  }
}

// ─── Constants ────────────────────────────────────────────────────────────────

const _kMinStake = 10;
const _kMaxStake = 1000;

// Booster costs in coins (0 = free)
const _kBoosterCosts = {1: 0, 2: 50, 3: 150};

// Approximate multiplier values for reward preview when no real odds available
const _kBaseMultipliers = {
  '1x2': 2.0,
  'exact_score': 8.0,
  'over_under_25': 1.8,
  'btts': 1.75,
};

// ─── Sheet ────────────────────────────────────────────────────────────────────

class _PredictionSheet extends ConsumerStatefulWidget {
  const _PredictionSheet({required this.match});
  final RivalaMatch match;

  @override
  ConsumerState<_PredictionSheet> createState() => _PredictionSheetState();
}

class _PredictionSheetState extends ConsumerState<_PredictionSheet> {
  _PickType _pickType = _PickType.type1x2;
  int _stake = 100;
  String? _boosterItemId;
  double _boosterMultiplier = 1.0;

  // 1X2 selection
  String _pick1x2 = 'home'; // 'home' | 'draw' | 'away'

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

  double get _oddsMultiplier =>
      _kBaseMultipliers[_pickType.id] ?? 2.0;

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
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Center(
          child: Icon(Icons.check_circle_outline, color: AppColors.primary, size: 64),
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
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () async {
                // 1. Trigger backend mission
                await ref.read(predictionRepositoryProvider).trackShareActivity();
                // 2. We skip native share logic for now or use a mock
                if (context.mounted) {
                   ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('predict.success.shared'.tr())),
                  );
                  context.pop(); // pop dialog
                  context.pop(prediction); // pop sheet
                }
              },
              icon: const Icon(Icons.share, size: 18),
              label: Text('common.share_bonus'.tr(namedArgs: {'bonus': '50'})),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                minimumSize: const Size(double.infinity, 44),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            TextButton(
              onPressed: () {
                context.pop();
                context.pop(prediction);
              },
              child: Text('common.close'.tr(), style: const TextStyle(color: AppColors.mutedForeground)),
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
          _SheetHandle(),

          // Header
          _SheetHeader(match: widget.match),

          const Divider(color: AppColors.surfaceHover, height: 1),

          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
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
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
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
          _CoinBadge(),
        ],
      ),
    );
  }
}

class _CoinBadge extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(watchCoinBalanceProvider);
    final balance = balanceAsync.valueOrNull ?? 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.toll_outlined,
              color: AppColors.primary, size: 14),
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
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.surfaceHover,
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
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            '-',
            style: const TextStyle(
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
                color: isSelected
                    ? AppColors.primary
                    : AppColors.foreground,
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
              '$_kMinStake ' + 'common.coins_unit'.tr(),
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 11,
              ),
            ),
            Row(
              children: [
                const Icon(Icons.toll_outlined,
                    color: AppColors.primary, size: 14),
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
              '$_kMaxStake ' + 'common.coins_unit'.tr(),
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
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withValues(alpha: 0.15)
                      : AppColors.surface3,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.surfaceHover,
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

// ─── Booster Selector ─────────────────────────────────────────────────────────

class _BoosterSelector extends StatelessWidget {
  const _BoosterSelector({
    required this.selected,
    required this.onSelect,
  });

  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final options = [
      {'value': 1, 'label': '×1', 'cost': 'common.free'.tr(), 'desc': 'predict.boosters.x1_desc'.tr()},
      {'value': 2, 'label': '×2', 'cost': '50 ' + 'common.coins_unit'.tr(), 'desc': 'predict.boosters.x2_desc'.tr()},
      {'value': 3, 'label': '×3', 'cost': '150 ' + 'common.coins_unit'.tr(), 'desc': 'predict.boosters.x3_desc'.tr()},
    ];

    return Row(
      children: options.asMap().entries.map((entry) {
        final idx = entry.key;
        final o = entry.value;
        final val = o['value'] as int;
        final isSelected = val == selected;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: idx < options.length - 1 ? 8 : 0),
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onSelect(val);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.accent.withValues(alpha: 0.12)
                      : AppColors.surface3,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.accent
                        : AppColors.surfaceHover,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      o['label'] as String,
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.accent
                            : AppColors.foreground,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      o['cost'] as String,
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.accent
                            : AppColors.mutedForeground,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      o['desc'] as String,
                      style: const TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 9,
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
          _PreviewRow('predict.stake_title'.tr(), '$stake ' + 'common.coins_unit'.tr()),
          if (boosterCost > 0)
            _PreviewRow('predict.booster_title'.tr() + ' ×$booster', '−$boosterCost ' + 'common.coins_unit'.tr(),
                valueColor: AppColors.mutedForeground),
          const Divider(color: AppColors.surfaceHover, height: 16),
          _PreviewRow('predict.cost_label'.tr(), '$totalCost ' + 'common.coins_unit'.tr(),
              valueColor: AppColors.foreground),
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
                  const Icon(Icons.toll_outlined,
                      color: AppColors.primary, size: 16),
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
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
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

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: disabled ? null : () {
          HapticFeedback.mediumImpact();
          onConfirm();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: isLocked
              ? AppColors.surfaceHover
              : AppColors.primary,
          foregroundColor: isLocked
              ? AppColors.mutedForeground
              : AppColors.background,
          disabledBackgroundColor: isLocked
              ? AppColors.surfaceHover
              : AppColors.primary.withValues(alpha: 0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.background,
                ),
              )
            : Text(
                isLocked
                    ? 'predict.submit_disabled'.tr()
                    : 'predict.submit'.tr(),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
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

