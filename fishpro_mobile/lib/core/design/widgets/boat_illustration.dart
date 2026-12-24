import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Vector boat illustration matching `design_reference/preview.html`.
class BoatIllustration extends StatelessWidget {
  const BoatIllustration({
    super.key,
    this.width,
    this.height,
  });

  final double? width;
  final double? height;

  static const String _boatSvg = '''
<svg viewBox="0 0 220 130" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="hull" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#EF4444"/>
      <stop offset="0.55" stop-color="#B42318"/>
      <stop offset="1" stop-color="#5C0F0A"/>
    </linearGradient>
    <linearGradient id="wall" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0" stop-color="#FFFFFF"/>
      <stop offset="1" stop-color="#C3CFE2"/>
    </linearGradient>
    <linearGradient id="sea" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#60A5FA"/>
      <stop offset="1" stop-color="#0A1640" stop-opacity="0"/>
    </linearGradient>
  </defs>
  <ellipse cx="112" cy="112" rx="100" ry="13" fill="#06102e" opacity="0.45"/>
  <path d="M108 48V8M108 12l48 36M108 20L62 50" stroke="#E2E8F0" stroke-width="2" fill="none"/>
  <path d="M109 10l26 7-26 9z" fill="#F59E0B"/>
  <path fill="url(#wall)" d="M62 48h62v30H62z"/>
  <path fill="#94A3B8" d="M124 48l16 8v22h-16z"/>
  <path fill="#1D4ED8" d="M58 42h68l18 10H66z"/>
  <path fill="#0A1640" d="M70 55h13v11H70zm20 0h13v11H90zm20 0h9v11h-9z"/>
  <path stroke="#FFFFFF" stroke-width="2" d="M72 57h7M92 57h7"/>
  <path fill="#F1F5F9" d="M18 74l120 6 68-14-9 14-60 12z"/>
  <path fill="url(#hull)" d="M18 74l119 18 60-12c-8 20-22 30-38 33H62C40 108 24 92 18 74z"/>
  <path fill="none" stroke="#FFFFFF" stroke-width="3" opacity="0.8" d="M28 85l108 15 54-12"/>
  <circle cx="150" cy="94" r="3" fill="#FDE68A"/>
  <circle cx="166" cy="91" r="3" fill="#FDE68A"/>
  <path fill="url(#sea)" d="M0 112q18-9 36 0t37 0 37 0 37 0 37 0 36 0v18H0z"/>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      _boatSvg,
      width: width,
      height: height,
      fit: BoxFit.contain,
    );
  }
}
