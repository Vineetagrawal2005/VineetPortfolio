import 'package:flutter/material.dart';
import 'app_colors.dart';

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.page,
    required this.frame,
    required this.frameBorder,
    required this.card,
    required this.panel,
    required this.text,
    required this.cardText,
    required this.secondary,
    required this.navPill,
    required this.logoCircle,
    required this.logoStar,
    required this.themeButtonBg,
    required this.themeButtonFg,
    required this.navActiveBg,
    required this.navActiveFg,
    required this.navInactiveFg,
    required this.glassFill,
    required this.glassBorder,
  });

  final Color page;
  final Color frame;
  final Color frameBorder;
  final Color card;
  final Color panel;
  final Color text;
  final Color cardText;
  final Color secondary;
  final Color navPill;
  final Color logoCircle;
  final Color logoStar;
  final Color themeButtonBg;
  final Color themeButtonFg;
  final Color navActiveBg;
  final Color navActiveFg;
  final Color navInactiveFg;
  final Color glassFill;
  final Color glassBorder;

  static const light = AppPalette(
    page: AppColors.lightPage,
    frame: Colors.transparent,
    frameBorder: AppColors.lightFrameBorder,
    card: AppColors.lightCard,
    panel: AppColors.lightPanel,
    text: AppColors.lightText,
    cardText: AppColors.lightText,
    secondary: AppColors.lightSecondary,
    navPill: AppColors.lightNavPill,
    logoCircle: Color(0xFF14161D),
    logoStar: Colors.white,
    themeButtonBg: Color(0xB8FFFFFF),
    themeButtonFg: AppColors.lightText,
    navActiveBg: Color(0xFF14161D),
    navActiveFg: Colors.white,
    navInactiveFg: AppColors.lightText,
    glassFill: Color(0xA6FFFFFF),
    glassBorder: Color(0xD9FFFFFF),
  );

  static const dark = AppPalette(
    page: AppColors.darkPage,
    frame: Colors.transparent,
    frameBorder: AppColors.darkFrameBorder,
    card: AppColors.darkCard,
    panel: AppColors.darkPanel,
    text: AppColors.darkText,
    cardText: AppColors.darkText,
    secondary: AppColors.darkSecondary,
    navPill: AppColors.darkNavPill,
    logoCircle: Color(0xFF1A1D26),
    logoStar: Colors.white,
    themeButtonBg: Color(0x1EFFFFFF),
    themeButtonFg: AppColors.darkText,
    navActiveBg: Color(0xFF1A1D26),
    navActiveFg: Colors.white,
    navInactiveFg: AppColors.darkText,
    glassFill: Color(0x18FFFFFF),
    glassBorder: Color(0x33FFFFFF),
  );

  @override
  AppPalette copyWith({
    Color? page,
    Color? frame,
    Color? frameBorder,
    Color? card,
    Color? panel,
    Color? text,
    Color? cardText,
    Color? secondary,
    Color? navPill,
    Color? logoCircle,
    Color? logoStar,
    Color? themeButtonBg,
    Color? themeButtonFg,
    Color? navActiveBg,
    Color? navActiveFg,
    Color? navInactiveFg,
    Color? glassFill,
    Color? glassBorder,
  }) =>
      AppPalette(
        page: page ?? this.page,
        frame: frame ?? this.frame,
        frameBorder: frameBorder ?? this.frameBorder,
        card: card ?? this.card,
        panel: panel ?? this.panel,
        text: text ?? this.text,
        cardText: cardText ?? this.cardText,
        secondary: secondary ?? this.secondary,
        navPill: navPill ?? this.navPill,
        logoCircle: logoCircle ?? this.logoCircle,
        logoStar: logoStar ?? this.logoStar,
        themeButtonBg: themeButtonBg ?? this.themeButtonBg,
        themeButtonFg: themeButtonFg ?? this.themeButtonFg,
        navActiveBg: navActiveBg ?? this.navActiveBg,
        navActiveFg: navActiveFg ?? this.navActiveFg,
        navInactiveFg: navInactiveFg ?? this.navInactiveFg,
        glassFill: glassFill ?? this.glassFill,
        glassBorder: glassBorder ?? this.glassBorder,
      );

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      page: l(page, other.page),
      frame: l(frame, other.frame),
      frameBorder: l(frameBorder, other.frameBorder),
      card: l(card, other.card),
      panel: l(panel, other.panel),
      text: l(text, other.text),
      cardText: l(cardText, other.cardText),
      secondary: l(secondary, other.secondary),
      navPill: l(navPill, other.navPill),
      logoCircle: l(logoCircle, other.logoCircle),
      logoStar: l(logoStar, other.logoStar),
      themeButtonBg: l(themeButtonBg, other.themeButtonBg),
      themeButtonFg: l(themeButtonFg, other.themeButtonFg),
      navActiveBg: l(navActiveBg, other.navActiveBg),
      navActiveFg: l(navActiveFg, other.navActiveFg),
      navInactiveFg: l(navInactiveFg, other.navInactiveFg),
      glassFill: l(glassFill, other.glassFill),
      glassBorder: l(glassBorder, other.glassBorder),
    );
  }
}

extension PaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
