import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../domain/models/challenge_model.dart';
import '../../providers/streak_provider.dart';
import 'widgets/choice_option_card.dart';

// ─── Challenge Provider (local to this screen) ────────────────────

class _ChallengeState {
  const _ChallengeState({
    required this.challenges,
    this.currentIndex = 0,
    this.selectedAnswer,
    this.isAnswered = false,
    this.correctCount = 0,
  });

  final List<ChallengeModel> challenges;
  final int currentIndex;
  final String? selectedAnswer;
  final bool isAnswered;
  final int correctCount;

  ChallengeModel get current => challenges[currentIndex];
  bool get isLastChallenge => currentIndex >= challenges.length - 1;
  bool get isCorrect => selectedAnswer == current.correctAnswer;

  _ChallengeState copyWith({
    int? currentIndex,
    String? selectedAnswer,
    bool? isAnswered,
    int? correctCount,
  }) {
    return _ChallengeState(
      challenges: challenges,
      currentIndex: currentIndex ?? this.currentIndex,
      selectedAnswer: selectedAnswer ?? this.selectedAnswer,
      isAnswered: isAnswered ?? this.isAnswered,
      correctCount: correctCount ?? this.correctCount,
    );
  }
}

class _ChallengeNotifier extends StateNotifier<_ChallengeState> {
  _ChallengeNotifier()
      : super(_ChallengeState(
          challenges: List.from(ChallengeRepository.indonesianToEnglish)..shuffle(),
        ));

  void selectAnswer(String answer) {
    if (state.isAnswered) return;
    state = state.copyWith(
      selectedAnswer: answer,
      isAnswered: true,
      correctCount: state.correctCount + (answer == state.current.correctAnswer ? 1 : 0),
    );
  }

  void next() {
    if (state.isLastChallenge) {
      // Restart with reshuffled challenges
      state = _ChallengeState(
        challenges: List.from(ChallengeRepository.indonesianToEnglish)..shuffle(),
      );
    } else {
      state = state.copyWith(
        currentIndex: state.currentIndex + 1,
        selectedAnswer: null,
        isAnswered: false,
      );
    }
  }
}

final _challengeProvider =
    StateNotifierProvider<_ChallengeNotifier, _ChallengeState>(
  (ref) => _ChallengeNotifier(),
);

// ─────────────────────────────────────────────────────────────────
//  Challenge Screen
// ─────────────────────────────────────────────────────────────────

class ChallengeScreen extends ConsumerWidget {
  const ChallengeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final challengeState = ref.watch(_challengeProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: SafeArea(
          child: Column(
            children: [
              // ── Top Bar ───────────────────────────────────────
              _ChallengeTopBar(
                currentIndex: challengeState.currentIndex,
                total: challengeState.challenges.length,
                correctCount: challengeState.correctCount,
              ),

              const SizedBox(height: 8),

              // ── Progress Bar ──────────────────────────────────
              _ProgressBar(
                value: (challengeState.currentIndex + 1) /
                    challengeState.challenges.length,
              ),

              const SizedBox(height: 32),

              // ── Question Card ─────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _QuestionCard(challenge: challengeState.current)
                    .animate(key: ValueKey(challengeState.currentIndex))
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: -0.1),
              ),

              const SizedBox(height: 28),

              // ── Answer Options ────────────────────────────────
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ListView.separated(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: challengeState.current.options.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (ctx, i) {
                      final option = challengeState.current.options[i];
                      return ChoiceOptionCard(
                        option: option,
                        index: i,
                        isSelected: challengeState.selectedAnswer == option,
                        isAnswered: challengeState.isAnswered,
                        isCorrect: option == challengeState.current.correctAnswer,
                        onTap: () => _onAnswerSelected(
                          ref,
                          option,
                          challengeState.current,
                          context,
                        ),
                      ).animate(delay: Duration(milliseconds: i * 80))
                          .fadeIn(duration: 300.ms)
                          .slideX(begin: 0.1);
                    },
                  ),
                ),
              ),

              // ── Action Button ────────────────────────────────
              if (challengeState.isAnswered)
                _AnswerFeedbackBar(
                  isCorrect: challengeState.isCorrect,
                  correctAnswer: challengeState.current.correctAnswer,
                  onNext: () => ref.read(_challengeProvider.notifier).next(),
                  isLast: challengeState.isLastChallenge,
                ).animate().slideY(begin: 1.0, end: 0, duration: 300.ms),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onAnswerSelected(
    WidgetRef ref,
    String answer,
    ChallengeModel challenge,
    BuildContext context,
  ) async {
    ref.read(_challengeProvider.notifier).selectAnswer(answer);

    final isCorrect = answer == challenge.correctAnswer;

    if (isCorrect) {
      // Award XP + update streak
      final message = await ref.read(streakProvider.notifier).updateXpAndStreak();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.star_rounded, color: AppColors.xpGold, size: 18),
                const SizedBox(width: 8),
                Text(
                  message,
                  style: const TextStyle(color: AppColors.textPrimary),
                ),
              ],
            ),
            backgroundColor: AppColors.successGreen.withOpacity(0.15),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }
}

// ─── Top Bar ──────────────────────────────────────────────────────

class _ChallengeTopBar extends StatelessWidget {
  const _ChallengeTopBar({
    required this.currentIndex,
    required this.total,
    required this.correctCount,
  });

  final int currentIndex;
  final int total;
  final int correctCount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          Text(
            AppStrings.challenges,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.successGreen.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.successGreen.withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_outline_rounded,
                    size: 14, color: AppColors.successGreen),
                const SizedBox(width: 4),
                Text(
                  '$correctCount correct',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.successGreen,
                    fontWeight: FontWeight.w600,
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

// ─── Progress Bar ─────────────────────────────────────────────────

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          value: value,
          minHeight: 6,
          backgroundColor: AppColors.bgCardLight,
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
        ),
      ),
    );
  }
}

// ─── Question Card ────────────────────────────────────────────────

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.challenge});

  final ChallengeModel challenge;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.2),
            AppColors.primaryDark.withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            AppStrings.chooseCorrectTranslation,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),

          // The word to translate
          Text(
            challenge.sourceWord,
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 8),

          // Language badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${challenge.sourceLanguage.toUpperCase()} → ${challenge.targetLanguage.toUpperCase()}',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.0,
              ),
            ),
          ),

          if (challenge.hint != null) ...[
            const SizedBox(height: 12),
            Text(
              '💡 ${challenge.hint}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Answer Feedback Bar ──────────────────────────────────────────

class _AnswerFeedbackBar extends StatelessWidget {
  const _AnswerFeedbackBar({
    required this.isCorrect,
    required this.correctAnswer,
    required this.onNext,
    required this.isLast,
  });

  final bool isCorrect;
  final String correctAnswer;
  final VoidCallback onNext;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final color = isCorrect ? AppColors.successGreen : AppColors.errorRed;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Icon(
            isCorrect ? Icons.check_circle_rounded : Icons.info_outline_rounded,
            color: color,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isCorrect
                      ? AppStrings.correctAnswer
                      : AppStrings.wrongAnswer,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                if (!isCorrect) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Answer: $correctAnswer',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          ElevatedButton(
            onPressed: onNext,
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              isLast ? 'Restart 🔄' : AppStrings.nextChallenge,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
