import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_colors.dart';
import '../app_radius.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';
import 'app_text_link.dart';
import 'form_note.dart';

/// Shared mobile-first Auth layout:
/// - Top navy band (160° gradient, optional background photo slot) under light status bar
/// - White curved form sheet (-30 overlap, 28 top radius, 20h / 28t padding)
/// - Centered title (optional accessibility FocusNode), optional FormNote, scrollable body
/// - Sticky primary action area at bottom above keyboard with 10px white shield
/// - KKP footer with top divider and "Bantuan sandi" link
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.child,
    required this.primaryAction,
    this.titleFocusNode,
    this.scrollController,
    this.headerExtra,
    this.formNote,
    this.bottomLink,
    this.onPasswordHelpTap,
    this.backgroundImage,
  });

  final String title;
  final Widget child;
  final Widget primaryAction;
  final FocusNode? titleFocusNode;
  final ScrollController? scrollController;
  final Widget? headerExtra;
  final String? formNote;
  final Widget? bottomLink;
  final VoidCallback? onPasswordHelpTap;
  final ImageProvider? backgroundImage;

  @override
  Widget build(BuildContext context) {
    final topSafe = MediaQuery.paddingOf(context).top;
    final bandHeight =
        topSafe + AppSpacing.navyBandVisibleHeight + AppSpacing.sheetOverlap;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        resizeToAvoidBottomInset: true,
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _NavyBand(
                      height: bandHeight,
                      backgroundImage: backgroundImage,
                    ),
                    Transform.translate(
                      offset: const Offset(0, -AppSpacing.sheetOverlap),
                      child: Container(
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(AppRadius.sheetTop),
                          ),
                        ),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.sheetHorizontal,
                          AppSpacing.sheetTop,
                          AppSpacing.sheetHorizontal,
                          8,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 460),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Focus(
                                  focusNode: titleFocusNode,
                                  child: Semantics(
                                    header: true,
                                    child: Text(
                                      title,
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.title,
                                    ),
                                  ),
                                ),
                                if (headerExtra != null) ...[
                                  const SizedBox(height: 14),
                                  headerExtra!,
                                ],
                                const SizedBox(height: AppSpacing.titleBottom),
                                if (formNote != null &&
                                    formNote!.isNotEmpty) ...[
                                  FormNote(message: formNote!),
                                  const SizedBox(height: 18),
                                ],
                                child,
                                if (bottomLink != null) ...[
                                  const SizedBox(height: 16),
                                  Center(child: bottomLink!),
                                ],
                                const SizedBox(height: 24),
                                _KkpFooter(
                                  onPasswordHelpTap: onPasswordHelpTap,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Container(
                width: double.infinity,
                color: AppColors.background,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sheetHorizontal,
                  10,
                  AppSpacing.sheetHorizontal,
                  12,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: primaryAction,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavyBand extends StatelessWidget {
  const _NavyBand({
    required this.height,
    this.backgroundImage,
  });

  final double height;
  final ImageProvider? backgroundImage;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.navyBand,
        image: backgroundImage != null
            ? DecorationImage(
                image: backgroundImage!,
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: const Alignment(-0.34, -0.94), // ~160°
            end: const Alignment(0.34, 0.94),
            colors: [
              AppColors.navyGradientStart.withValues(alpha: 0.92),
              AppColors.navyGradientEnd.withValues(alpha: 0.70),
            ],
          ),
        ),
      ),
    );
  }
}

class _KkpFooter extends StatelessWidget {
  const _KkpFooter({this.onPasswordHelpTap});

  final VoidCallback? onPasswordHelpTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        const SizedBox(height: 10),
        Row(
          children: [
            const Expanded(
              child: Text(
                '© 2026 Kementerian Kelautan dan Perikanan RI',
                style: AppTextStyles.footer,
              ),
            ),
            if (onPasswordHelpTap != null) ...[
              const SizedBox(width: 8),
              AppTextLink(
                label: 'Bantuan sandi',
                fontSize: 12.5,
                onTap: onPasswordHelpTap,
              ),
            ],
          ],
        ),
      ],
    );
  }
}
