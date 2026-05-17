import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/missions/data/missions_repository.dart';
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

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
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
                        _currentIdx == total - 1 ? 'TERMINER' : 'CONTINUER',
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
            const Text(
              'Quiz Terminé !',
              style: TextStyle(
                  color: AppColors.foreground,
                  fontWeight: FontWeight.bold,
                  fontSize: 20),
            ),
            const SizedBox(height: 8),
            Text(
              'Score : ${result['score']} / ${result['total']}',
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
                child: const Text('GÉNIAL !'),
              ),
            ),
          ],
        ),
      ),
    );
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
