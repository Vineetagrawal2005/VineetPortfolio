import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../content/portfolio_content.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_theme.dart';
import '../../../routing/app_router.dart';

class CompactRoleSwitcher extends StatelessWidget {
  const CompactRoleSwitcher({super.key, required this.currentRole});
  final PortfolioRole currentRole;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: p.glassBorder, width: 1),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final role in PortfolioRole.values)
              _Chip(
                role: role,
                active: role == currentRole,
                onTap: () => _switch(context, role),
              ),
          ],
        ),
      ),
    );
  }

  void _switch(BuildContext context, PortfolioRole role) {
    if (role == currentRole) return;
    final section = sectionFromPath(GoRouterState.of(context).uri.path);
    context.go(locationForSection(role, section));
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.role, required this.active, required this.onTap});
  final PortfolioRole role;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final accent = roleThemes[role]!.accent;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? accent : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Text(
          role.shortLabel,
          maxLines: 1,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.4,
            color: active ? AppColors.contrastOn(accent) : p.text,
          ),
        ),
      ),
    );
  }
}
