import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_text_styles.dart';

/// Step progress indicator matching `fishpro_auth.html` `.seg`:
/// 6px progress bar on top with label below.
/// Completed and active bars are blue; upcoming bars are grey.
class StepIndicator extends StatelessWidget {
  const StepIndicator({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.stepTitle,
    this.stepLabels,
  });

  /// 1-based active step index (e.g. 1, 2, 3).
  final int currentStep;
  final int totalSteps;
  final String stepTitle;
  final List<String>? stepLabels;

  @override
  Widget build(BuildContext context) {
    final labels = stepLabels != null && stepLabels!.length == totalSteps
        ? stepLabels!
        : List.generate(
            totalSteps,
            (i) => (i + 1) == currentStep ? stepTitle : 'Langkah ${i + 1}',
          );

    return Semantics(
      label: 'Langkah $currentStep dari $totalSteps, $stepTitle',
      child: Row(
        children: [
          for (var i = 0; i < totalSteps; i++) ...[
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                    height: 6,
                    decoration: BoxDecoration(
                      color: (i + 1) <= currentStep
                          ? AppColors.accent
                          : AppColors.border,
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    labels[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.stepLabel.copyWith(
                      color: (i + 1) < currentStep
                          ? AppColors.accent
                          : (i + 1) == currentStep
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (i < totalSteps - 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
