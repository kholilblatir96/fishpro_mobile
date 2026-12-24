import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_colors.dart';
import '../app_radius.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';
import 'boat_illustration.dart';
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

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.surface,
        resizeToAvoidBottomInset: true,
        body: LayoutBuilder(
          builder: (context, viewport) => SingleChildScrollView(
            controller: scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: viewport.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _NavyBand(
                        topSafe: topSafe,
                        backgroundImage: backgroundImage,
                      ),
                      Transform.translate(
                        offset: const Offset(0, -24),
                        child: Container(
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            color: AppColors.surface,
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
                              constraints: const BoxConstraints(maxWidth: 400),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _SmoothEntrance(
                                    delayMs: 40,
                                    child: Focus(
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
                                  ),
                                  if (headerExtra != null) ...[
                                    const SizedBox(height: 14),
                                    _SmoothEntrance(
                                      delayMs: 90,
                                      child: headerExtra!,
                                    ),
                                  ],
                                  const SizedBox(height: AppSpacing.titleBottom),
                                  if (formNote != null &&
                                      formNote!.isNotEmpty) ...[
                                    _SmoothEntrance(
                                      delayMs: 120,
                                      child: FormNote(message: formNote!),
                                    ),
                                    const SizedBox(height: 18),
                                  ],
                                  _SmoothEntrance(
                                    delayMs: 150,
                                    child: child,
                                  ),
                                  const SizedBox(height: 16),
                                  _SmoothEntrance(
                                    delayMs: 210,
                                    child: primaryAction,
                                  ),
                                  if (bottomLink != null) ...[
                                    const SizedBox(height: 12),
                                    _SmoothEntrance(
                                      delayMs: 260,
                                      child: Center(child: bottomLink!),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.sheetHorizontal,
                      12,
                      AppSpacing.sheetHorizontal,
                      16,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: const _KkpFooter(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavyBand extends StatelessWidget {
  const _NavyBand({
    required this.topSafe,
    this.backgroundImage,
  });

  final double topSafe;
  final ImageProvider? backgroundImage;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.navyBand,
        image: backgroundImage != null
            ? DecorationImage(
                image: backgroundImage!,
                fit: BoxFit.cover,
              )
            : null,
        gradient: backgroundImage == null
            ? const LinearGradient(
                begin: Alignment(-0.5, -0.87),
                end: Alignment(0.87, 0.5),
                colors: [
                  AppColors.accentBright,
                  AppColors.navyGradientStart,
                  AppColors.navyBand,
                ],
                stops: [0.0, 0.55, 1.0],
              )
            : null,
      ),
      padding: EdgeInsets.fromLTRB(16, topSafe + 8, 16, 28),
      child: _SmoothEntrance(
        delayMs: 0,
        offsetY: 10,
        scaleFrom: 0.94,
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BoatIllustration(width: 140, height: 76),
            SizedBox(height: 2),
            Text(
              'FishPro',
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Remotion-inspired smooth spring/cubic staggered entrance.
class _SmoothEntrance extends StatefulWidget {
  const _SmoothEntrance({
    required this.child,
    this.delayMs = 0,
    this.offsetY = 16,
    this.scaleFrom = 1.0,
  });

  final Widget child;
  final int delayMs;
  final double offsetY;
  final double scaleFrom;

  @override
  State<_SmoothEntrance> createState() => _SmoothEntranceState();
}

class _SmoothEntranceState extends State<_SmoothEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
    );
    if (widget.delayMs == 0) {
      _controller.forward();
    } else {
      Future<void>.delayed(Duration(milliseconds: widget.delayMs), () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) {
        final v = curved.value;
        final scale = widget.scaleFrom + (1.0 - widget.scaleFrom) * v;
        return Opacity(
          opacity: v.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, widget.offsetY * (1.0 - v)),
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
      child: widget.child,
    );
  }
}

class _KkpFooter extends StatelessWidget {
  const _KkpFooter();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: const [
          Divider(),
          SizedBox(height: 10),
          Text(
            '© 2026 Kementerian Kelautan dan Perikanan RI',
            textAlign: TextAlign.center,
            style: AppTextStyles.footer,
          ),
        ],
      ),
    );
  }
}
