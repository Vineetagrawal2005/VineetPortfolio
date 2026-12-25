import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../content/portfolio_content.dart';
import '../../core/theme/app_palette.dart';
import '../../core/widgets/glass.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/page_scroll.dart';
import '../../routing/app_router.dart';

class SkillsScreen extends StatelessWidget {
  const SkillsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final role = roleFromState(GoRouterState.of(context));
    final content = PortfolioContent.byRole[role]!;
    final p = context.palette;
    final accent = roleThemes[role]!.accent;

    return PageScroll(
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final isMobile = w < 860;

          final intro = GlassPanel(
            padding: EdgeInsets.all(isMobile ? 20 : 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'SKILLS',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.4, color: accent),
                ),
                const SizedBox(height: 16),
                Text(
                  '${role.label} skills',
                  style: TextStyle(
                    fontSize: isMobile ? 32 : 44,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.0,
                    height: 1.05,
                    color: p.text,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  content.skillsIntro,
                  style: TextStyle(fontSize: 15, height: 1.7, color: p.secondary),
                ),
              ],
            ),
          );

          final cards = Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < content.skillGroups.length; i++) ...[
                FadeSlideIn(
                  delay: Duration(milliseconds: 70 + i * 70),
                  child: _SkillGroupCard(group: content.skillGroups[i], accent: accent),
                ),
                if (i != content.skillGroups.length - 1) const SizedBox(height: 16),
              ],
            ],
          );

          if (isMobile) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FadeSlideIn(child: intro),
                const SizedBox(height: 20),
                cards,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 4, child: FadeSlideIn(child: intro)),
              const SizedBox(width: 24),
              Expanded(flex: 6, child: cards),
            ],
          );
        },
      ),
    );
  }
}

class _SkillGroupCard extends StatelessWidget {
  const _SkillGroupCard({required this.group, required this.accent});
  final SkillGroup group;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GlassPanel(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(group.icon, size: 18, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  group.title,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: p.text),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final item in group.items)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: accent.withValues(alpha: 0.28)),
                  ),
                  child: Text(
                    item.name,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.text),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
