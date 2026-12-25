import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../content/portfolio_content.dart';
import '../../core/theme/app_palette.dart';
import '../../core/widgets/glass.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/page_scroll.dart';
import '../../core/widgets/tilt_card.dart';
import '../../routing/app_router.dart';

class ExperienceScreen extends StatelessWidget {
  const ExperienceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final role = roleFromState(GoRouterState.of(context));
    final content = PortfolioContent.byRole[role]!;
    final p = context.palette;
    final accent = roleThemes[role]!.accent;

    return PageScroll(
      child: LayoutBuilder(
        builder: (context, c) {
          final isMobile = c.maxWidth < 700;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              GlassPanel(
                padding: const EdgeInsets.all(24),
                accentGlow: accent,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '02 / BACKGROUND',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Experience',
                      style: TextStyle(
                        fontSize: isMobile ? 38 : 54,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.4,
                        height: 1.0,
                        color: p.text,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      content.experienceIntro,
                      style: TextStyle(fontSize: 15.5, height: 1.6, color: p.secondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              for (int i = 0; i < content.focusItems.length; i++)
                FadeSlideIn(
                  delay: Duration(milliseconds: 80 + i * 75),
                  child: _TimelineItem(
                    item: content.focusItems[i],
                    accent: accent,
                    isLast: i == content.focusItems.length - 1,
                    onTap: () => context.go('/${role.slug}/projects'),
                  ),
                ),
              const SizedBox(height: 16),
              GlassPanel(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PORTFOLIO NOTE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: p.secondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      content.portfolioNote,
                      style: TextStyle(fontSize: 15.5, height: 1.7, color: p.text),
                    ),
                  ],
                ),
              ),
            ],
          );
      },
    ));
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.item,
    required this.accent,
    required this.isLast,
    required this.onTap,
  });

  final FocusItem item;
  final Color accent;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent,
                    boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.5), blurRadius: 12)],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: accent.withValues(alpha: 0.35),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: TiltCard(
                maxTilt: 4,
                borderRadius: 24,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: onTap,
                    child: GlassPanel(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(item.icon, size: 18, color: accent),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  item.category,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.2,
                                    color: accent,
                                  ),
                                ),
                              ),
                              Icon(Icons.north_east, size: 18, color: p.secondary),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: p.text,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.description,
                            style: TextStyle(fontSize: 15.5, height: 1.7, color: p.secondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
