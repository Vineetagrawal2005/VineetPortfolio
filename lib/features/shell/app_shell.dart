import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../content/portfolio_content.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_mode_provider.dart';
import '../../../routing/app_router.dart';
import 'widgets/app_nav_bar.dart';
import 'widgets/role_switcher.dart';
import 'widgets/social_tab.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.role, required this.child});
  final PortfolioRole role;
  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  bool _precached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precached) return;
    _precached = true;
    for (final role in PortfolioRole.values) {
      final asset = PortfolioContent.byRole[role]?.heroImageAsset;
      if (asset != null && asset.isNotEmpty) {
        try {
          precacheImage(AssetImage(asset), context);
        } catch (_) {}
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: palette.page,
      body: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(child: _Ambient3DBackground(role: widget.role, isDark: isDark)),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final isMobile = AppBreakpoints.isMobile(w);
              final frameInset = isMobile ? 4.0 : 8.0;
              final stroke = isMobile ? 2.5 : 3.5;
              final corner = isMobile ? 20.0 : 26.0;
              final tabHeight = isMobile ? 36.0 : 40.0;
              final tabWidth = (w - (isMobile ? 48.0 : 96.0)).clamp(120.0, 320.0);
              final topPad = frameInset + stroke + tabHeight + 6;
              final sidePad = frameInset + stroke + (isMobile ? 6.0 : 14.0);
              final bottomPad = frameInset + stroke + (isMobile ? 6.0 : 10.0);

              return Stack(
                fit: StackFit.expand,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(sidePad, topPad, sidePad, bottomPad),
                    child: isMobile
                        ? _MobileShell(role: widget.role, child: widget.child)
                        : _DesktopShell(
                            role: widget.role,
                            width: w - sidePad * 2,
                            child: widget.child,
                          ),
                  ),
                  IgnorePointer(
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: FramePainter(
                        margin: frameInset,
                        thickness: stroke,
                        innerRadius: corner,
                        color: isDark ? const Color(0xFF05070B) : const Color(0xFF141824),
                        tabWidth: tabWidth,
                        tabHeight: tabHeight,
                      ),
                    ),
                  ),
                  Positioned(
                    top: frameInset + stroke - 1,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: SocialLinks(
                        mobile: isMobile,
                        tabWidth: tabWidth,
                        tabHeight: tabHeight,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class FramePainter extends CustomPainter {
  const FramePainter({
    this.margin = 8,
    this.thickness = 3.5,
    this.innerRadius = 26,
    this.color = const Color(0xFF0A0C12),
    this.tabWidth = 300,
    this.tabHeight = 40,
  });

  final double margin;
  final double thickness;
  final double innerRadius;
  final Color color;
  final double tabWidth;
  final double tabHeight;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 40 || size.height <= 40) return;
    final outer = (Offset.zero & size).deflate(margin);
    final inner = outer.deflate(thickness);

    final ring = Path()
      ..fillType = PathFillType.evenOdd
      ..addRRect(RRect.fromRectAndRadius(outer, Radius.circular(innerRadius + thickness)))
      ..addRRect(RRect.fromRectAndRadius(inner, Radius.circular(innerRadius)));

    final cx = size.width / 2;
    final top = inner.top;
    final half = (tabWidth / 2).clamp(40.0, (inner.width / 2) - 18.0);
    final h = tabHeight;
    const s = 14.0;
    const r = 16.0;

    final tab = Path()
      ..moveTo(cx - half - s, top - 1)
      ..quadraticBezierTo(cx - half, top - 1, cx - half, top + s)
      ..lineTo(cx - half, top + h - r)
      ..quadraticBezierTo(cx - half, top + h, cx - half + r, top + h)
      ..lineTo(cx + half - r, top + h)
      ..quadraticBezierTo(cx + half, top + h, cx + half, top + h - r)
      ..lineTo(cx + half, top + s)
      ..quadraticBezierTo(cx + half, top - 1, cx + half + s, top - 1)
      ..close();

    final paint = Paint()..color = color;
    canvas.drawPath(ring, paint);
    canvas.drawPath(tab, paint);
  }

  @override
  bool shouldRepaint(FramePainter old) =>
      old.margin != margin ||
      old.thickness != thickness ||
      old.innerRadius != innerRadius ||
      old.color != color ||
      old.tabWidth != tabWidth ||
      old.tabHeight != tabHeight;
}

/// Modern layered 3D ambient backdrop with role-reactive lighting orbs and subtle perspective grid.
class _Ambient3DBackground extends StatelessWidget {
  const _Ambient3DBackground({required this.role, required this.isDark});
  final PortfolioRole role;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final content = PortfolioContent.byRole[role]!;
    final accent = roleThemes[role]!.accent;
    final baseColor = isDark ? AppColors.darkPage : AppColors.lightPage;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 520),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeOutCubic,
      child: KeyedSubtree(
        key: ValueKey('${role.slug}-$isDark'),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: baseColor),
            if (content.heroImageAsset != null && content.heroImageAsset!.isNotEmpty)
              Image.asset(
                content.heroImageAsset!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            // Soft 3D atmospheric glow orbs reacting to current role accent.
            Positioned(
              top: -120,
              right: -90,
              child: Container(
                width: 460,
                height: 460,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      accent.withValues(alpha: isDark ? 0.30 : 0.22),
                      accent.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -150,
              left: -110,
              child: Container(
                width: 520,
                height: 520,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      (isDark ? const Color(0xFF38BDF8) : const Color(0xFF6366F1))
                          .withValues(alpha: isDark ? 0.16 : 0.12),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Subtle perspective depth grid lines.
            IgnorePointer(
              child: CustomPaint(
                painter: _DepthGridPainter(
                  color: (isDark ? Colors.white : const Color(0xFF1E293B))
                      .withValues(alpha: isDark ? 0.045 : 0.04),
                ),
              ),
            ),
            if (content.heroImageAsset != null && content.heroImageAsset!.isNotEmpty)
              ColoredBox(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.34)
                    : const Color(0xFFF5F6FA).withValues(alpha: 0.62),
              ),
          ],
        ),
      ),
    );
  }
}

