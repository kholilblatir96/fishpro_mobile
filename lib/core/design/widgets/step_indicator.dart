import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_radius.dart';
import '../app_text_styles.dart';

/// Static 3-step progress indicator without animation.
class StepIndicator extends StatelessWidget {
  const StepIndicator({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.stepTitle,
  });

  /// 1-based active step index (e.g. 1, 2, 3).
  final int currentStep;
  final int totalSteps;
  final String stepTitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: 'Langkah $currentStep dari $totalSteps, $stepTitle',
          child: Text(
            'Langkah $currentStep dari $totalSteps · $stepTitle',
            textAlign: TextAlign.center,
            style: AppTextStyles.stepLabel,
          ),
        ),
        const SizedBox(height: 10),
        ExcludeSemantics(
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppRadius.button),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.cardShadow,
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                for (var i = 1; i <= totalSteps; i++)
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      height: 8,
                      margin: EdgeInsets.only(right: i < totalSteps ? 4 : 0),
                      decoration: BoxDecoration(
                        color: i == currentStep
                            ? AppColors.darkChip
                            : i < currentStep
                                ? AppColors.accent
                                : AppColors.border.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(AppRadius.button),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
