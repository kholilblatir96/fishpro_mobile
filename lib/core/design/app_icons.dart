import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

/// Renders a thin-stroke (1.8) SVG icon via `flutter_svg`.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.svgData, {
    super.key,
    this.size = AppSpacing.iconSize,
    this.color = AppColors.textSecondary,
  });

  final String svgData;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      svgData,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}

/// Thin-stroke (1.8) SVG icon definitions used in FishPro auth screens.
class AppIcons {
  AppIcons._();

  static String _wrap(String inner) =>
      '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" '
      'viewBox="0 0 24 24" fill="none" stroke="currentColor" '
      'stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">'
      '$inner</svg>';

  static final String user = _wrap(
    '<path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2"/>'
    '<circle cx="12" cy="7" r="4"/>',
  );

  static final String idCard = _wrap(
    '<path d="M16 10h2"/><path d="M16 14h2"/>'
    '<path d="M6.17 15a3 3 0 0 1 5.66 0"/>'
    '<circle cx="9" cy="11" r="2"/>'
    '<rect x="2" y="5" width="20" height="14" rx="2"/>',
  );

  static final String lock = _wrap(
    '<rect width="18" height="11" x="3" y="11" rx="2" ry="2"/>'
    '<path d="M7 11V7a5 5 0 0 1 10 0v4"/>',
  );

  static final String eye = _wrap(
    '<path d="M2.062 12.348a1 1 0 0 1 0-.696 10.75 10.75 0 0 1 19.876 0 '
    '1 1 0 0 1 0 .696 10.75 10.75 0 0 1-19.876 0"/>'
    '<circle cx="12" cy="12" r="3"/>',
  );

  static final String eyeOff = _wrap(
    '<path d="M10.733 5.076a10.744 10.744 0 0 1 11.205 6.575 1 1 0 0 1 0 .696 '
    '10.747 10.747 0 0 1-1.444 2.49"/>'
    '<path d="M14.084 14.158a3 3 0 0 1-4.242-4.242"/>'
    '<path d="M17.479 17.499a10.75 10.75 0 0 1-15.417-5.151 1 1 0 0 1 0-.696 '
    '10.75 10.75 0 0 1 4.446-5.143"/>'
    '<path d="m2 2 20 20"/>',
  );

  static final String checkCircle = _wrap(
    '<path d="M21.801 10A10 10 0 1 1 17 3.335"/>'
    '<path d="m9 11 3 3L22 4"/>',
  );

  static final String chevronDown = _wrap(
    '<path d="m6 9 6 6 6-6"/>',
  );

  static final String check = _wrap(
    '<path d="M20 6 9 17l-5-5"/>',
  );

  static final String mail = _wrap(
    '<rect width="20" height="16" x="2" y="4" rx="2"/>'
    '<path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7"/>',
  );

  static final String phone = _wrap(
    '<path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 '
    '19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 '
    '2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 '
    '9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 '
    '2.81.7A2 2 0 0 1 22 16.92z"/>',
  );

  static final String building = _wrap(
    '<path d="M6 22V4a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2v18Z"/>'
    '<path d="M6 12H4a2 2 0 0 0-2 2v6a2 2 0 0 0 2 2h2"/>'
    '<path d="M18 9h2a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2h-2"/>'
    '<path d="M10 6h4"/><path d="M10 10h4"/>'
    '<path d="M10 14h4"/><path d="M10 18h4"/>',
  );

  static final String mapPin = _wrap(
    '<path d="M20 10c0 4.993-5.539 10.193-7.399 11.799a1 1 0 0 1-1.202 0'
    'C9.539 20.193 4 14.993 4 10a8 8 0 0 1 16 0"/>'
    '<circle cx="12" cy="10" r="3"/>',
  );

  static final String key = _wrap(
    '<path d="m15.5 7.5 2.3 2.3a1 1 0 0 0 1.4 0l2.1-2.1a1 1 0 0 0 0-1.4'
    'L19 4"/>'
    '<path d="m21 2-9.6 9.6"/>'
    '<circle cx="7.5" cy="15.5" r="5.5"/>',
  );
}