class _DepthGridPainter extends CustomPainter {
  const _DepthGridPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const step = 48.0;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DepthGridPainter old) => old.color != color;
}

class _DesktopShell extends ConsumerWidget {
  const _DesktopShell({required this.role, required this.child, required this.width});
  final PortfolioRole role;
  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final section = sectionFromPath(GoRouterState.of(context).uri.path);
    final isCompactTop = width < 820;
    final mode = ref.watch(themeModeProvider);
    final isDark = _isDark(context, mode);
    final accent = roleThemes[role]!.accent;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(isCompactTop ? 16 : 96, 8, 14, 0),
          child: SizedBox(
            height: 38,
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.6), blurRadius: 8)],
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    SiteContent.name.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.6,
                      color: p.text,
                    ),
                  ),
                ),
                if (!isCompactTop) ...[
                  const SizedBox(width: 8),
                  Text(
                    SiteContent.portfolioIndex,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                      color: p.secondary,
                    ),
                  ),
                ],
                const Spacer(),
                if (section != ShellSection.home) ...[
                  CompactRoleSwitcher(currentRole: role),
                  const SizedBox(width: 10),
                ],
                _ThemeButton(
                  isDark: isDark,
                  compact: isCompactTop,
                  onTap: () => ref.read(themeModeProvider.notifier).toggle(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: Row(
            children: [
              SizedBox(
                width: 80,
                child: Padding(
                  padding: const EdgeInsets.only(top: 6, bottom: 14),
                  child: Column(
                    children: [
                      const Spacer(),
                      Flexible(
                        flex: 6,
                        child: AppNavBar(
                          active: section,
                          axis: Axis.vertical,
                          accent: accent,
                          onSelect: (s) => context.go(locationForSection(role, s)),
                        ),
                      ),
                      const Spacer(),
                      const _AvatarCircle(size: 48),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 14, 10),
                  child: Column(
                    children: [
                      Expanded(
                        child: child,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              SiteContent.footerLeft,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.4,
                                color: p.secondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              isCompactTop
                                  ? SiteContent.footerRightMobile
                                  : SiteContent.footerRightDesktop,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.4,
                                color: p.secondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MobileShell extends ConsumerWidget {
  const _MobileShell({required this.role, required this.child});
  final PortfolioRole role;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final section = sectionFromPath(GoRouterState.of(context).uri.path);
    final mode = ref.watch(themeModeProvider);
    final isDark = _isDark(context, mode);
    final accent = roleThemes[role]!.accent;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  SiteContent.name.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.3,
                    color: p.text,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _ThemeButton(
                isDark: isDark,
                compact: true,
                onTap: () => ref.read(themeModeProvider.notifier).toggle(),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: AppNavBar(
              active: section,
              axis: Axis.horizontal,
              accent: accent,
              onSelect: (s) => context.go(locationForSection(role, s)),
            ),
          ),
        ),
        if (section != ShellSection.home)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: CompactRoleSwitcher(currentRole: role),
            ),
          ),
        const SizedBox(height: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Column(
              children: [
                Expanded(
                  child: child,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        SiteContent.footerLeft,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                          color: p.secondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        SiteContent.footerRightMobile,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                          color: p.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AvatarCircle extends StatelessWidget {
  const _AvatarCircle({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.flutterAccent, AppColors.accentCircle],
        ),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.flutterAccent.withValues(alpha: 0.38),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const Center(
        child: Text(
          SiteContent.initials,
          style: TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }
}

class _ThemeButton extends StatelessWidget {
  const _ThemeButton({required this.isDark, required this.onTap, this.compact = false});
  final bool isDark;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: p.themeButtonBg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: p.glassBorder, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 14, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isDark ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined,
                  size: 14,
                  color: p.themeButtonFg,
                ),
                if (!compact) ...[
                  const SizedBox(width: 7),
                  Text(
                    isDark ? 'Light mode' : 'Dark mode',
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: p.themeButtonFg,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

bool _isDark(BuildContext context, ThemeMode mode) => switch (mode) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system => MediaQuery.platformBrightnessOf(context) == Brightness.dark,
    };
