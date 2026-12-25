import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../content/portfolio_content.dart';
import '../../core/theme/app_palette.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/glass.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/page_scroll.dart';
import '../../core/widgets/role_3d_stage.dart';
import '../../core/widgets/tilt_card.dart';
import '../../routing/app_router.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _lastWheel = DateTime.fromMillisecondsSinceEpoch(0);

  void _goTo(PortfolioRole role) => context.go('/${role.slug}');

  void _step(PortfolioRole current, int delta) {
    final idx = current.index + delta;
    if (idx < 0 || idx >= PortfolioRole.values.length) return;
    _goTo(PortfolioRole.values[idx]);
  }

  void _wheelStep(PortfolioRole current, int delta) {
    final now = DateTime.now();
    if (now.difference(_lastWheel).inMilliseconds < 400) return;
    _lastWheel = now;
    _step(current, delta);
  }

  @override
  Widget build(BuildContext context) {
    final role = roleFromState(GoRouterState.of(context));
    final projects = PortfolioContent.projectsFor(role);
    final p = context.palette;
    final accent = roleThemes[role]!.accent;

    return PageScroll(
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final isMobile = w < 700;
          final gap = isMobile ? 16.0 : 24.0;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Listener(
                onPointerSignal: (e) {
                  if (e is PointerScrollEvent && e.scrollDelta.dx.abs() > e.scrollDelta.dy.abs()) {
                    if (e.scrollDelta.dx.abs() > 0) _wheelStep(role, e.scrollDelta.dx > 0 ? 1 : -1);
                  }
                },
                child: GestureDetector(
                  onHorizontalDragEnd: (d) {
                    final v = d.primaryVelocity ?? 0;
                    if (v < -120) _step(role, 1);
                    if (v > 120) _step(role, -1);
                  },
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 380),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeOutCubic,
                    child: KeyedSubtree(
                      key: ValueKey(role),
                      child: _HeroContent(
                        role: role,
                        isMobile: isMobile,
                        onPrev: () => _step(role, -1),
                        onNext: () => _step(role, 1),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int i = 0; i < PortfolioRole.values.length; i++)
                    GestureDetector(
                      onTap: () => _goTo(PortfolioRole.values[i]),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: role.index == i ? 24 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: role.index == i ? accent : p.text.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: role.index == i
                              ? [BoxShadow(color: accent.withValues(alpha: 0.5), blurRadius: 8)]
                              : null,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: gap),
              FadeSlideIn(
                delay: const Duration(milliseconds: 80),
                child: _RoleStrip(currentRole: role, onSelect: _goTo),
              ),
              SizedBox(height: gap),
              FadeSlideIn(
                delay: const Duration(milliseconds: 150),
                child: isMobile
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _MiniCard(
                            title: 'Open my project files',
                            eyebrow: '01 / PROJECT CABINET',
                            meta: '${projects.length.toString().padLeft(2, '0')} FILE${projects.length == 1 ? '' : 'S'}',
                            button: 'Browse projects ↗',
                            onTap: () => context.go('/${role.slug}/projects'),
                          ),
                          const SizedBox(height: 16),
                          _MiniCard(
                            title: 'Beyond the work',
                            eyebrow: '02 / BACKGROUND',
                            meta: role.label,
                            button: 'Experience ↗',
                            onTap: () => context.go('/${role.slug}/experience'),
                            secondaryLabel: 'Certificates ↗',
                            onSecondary: () => context.go('/${role.slug}/certificates'),
                          ),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _MiniCard(
                              title: 'Open my project files',
                              eyebrow: '01 / PROJECT CABINET',
                              meta: '${projects.length.toString().padLeft(2, '0')} FILE${projects.length == 1 ? '' : 'S'}',
                              button: 'Browse projects ↗',
                              onTap: () => context.go('/${role.slug}/projects'),
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: _MiniCard(
                              title: 'Beyond the work',
                              eyebrow: '02 / BACKGROUND',
                              meta: role.label,
                              button: 'Experience ↗',
                              onTap: () => context.go('/${role.slug}/experience'),
                              secondaryLabel: 'Certificates ↗',
                              onSecondary: () => context.go('/${role.slug}/certificates'),
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 16),
            ],
          );
      },
    ));
  }
}

class _HeroContent extends StatelessWidget {
  const _HeroContent({
    required this.role,
    required this.isMobile,
    required this.onPrev,
    required this.onNext,
  });

  final PortfolioRole role;
  final bool isMobile;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  Future<void> _openResume(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication, webOnlyWindowName: '_blank');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final content = PortfolioContent.byRole[role]!;
    final p = context.palette;
    final accent = roleThemes[role]!.accent;
    final titleStyle = TextStyle(
      fontSize: isMobile ? 40 : 68,
      fontWeight: FontWeight.w800,
      letterSpacing: -1.8,
      height: 0.98,
      color: p.text,
    );
    final bodyStyle = TextStyle(fontSize: isMobile ? 15 : 16, height: 1.65, color: p.secondary);

