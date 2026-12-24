import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../content/portfolio_content.dart';
import '../../core/theme/app_palette.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/glass.dart';
import '../../core/widgets/page_scroll.dart';
import '../../core/widgets/tilt_card.dart';
import '../../routing/app_router.dart';
import 'widgets/project_visuals.dart';

class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({super.key, required this.projectId});
  final String projectId;

  @override
  Widget build(BuildContext context) {
    final role = roleFromState(GoRouterState.of(context));
    final project = PortfolioContent.projectById(projectId);
    final roleProjects = PortfolioContent.projectsFor(role);

    if (project == null || !project.roles.contains(role)) {
      return PageScroll(
        child: GlassPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Project not found for this role.'),
              const SizedBox(height: 12),
              AppPillButton(
                label: '← All project files',
                onTap: () => context.go('/${role.slug}/projects'),
              ),
            ],
          ),
        ),
      );
    }

    final idx = roleProjects.indexWhere((p) => p.id == project.id);
    final next = (idx >= 0 && roleProjects.length > 1)
        ? roleProjects[(idx + 1) % roleProjects.length]
        : null;
    final p = context.palette;
    final accent = roleThemes[role]!.accent;

    return PageScroll(
      child: LayoutBuilder(
        builder: (context, c) {
        final isMobile = c.maxWidth < 900;
        final visual = TiltCard(
          maxTilt: 6,
          borderRadius: 24,
          child: Hero(
            tag: 'project-${role.slug}-${project.id}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: ProjectVisual(kind: project.visualKind),
              ),
            ),
          ),
        );

        final text = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppPillButton(
              label: '← All project files',
              variant: AppButtonVariant.outline,
              compact: true,
              color: accent,
              onTap: () => context.go('/${role.slug}/projects'),
            ),
            const SizedBox(height: 22),
            Text(
              '${role.label.toUpperCase()} / ${project.type} / CASE STUDY',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: accent,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              project.title,
              style: TextStyle(
                fontSize: isMobile ? 38 : 52,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.3,
                height: 1.0,
                color: p.text,
              ),
            ),
            const SizedBox(height: 24),
            _Block(label: '01 / THE IDEA', body: project.idea),
            const SizedBox(height: 14),
            _Block(label: '02 / THE APPROACH', body: project.approach),
            const SizedBox(height: 14),
            _Block(label: '03 / WHAT’S INSIDE', body: project.inside),
            if (next != null) ...[
              const SizedBox(height: 24),
              AppPillButton(
                label: 'Next file →',
                color: accent,
                onTap: () => context.go('/${role.slug}/projects/${next.id}'),
              ),
            ],
          ],
        );

        return isMobile
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [visual, const SizedBox(height: 24), text])
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: visual),
                  const SizedBox(width: 32),
                  Expanded(flex: 5, child: text),
                ],
              );
      },
    ));
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.label, required this.body});
  final String label;
  final String body;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GlassPanel(
      padding: const EdgeInsets.all(18),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: p.secondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(body, style: TextStyle(fontSize: 15, height: 1.7, color: p.text)),
        ],
      ),
    );
  }
}
