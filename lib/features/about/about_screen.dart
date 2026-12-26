import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../content/portfolio_content.dart';
import '../../core/theme/app_palette.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/glass.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/page_scroll.dart';
import '../../routing/app_router.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final role = roleFromState(GoRouterState.of(context));
    final content = PortfolioContent.byRole[role]!;
    final accent = roleThemes[role]!.accent;

    return PageScroll(
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final isMobile = w < 860;
          final intro = _IntroPanel(role: role, content: content, isMobile: isMobile);
          final cards = _InfoCards( role: role,accent: accent, roleLine: content.aboutRoleLine);

          if (isMobile) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FadeSlideIn(child: intro),
                const SizedBox(height: 20),
                FadeSlideIn(delay: const Duration(milliseconds: 90), child: cards),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: FadeSlideIn(child: intro)),
              const SizedBox(width: 24),
              Expanded(flex: 6, child: FadeSlideIn(delay: const Duration(milliseconds: 90), child: cards)),
            ],
          );
        },
      ),
    );
  }
}

class _IntroPanel extends StatelessWidget {
  const _IntroPanel({required this.role, required this.content, required this.isMobile});
  final PortfolioRole role;
  final RoleContent content;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final accent = roleThemes[role]!.accent;
    return GlassPanel(
      padding: EdgeInsets.all(isMobile ? 20 : 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'ABOUT',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.4, color: accent),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: isMobile ? 72 : 88,
                height: isMobile ? 72 : 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: accent, width: 2),
                   image: const DecorationImage(
      image: AssetImage('assets/images/profile.jpg'),
      fit: BoxFit.cover,
      alignment: Alignment(0, -0.3),
    ),
                ),
                
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Hi, I'm Vineet",
                      style: TextStyle(
                        fontSize: isMobile ? 30 : 40,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                        height: 1.1,
                        color: p.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Third-year ECE student at IIIT Naya Raipur.',
                      style: TextStyle(fontSize: 14, height: 1.6, color: p.secondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            content.aboutRoleLine,
            style: TextStyle(fontSize: 15, height: 1.7, color: p.text),
          ),
          const SizedBox(height: 10),
          Text(
            'I like building things that feel clear, useful, and well-finished.',
            style: TextStyle(fontSize: 14, height: 1.7, color: p.secondary),
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              AppPillButton(
                label: content.resumeUrl == null ? 'Download resume · Coming soon' : 'Download resume',
                color: accent,
                onTap: content.resumeUrl == null
                    ? null
                    : () => launchUrl(Uri.parse(content.resumeUrl!), webOnlyWindowName: '_blank'),
              ),
              AppPillButton(
                label: 'GitHub ↗',
                variant: AppButtonVariant.outline,
                color: p.text,
                onTap: () => launchUrl(Uri.parse(SiteContent.githubUrl), webOnlyWindowName: '_blank'),
              ),
              AppPillButton(
                label: 'Connect ↗',
                variant: AppButtonVariant.outline,
                color: p.text,
                onTap: () => context.go('/${role.slug}/contact'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoCards extends StatelessWidget {
  const _InfoCards({required this.role,required this.accent, required this.roleLine});
  final PortfolioRole role;
  final Color accent;
  final String roleLine;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _InfoCard(
          accent: accent,
          icon: Icons.person_outline,
          title: 'Who I am',
          body: 'Third-year ECE student at IIIT Naya Raipur.\n$roleLine',
        ),
        const SizedBox(height: 16),
        const _InfoCardStatic(
          icon: Icons.school_outlined,
          title: 'Education',
          body: 'B.Tech in Electronics & Communication Engineering\nIIIT Naya Raipur', 
        ),
        const SizedBox(height: 16),
        _InfoCardStatic(
  icon: Icons.track_changes_outlined,
  title: "What I'm looking for",
  body: switch (role) {
    PortfolioRole.flutter => 'A Software Development Engineer (SDE) or Flutter internship.',
    PortfolioRole.ece => 'An internship in VLSI, embedded or hardware roles.',
    PortfolioRole.threeD => '3D product design and rendering work.',
  },
),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.accent, required this.icon, required this.title, required this.body});
  final Color accent;
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GlassPanel(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: accent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: p.text)),
                const SizedBox(height: 6),
                Text(body, style: TextStyle(fontSize: 14, height: 1.6, color: p.secondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCardStatic extends StatelessWidget {
  const _InfoCardStatic({required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final role = roleFromState(GoRouterState.of(context));
    final accent = roleThemes[role]!.accent;
    return _InfoCard(accent: accent, icon: icon, title: title, body: body);
  }
}
