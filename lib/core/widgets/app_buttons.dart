import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

enum AppButtonVariant { dark, light, outline }

class AppPillButton extends StatefulWidget {
  const AppPillButton({
    super.key,
    required this.label,
    this.onTap,
    this.variant = AppButtonVariant.dark,
    this.compact = false,
    this.color,
  });

  final String label;
  final VoidCallback? onTap;
  final AppButtonVariant variant;
  final bool compact;
  final Color? color;

  @override
  State<AppPillButton> createState() => _AppPillButtonState();
}

class _AppPillButtonState extends State<AppPillButton> {
  bool _hover = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onTap == null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = widget.color ?? (widget.variant == AppButtonVariant.outline
        ? (isDark ? AppColors.darkText : AppColors.lightText)
        : AppColors.darkButton);

    final (bg, fg, border, shadowColor) = switch (widget.variant) {
      AppButtonVariant.dark => (
          baseColor,
          AppColors.contrastOn(baseColor),
          Colors.white.withValues(alpha: 0.16),
          baseColor.withValues(alpha: _hover && !disabled ? 0.42 : 0.22),
        ),
      AppButtonVariant.light => (
          const Color(0xFFF4F3EF),
          AppColors.lightText,
          Colors.black.withValues(alpha: 0.08),
          Colors.black.withValues(alpha: _hover && !disabled ? 0.12 : 0.06),
        ),
      AppButtonVariant.outline => (
          _hover && !disabled
              ? baseColor.withValues(alpha: isDark ? 0.14 : 0.08)
              : Colors.transparent,
          baseColor,
          baseColor.withValues(alpha: _hover && !disabled ? 0.72 : 0.40),
          Colors.transparent,
        ),
    };

    final scale = _pressed && !disabled ? 0.96 : (_hover && !disabled ? 1.02 : 1.0);

    return Opacity(
      opacity: disabled ? 0.48 : 1,
      child: MouseRegion(
        cursor: disabled ? SystemMouseCursors.basic : SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() {
          _hover = false;
          _pressed = false;
        }),
        child: GestureDetector(
          onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
          onTapUp: disabled ? null : (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedScale(
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOutCubic,
            scale: scale,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onTap,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: widget.compact ? 31 : 40,
                  padding: EdgeInsets.symmetric(horizontal: widget.compact ? 13 : 18),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(color: border, width: 1),
                    boxShadow: shadowColor == Colors.transparent
                        ? null
                        : [
                            BoxShadow(
                              color: shadowColor,
                              blurRadius: _hover ? 18 : 12,
                              offset: Offset(0, _hover ? 6 : 4),
                              spreadRadius: -2,
                            ),
                          ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          widget.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: widget.compact ? 11 : 12.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.1,
                            color: fg,
                            height: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
