import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../content/portfolio_content.dart';
import '../../core/theme/app_palette.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/glass.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/page_scroll.dart';
import '../../core/widgets/tilt_card.dart';
import '../../routing/app_router.dart';
import 'widgets/project_visuals.dart';

class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({super.key, required this.projectId});
  final String projectId;

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  int _activeMedia = 0;

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication, webOnlyWindowName: '_blank');
    } catch (_) {}
  }

  void _openLightbox(BuildContext context, ProjectItem project, int index) {
    final hasPhotos = project.mediaAssets.isNotEmpty;
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.90),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4,
                child: Center(
                  child: hasPhotos
                      ? Image.asset(
                          project.mediaAssets[index.clamp(0, project.mediaAssets.length - 1)],
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => ProjectVisual(kind: project.visualKind),
                        )
                      : AspectRatio(
                          aspectRatio: 4 / 3,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: ProjectVisual(kind: project.visualKind),
                          ),
                        ),
                ),
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: Material(
                color: Colors.black.withValues(alpha: 0.55),
                shape: const CircleBorder(),
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final role = roleFromState(GoRouterState.of(context));
    final project = PortfolioContent.projectById(widget.projectId);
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

    final isThreeD = role == PortfolioRole.threeD;
    final isFlutter = role == PortfolioRole.flutter;
    final hasGithub = !isThreeD && (project.githubUrl?.isNotEmpty ?? false);
    final hasDemo = isFlutter && (project.demoUrl?.isNotEmpty ?? false);
    final hasApk = isFlutter && (project.apkUrl?.isNotEmpty ?? false);
    final hasVideo = isThreeD && (project.videoUrl?.isNotEmpty ?? false);
    final hasPhotos = project.mediaAssets.isNotEmpty;
    final safeMediaIdx = hasPhotos ? _activeMedia.clamp(0, project.mediaAssets.length - 1) : 0;

    return PageScroll(
      child: LayoutBuilder(
        builder: (context, c) {
          final isMobile = c.maxWidth < 900;

          final mainMedia = TiltCard(
            maxTilt: 6,
            borderRadius: 24,
            child: GestureDetector(
              onTap: () => _openLightbox(context, project, safeMediaIdx),
              child: Hero(
                tag: 'project-${role.slug}-${project.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: AspectRatio(
                    aspectRatio: isThreeD ? 16 / 10 : 4 / 3,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (hasPhotos)
                          Image.asset(
                            project.mediaAssets[safeMediaIdx],
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => ProjectVisual(kind: project.visualKind),
                          )
                        else
                          ProjectVisual(kind: project.visualKind),
                        if (isThreeD)
                          Positioned(
                            top: 14,
                            left: 14,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    hasVideo ? Icons.play_circle_outline_rounded : Icons.photo_library_outlined,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 6),
                                  const Text(
                                    '3D SHOWCASE · TAP TO ZOOM',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.9,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        if (hasVideo)
                          Center(
                            child: Material(
                              color: Colors.black.withValues(alpha: 0.48),
                              shape: CircleBorder(
                                side: BorderSide(color: Colors.white.withValues(alpha: 0.55), width: 1.5),
                              ),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () => _openUrl(project.videoUrl!),
                                child: const SizedBox(
                                  width: 64,
                                  height: 64,
                                  child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 36),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );

          final visualColumn = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              mainMedia,
              if (hasPhotos && project.mediaAssets.length > 1) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 68,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: project.mediaAssets.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, i) {
                      final active = i == safeMediaIdx;
                      return GestureDetector(
                        onTap: () => setState(() => _activeMedia = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 96,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: active ? accent : p.glassBorder,
                              width: active ? 2 : 1,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset(
                            project.mediaAssets[i],
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => ProjectVisual(kind: project.visualKind),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          );

          final actions = <Widget>[
            if (hasVideo)
              AppPillButton(
                label: 'Watch demo video ↗',
                color: accent,
                onTap: () => _openUrl(project.videoUrl!),
              ),
            if (isThreeD)
              AppPillButton(
                label: hasPhotos ? 'Open gallery ↗' : 'View full preview ↗',
                variant: hasVideo ? AppButtonVariant.outline : AppButtonVariant.dark,
                color: hasVideo ? p.text : accent,
                onTap: () => _openLightbox(context, project, safeMediaIdx),
              ),
            if (hasDemo)
              AppPillButton(
                label: 'Live demo ↗',
                color: accent,
                onTap: () => _openUrl(project.demoUrl!),
              ),
            if (hasApk)
              AppPillButton(
                label: 'Download APK ↓',
                variant: hasDemo ? AppButtonVariant.outline : AppButtonVariant.dark,
                color: hasDemo ? accent : accent,
                onTap: () => _openUrl(project.apkUrl!),
              ),
            if (hasGithub)
              AppPillButton(
                label: 'GitHub ↗',
                variant: (hasDemo || hasApk) ? AppButtonVariant.outline : AppButtonVariant.dark,
                color: (hasDemo || hasApk) ? p.text : accent,
                onTap: () => _openUrl(project.githubUrl!),
              ),
            if (next != null)
              AppPillButton(
                label: 'Next file →',
                variant: AppButtonVariant.outline,
                color: p.text,
                onTap: () => context.go('/${role.slug}/projects/${next.id}'),
              ),
          ];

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
                '${role.label.toUpperCase()} / ${project.type} / ${isThreeD ? 'MEDIA SHOWCASE' : 'CASE STUDY'}',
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
              const SizedBox(height: 22),
              if (actions.isNotEmpty) ...[
                Wrap(spacing: 10, runSpacing: 10, children: actions),
                const SizedBox(height: 22),
              ],
              _Block(label: '01 / THE IDEA', body: project.idea),
              const SizedBox(height: 14),
              _Block(label: '02 / THE APPROACH', body: project.approach),
              const SizedBox(height: 14),
              _Block(label: '03 / WHAT’S INSIDE', body: project.inside),
            ],
          );

          return isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FadeSlideIn(child: visualColumn),
                    const SizedBox(height: 24),
                    FadeSlideIn(delay: const Duration(milliseconds: 90), child: text),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: FadeSlideIn(child: visualColumn)),
                    const SizedBox(width: 32),
                    Expanded(
                      flex: 5,
                      child: FadeSlideIn(delay: const Duration(milliseconds: 90), child: text),
                    ),
                  ],
                );
        },
      ),
    );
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
