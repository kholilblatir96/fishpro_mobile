import 'dart:async';

import 'package:flutter/material.dart';

enum AppToastType { success, error, warning }

OverlayEntry? _current;
Timer? _timer;

void dismissAppToast() {
  _timer?.cancel();
  _timer = null;
  _current?.remove();
  _current = null;
}

/// Convenience helper that safely resolves the root [OverlayState] from [context].
void showAppToastFromContext(
  BuildContext context, {
  required AppToastType type,
  required String title,
  required String message,
}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  showAppToast(
    overlay,
    type: type,
    title: title,
    message: message,
  );
}

/// Toast di bagian atas layar; hilang sendiri setelah 3 detik atau diketuk.
/// Ambil [overlay] sebelum berpindah halaman, misalnya dari navigator utama.
void showAppToast(
  OverlayState overlay, {
  required AppToastType type,
  required String title,
  required String message,
}) {
  final (color, icon) = switch (type) {
    AppToastType.success => (const Color(0xFF067647), Icons.check_rounded),
    AppToastType.error => (const Color(0xFFB42318), Icons.close_rounded),
    AppToastType.warning => (
        const Color(0xFFD97706),
        Icons.priority_high_rounded,
      ),
  };
  dismissAppToast();

  final entry = OverlayEntry(
    builder: (context) => Positioned(
      top: MediaQuery.paddingOf(context).top + 14,
      left: 16,
      right: 16,
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 450),
          curve: Curves.easeOutBack,
          builder: (context, v, child) => Opacity(
            opacity: v.clamp(0.0, 1.0),
            child: Transform.scale(scale: 0.6 + 0.4 * v, child: child),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Semantics(
              liveRegion: true,
              child: Material(
                color: Colors.white,
                elevation: 10,
                borderRadius: BorderRadius.circular(24),
                child: ListTile(
                  onTap: dismissAppToast,
                  leading: CircleAvatar(
                    backgroundColor: color,
                    child: Icon(icon, color: Colors.white),
                  ),
                  title: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(message),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  _current = entry;
  overlay.insert(entry);
  _timer = Timer(const Duration(seconds: 3), dismissAppToast);
}
