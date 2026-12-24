import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_palette.dart';
import '../theme/app_theme.dart';

/// Shared modern 3D glass surface with directional highlight rim and soft depth shadow.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.padding,
    this.radius = 24,
    this.borderRadius,
    this.color,
    this.blur = false,
    this.accentGlow,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final BorderRadius? borderRadius;
  final Color? color;
  final bool blur;
  final Color? accentGlow;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final br = borderRadius ?? BorderRadius.circular(radius);

    final fillGradient = color != null
        ? null
        : LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    Colors.white.withValues(alpha: 0.13),
                    Colors.white.withValues(alpha: 0.05),
                  ]
                : [
                    Colors.white.withValues(alpha: 0.86),
                    Colors.white.withValues(alpha: 0.62),
                  ],
          );

    Widget content = Container(
      padding: padding ?? const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: color,
        gradient: fillGradient,
        borderRadius: br,
        border: Border.all(
          color: accentGlow != null
              ? accentGlow!.withValues(alpha: isDark ? 0.55 : 0.45)
              : p.glassBorder,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.34)
                : const Color(0xFF1E293B).withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
            spreadRadius: -4,
          ),
          if (accentGlow != null)
            BoxShadow(
              color: accentGlow!.withValues(alpha: isDark ? 0.22 : 0.14),
              blurRadius: 28,
              offset: const Offset(0, 8),
              spreadRadius: -6,
            ),
        ],
      ),
      child: child,
    );

    if (blur) {
      content = ClipRRect(
        borderRadius: br,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: content,
        ),
      );
    }
    return content;
  }
}

/// Backward-compatible alias for [GlassSurface].
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding,
    this.radius = 24,
    this.borderRadius,
    this.color,
    this.blur = false,
    this.accentGlow,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final BorderRadius? borderRadius;
  final Color? color;
  final bool blur;
  final Color? accentGlow;

  @override
  Widget build(BuildContext context) => GlassSurface(
        padding: padding,
        radius: radius,
        borderRadius: borderRadius,
        color: color,
        blur: blur,
        accentGlow: accentGlow,
        child: child,
      );
}
