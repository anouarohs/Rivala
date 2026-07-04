import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:rivala/core/providers/premium_provider.dart';
import 'package:rivala/core/services/ads_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/missions/data/missions_repository.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/floating_reward_overlay.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';

class QuizPlayScreen extends ConsumerStatefulWidget {
  const QuizPlayScreen({required this.quiz, super.key});
  final Map<String, dynamic> quiz;

  @override
  ConsumerState<QuizPlayScreen> createState() => _QuizPlayScreenState();
}

class _QuizPlayScreenState extends ConsumerState<QuizPlayScreen> {
  int _currentIdx = 0;
  final Map<int, int> _selectedAnswers = {};
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final questions = widget.quiz['payload']['questions'] as List;
    final total = questions.length;
    final currentQ = questions[_currentIdx];

    // S100 Floodlight Material — aurora + grain via ArenaScaffold; the
    // app bar goes transparent so the backdrop reads through the chrome.
    return ArenaScaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(context.getLocalizedName(widget.quiz, 'title')),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (_currentIdx + 1) / total,
            backgroundColor: AppColors.surface3,
            valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            minHeight: 4,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'QUESTION ${_currentIdx + 1} / $total',
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.getLocalizedName(
                        currentQ as Map<String, dynamic>, 'text'),
                    style: const TextStyle(
                        color: AppColors.foreground,
                        fontWeight: FontWeight.bold,
                        fontSize: 20),
                  ),
                  const SizedBox(height: 32),
                  ...List.generate(
                    (currentQ['options'] as List).length,
                    (index) => _OptionCard(
                      label: currentQ['options'][index] as String,
                      isSelected: _selectedAnswers[_currentIdx] == index,
                      onTap: () {
                        setState(() {
                          _selectedAnswers[_currentIdx] = index;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed:
                    _selectedAnswers.containsKey(_currentIdx) && !_isSubmitting
                        ? _handleContinue
                        : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.black,
                  disabledBackgroundColor: AppColors.surface3,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.black)
                    : Text(
                        _currentIdx == total - 1
                            ? 'missions.quiz_finish'.tr()
                            : 'missions.quiz_continue'.tr(),
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleContinue() async {
    final questions = widget.quiz['payload']['questions'] as List;
    if (_currentIdx < questions.length - 1) {
      setState(() {
        _currentIdx++;
      });
    } else {
      setState(() {
        _isSubmitting = true;
      });
      try {
        final result = await ref.read(missionsRepositoryProvider).submitQuiz(
              widget.quiz['id'] as String,
              _selectedAnswers,
            );

        if (mounted) {
          _showResultDialog(result);
        }
      } on Exception catch (e) {
        if (mounted) {
          RivalaSnackbar.error(context, 'Erreur: $e');
          setState(() {
            _isSubmitting = false;
          });
        }
      }
    }
  }

  void _showResultDialog(Map<String, dynamic> result) {
    final score = result['score'] as int;
    final total = result['total'] as int;
    // v18.3.31 B11 quiz retry — offer "▶ retry 1 question (ad, half credit)"
    // only when it can actually pay out: a missed question exists AND score+1
    // crosses a reward-tier boundary AND the user sees ads. Mirrors the
    // server's no_gain pre-check so an ad is never wasted.
    final firstWrongIdx = _firstWrongIndex();
    final canRetry = firstWrongIdx != null &&
        _tierReward(score + 1, total) > _tierReward(score, total) &&
        !ref.read(isAdFreeProvider);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, color: Colors.amber, size: 64),
            const SizedBox(height: 16),
            Text(
              'missions.quiz_done_title'.tr(),
              style: const TextStyle(
                  color: AppColors.foreground,
                  fontWeight: FontWeight.bold,
                  fontSize: 20),
            ),
            const SizedBox(height: 8),
            Text(
              'missions.quiz_score'.tr(
                namedArgs: {'score': '$score', 'total': '$total'},
              ),
              style: const TextStyle(
                  color: AppColors.mutedForeground, fontSize: 16),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _RewardIcon(
                    icon: Icons.monetization_on_outlined,
                    value: result['coins_rewarded'] as int,
                    color: Colors.amber),
                const SizedBox(width: 16),
                _RewardIcon(
                    icon: Icons.bolt,
                    value: result['xp_rewarded'] as int,
                    color: Colors.blue),
              ],
            ),
            const SizedBox(height: 32),
            if (canRetry) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    context.pop(); // dialog
                    unawaited(_startRetryFlow(firstWrongIdx));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('ads.quiz_retry_cta'.tr()),
                ),
              ),
              const SizedBox(height: 8),
            ],
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ref.invalidate(activeQuizzesProvider);
                  context.pop(); // dialog
                  context.pop(); // play screen
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('missions.quiz_done_cta'.tr()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Index of the first question the user answered incorrectly, else null.
  int? _firstWrongIndex() {
    final questions = widget.quiz['payload']['questions'] as List;
    for (var i = 0; i < questions.length; i++) {
      final correct = (questions[i] as Map)['correct'] as int;
      if (_selectedAnswers[i] != correct) return i;
    }
    return null;
  }

  /// Client-side mirror of the server tier function (0033:113-116) so the
  /// retry CTA only shows when +1 correct crosses a reward boundary.
  int _tierReward(int score, int total) {
    int flag(String key) => (widget.quiz[key] as num?)?.toInt() ?? 0;
    if (score >= total) return flag('reward_perfect_coins');
    if (score >= total / 2.0) return flag('reward_partial_coins');
    if (score > 0) return flag('reward_minimal_coins');
    return flag('reward_zero_coins');
  }

  /// v18.3.31 — rewarded ad, then re-ask the missed question in a sheet.
  Future<void> _startRetryFlow(int questionIdx) async {
    final ad = await ref.read(adsServiceProvider).loadRewarded();
    if (!mounted) return;
    if (ad == null) {
      RivalaSnackbar.warning(context, 'ads.load_failed'.tr());
      _exitToQuizzes();
      return;
    }

    final completer = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!completer.isCompleted) completer.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        if (!completer.isCompleted) completer.complete();
      },
    );

    var earned = false;
    unawaited(ad.show(onUserEarnedReward: (_, __) => earned = true));
    await completer.future;
    if (!mounted) return;
    if (!earned) {
      RivalaSnackbar.info(context, 'ads.no_reward'.tr());
      _exitToQuizzes();
      return;
    }

    await _showRetrySheet(questionIdx);
  }

  Future<void> _showRetrySheet(int questionIdx) async {
    final questions = widget.quiz['payload']['questions'] as List;
    final question = questions[questionIdx] as Map;
    final options = (question['options'] as List).cast<String>();

    await showModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      backgroundColor: AppColors.surface2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ads.quiz_retry_title'.tr(),
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              context.getLocalizedName(
                question.cast<String, dynamic>(),
                'text',
              ),
              style: const TextStyle(
                color: AppColors.foreground,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 20),
            ...options.asMap().entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _OptionCard(
                      label: entry.value,
                      isSelected: false,
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        unawaited(_submitRetry(questionIdx, entry.key));
                      },
                    ),
                  ),
                ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _submitRetry(int questionIdx, int answer) async {
    try {
      final result =
          await ref.read(missionsRepositoryProvider).retryQuizQuestionWithAd(
                widget.quiz['id'] as String,
                questionIdx,
                answer,
              );
      if (!mounted) return;

      if (result['success'] == true) {
        FloatingRewardOverlay.show(
          context,
          amount: (result['amount'] as num?)?.toInt() ?? 0,
          type: RewardType.coins,
        );
      } else {
        RivalaSnackbar.info(context, 'ads.quiz_retry_missed'.tr());
      }
    } on Exception catch (_) {
      if (mounted) RivalaSnackbar.error(context, 'ads.credit_failed'.tr());
    } finally {
      if (mounted) _exitToQuizzes();
    }
  }

  void _exitToQuizzes() {
    ref.invalidate(activeQuizzesProvider);
    if (mounted) context.pop(); // play screen
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard(
      {required this.label, required this.isSelected, required this.onTap});
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.1)
              : AppColors.surface3,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? AppColors.primary : AppColors.foreground,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 16,
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle,
                  color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }
}

class _RewardIcon extends StatelessWidget {
  const _RewardIcon(
      {required this.icon, required this.value, required this.color});
  final IconData icon;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        Text(
          '+$value',
          style: TextStyle(
              color: color, fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ],
    );
  }
}