    final textBlock = Padding(
      padding: EdgeInsets.fromLTRB(isMobile ? 2 : 12, isMobile ? 18 : 20, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: accent.withValues(alpha: 0.40)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.7), blurRadius: 6)],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    '${role.badge}  ·  ${content.heroTags}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(content.heroTitle, style: titleStyle, softWrap: false),
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Text(content.heroIntro, style: bodyStyle),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              AppPillButton(
                label: 'Explore projects ↗',
                color: accent,
                onTap: () => context.go('/${role.slug}/projects'),
              ),
              AppPillButton(
                label: content.resumeUrl == null ? 'Resume · Coming soon' : 'Download resume ↗',
                variant: AppButtonVariant.outline,
                color: p.text,
                onTap: content.resumeUrl == null ? null : () => _openResume(content.resumeUrl!),
              ),
            ],
          ),
        ],
      ),
    );

    final image = TiltCard(
      maxTilt: 7,
      borderRadius: 28,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white.withValues(alpha: 0.24), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.26),
              blurRadius: 34,
              offset: const Offset(0, 18),
              spreadRadius: -8,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.28),
              blurRadius: 26,
              offset: const Offset(0, 12),
              spreadRadius: -6,
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: AspectRatio(
          aspectRatio: isMobile ? 4 / 3 : 5 / 4,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _HeroVisual(asset: content.heroImageAsset, role: role),
              Positioned(
                top: 14,
                left: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.34),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.view_in_ar_rounded, size: 12, color: Colors.white),
                      SizedBox(width: 6),
                      Text(
                        'INTERACTIVE 3D',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(left: 10, top: 0, bottom: 0, child: Center(child: _Arrow(icon: Icons.chevron_left, onTap: onPrev))),
              Positioned(right: 10, top: 0, bottom: 0, child: Center(child: _Arrow(icon: Icons.chevron_right, onTap: onNext))),
            ],
          ),
        ),
      ),
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [image, textBlock],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(flex: 5, child: textBlock),
        const SizedBox(width: 28),
        Expanded(flex: 6, child: image),
      ],
    );
  }
}

class _HeroVisual extends StatelessWidget {
  const _HeroVisual({required this.asset, required this.role});
  final String? asset;
  final PortfolioRole role;

  @override
  Widget build(BuildContext context) {
    if (asset != null && asset!.isNotEmpty) {
      return Image.asset(
        asset!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Role3DStage(role: role),
      );
    }
    return Role3DStage(role: role);
  }
}

class _RoleStrip extends StatelessWidget {
  const _RoleStrip({required this.currentRole, required this.onSelect});
  final PortfolioRole currentRole;
  final ValueChanged<PortfolioRole> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GlassPanel(
      padding: const EdgeInsets.all(18),
      radius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  'SELECT A ROLE',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: p.secondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '01 — 03',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: p.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, c) {
              final narrow = c.maxWidth < 520;
              final chips = [
                for (int i = 0; i < PortfolioRole.values.length; i++)
                  _RoleChip(
                    role: PortfolioRole.values[i],
                    selected: PortfolioRole.values[i] == currentRole,
                    onTap: () => onSelect(PortfolioRole.values[i]),
                  ),
              ];
              if (narrow) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < chips.length; i++) ...[
                      chips[i],
                      if (i != chips.length - 1) const SizedBox(height: 10),
                    ],
                  ],
                );
              }
              return Row(
                children: [
                  for (int i = 0; i < chips.length; i++) ...[
                    Expanded(child: chips[i]),
                    if (i != chips.length - 1) const SizedBox(width: 12),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({required this.role, required this.selected, required this.onTap});
  final PortfolioRole role;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = roleThemes[role]!.accent;
    final p = context.palette;
    final label = role == PortfolioRole.threeD ? '3D Design' : role.label;

    return TiltCard(
      maxTilt: 4,
      borderRadius: 18,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: selected ? accent.withValues(alpha: 0.16) : p.glassFill,
              border: Border.all(
                color: selected ? accent : p.glassBorder,
                width: selected ? 1.4 : 1,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.22),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                        spreadRadius: -4,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      role.number,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: selected ? accent : p.secondary,
                      ),
                    ),
                    const Spacer(),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected ? accent : Colors.transparent,
                        boxShadow: selected
                            ? [BoxShadow(color: accent.withValues(alpha: 0.7), blurRadius: 8)]
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.text),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  const _MiniCard({
    required this.title,
    required this.eyebrow,
    required this.meta,
    required this.button,
    required this.onTap,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String title;
  final String eyebrow;
  final String meta;
  final String button;
  final VoidCallback onTap;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final accent = roleThemes[roleFromState(GoRouterState.of(context))]!.accent;

    return TiltCard(
      maxTilt: 4.5,
      borderRadius: 24,
      child: GlassPanel(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    eyebrow,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: p.secondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  meta,
                  maxLines: 1,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: accent),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
                color: p.text,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                AppPillButton(label: button, onTap: onTap, color: accent),
                if (secondaryLabel != null)
                  AppPillButton(
                    label: secondaryLabel!,
                    variant: AppButtonVariant.outline,
                    onTap: onSecondary,
                    color: p.text,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.34),
      shape: CircleBorder(side: BorderSide(color: Colors.white.withValues(alpha: 0.25))),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: 36, height: 36, child: Icon(icon, color: Colors.white, size: 20)),
      ),
    );
  }
}
