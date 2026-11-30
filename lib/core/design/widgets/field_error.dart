import 'package:flutter/material.dart';

import '../app_text_styles.dart';

/// Accessible error message displayed below a form field without shifting
/// the input box itself.
class FieldError extends StatelessWidget {
  const FieldError({
    super.key,
    required this.message,
  });

  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null || message!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Semantics(
        liveRegion: true,
        child: Text(
          message!,
          style: AppTextStyles.error,
        ),
      ),
    );
  }
}
