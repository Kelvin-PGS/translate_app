import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_colors.dart';

/// A single multiple-choice answer option card.
class ChoiceOptionCard extends StatelessWidget {
  const ChoiceOptionCard({
    super.key,
    required this.option,
    required this.index,
    required this.isSelected,
    required this.isAnswered,
    required this.isCorrect,
    required this.onTap,
  });

  final String option;
  final int index;
  final bool isSelected;
  final bool isAnswered;
  final bool isCorrect;
  final VoidCallback onTap;

  // ─── Visual States ────────────────────────────────────────────

  Color get _borderColor {
    if (!isAnswered) return AppColors.border;
    if (isCorrect) return AppColors.successGreen;
    if (isSelected && !isCorrect) return AppColors.errorRed;
    return AppColors.border;
  }

  Color get _bgColor {
    if (!isAnswered) return AppColors.bgCard;
    if (isCorrect) return AppColors.successGreen.withOpacity(0.12);
    if (isSelected && !isCorrect) return AppColors.errorRed.withOpacity(0.12);
    return AppColors.bgCard;
  }

  IconData? get _trailingIcon {
    if (!isAnswered) return null;
    if (isCorrect) return Icons.check_circle_rounded;
    if (isSelected && !isCorrect) return Icons.cancel_rounded;
    return null;
  }

  Color? get _trailingColor {
    if (!isAnswered) return null;
    if (isCorrect) return AppColors.successGreen;
    if (isSelected && !isCorrect) return AppColors.errorRed;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final optionLabel = String.fromCharCode(65 + index); // A, B, C, D

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected && !isAnswered
              ? AppColors.primary
              : _borderColor,
          width: isSelected || (isAnswered && isCorrect) ? 2 : 1,
        ),
        boxShadow: isAnswered && isCorrect
            ? [
                BoxShadow(
                  color: AppColors.successGreen.withOpacity(0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                )
              ]
            : [],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: isAnswered ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                // ── Option Label (A/B/C/D) ─────────────────────
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: _getLabelBgColor(),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      optionLabel,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _getLabelTextColor(),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 14),

                // ── Option Text ────────────────────────────────
                Expanded(
                  child: Text(
                    option,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: isSelected || (isAnswered && isCorrect)
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),

                // ── Result Icon ────────────────────────────────
                if (_trailingIcon != null)
                  Icon(
                    _trailingIcon,
                    color: _trailingColor,
                    size: 22,
                  ).animate().scale(
                    begin: const Offset(0, 0),
                    end: const Offset(1, 1),
                    duration: 300.ms,
                    curve: Curves.elasticOut,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getLabelBgColor() {
    if (!isAnswered) {
      return isSelected
          ? AppColors.primary.withOpacity(0.2)
          : AppColors.bgCardLight;
    }
    if (isCorrect) return AppColors.successGreen.withOpacity(0.2);
    if (isSelected) return AppColors.errorRed.withOpacity(0.2);
    return AppColors.bgCardLight;
  }

  Color _getLabelTextColor() {
    if (!isAnswered) {
      return isSelected ? AppColors.primary : AppColors.textSecondary;
    }
    if (isCorrect) return AppColors.successGreen;
    if (isSelected) return AppColors.errorRed;
    return AppColors.textSecondary;
  }
}
