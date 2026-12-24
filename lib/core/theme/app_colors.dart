import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Role accents — vibrant, modern jewel tones tuned for crisp contrast.
  static const flutterAccent = Color(0xFFFF6E40);
  static const eceAccent = Color(0xFF34D399);
  static const threeDAccent = Color(0xFFA78BFA);

  static const accent = flutterAccent; // legacy default
  static const accentCircle = Color(0xFFE04D24);
  static const chip = Color(0xFFE1DFD8);
  static const inputFill = Color(0xFFF4F3EF);
  static const darkInputFill = Color(0xFF1A1D26);
  static const darkButton = Color(0xFF18191E);
  static const iconPeach = Color(0xFFFCE1D4);
  static const iconGreen = Color(0xFFD6F2E4);
  static const iconLavender = Color(0xFFE8E0FA);

  static const lightPage = Color(0xFFF2F3F7);
  static const lightFrame = Color(0xFFFFFFFF);
  static const lightFrameBorder = Color(0xFFD6D8E0);
  static const lightCard = Color(0xCCFFFFFF);
  static const lightPanel = Color(0xB8FFFFFF);
  static const lightText = Color(0xFF14161D);
  static const lightSecondary = Color(0xFF525866);
  static const lightNavPill = Color(0xD9FFFFFF);
  static const lightLogoCircle = Color(0xFF14161D);

  static const darkPage = Color(0xFF0A0C12);
  static const darkFrame = Color(0xFF0E1118);
  static const darkFrameBorder = Color(0xFF282D3B);
  static const darkCard = Color(0x18FFFFFF);
  static const darkPanel = Color(0x14FFFFFF);
  static const darkText = Color(0xFFF4F6FB);
  static const darkSecondary = Color(0xB8DCE1EC);
  static const darkNavPill = Color(0x20FFFFFF);
  static const darkLogoCircle = Color(0xFFF4F6FB);

  static const flutterCover = Color(0xFF2B1412);
  static const flutterBadge = flutterAccent;
  static const flutterPill = Color(0xFFB3321E);
  static const flutterGradientStart = Color(0xFFC23B22);
  static const flutterGradientEnd = Color(0xFF221010);

  static const eceCover = Color(0xFF0F261F);
  static const eceBadge = eceAccent;
  static const ecePill = Color(0xFF1F6E52);
  static const eceGradientStart = Color(0xFF1D7357);
  static const eceGradientEnd = Color(0xFF0A1D18);

  static const threeDCover = Color(0xFF1F1633);
  static const threeDBadge = threeDAccent;
  static const threeDPill = Color(0xFF6B48B8);
  static const threeDGradientStart = Color(0xFF6B48B8);
  static const threeDGradientEnd = Color(0xFF1A122B);

  static const projectSheet = Color(0xFFF4E2D1);
  static const coverFrame = Color(0xFFF5F2EA);
  static const signalLine = Color(0xFF6EE7B7);
  static const plannerAccent = Color(0xFFFF8A65);
  static const socialTab = Color(0xFF151821);

  /// Picks dark or white foreground ink for sharp WCAG contrast on [background].
  static Color contrastOn(Color background) {
    final luminance = background.computeLuminance();
    return luminance > 0.42 ? const Color(0xFF0F172A) : Colors.white;
  }
}
