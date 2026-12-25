import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../content/portfolio_content.dart';
import '../../core/theme/app_palette.dart';
import '../../core/widgets/glass.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/page_scroll.dart';
import '../../core/widgets/tilt_card.dart';
import '../../routing/app_router.dart';
import 'widgets/project_visuals.dart';

class ProjectsScreen extends StatelessWidget {
  const ProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final role = roleFromState(GoRouterState.of(context));
    final content = PortfolioContent.byRole[role]!;
    final projects = PortfolioContent.projectsFor(role);
    final p = context.palette;
    final accent = roleThemes[role]!.accent;

    return PageScroll(
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final cols = w < 700 ? 1 : (w < 1000 ? 2 : 3);
          const gap = 24.0;
          final cardW = cols == 1 ? w : ((w - gap * (cols - 1)) / cols);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              FadeSlideIn(
                child: GlassPanel(
                padding: const EdgeInsets.all(24),
                accentGlow: accent,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '01 / PROJECT CABINET',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Project files',
                      style: TextStyle(
                        fontSize: w < 700 ? 38 : 54,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.4,
                        height: 1.0,
                        color: p.text,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Open a folder to see the idea, the approach, and what goes inside.',
                      style: TextStyle(fontSize: 15.5, height: 1.6, color: p.secondary),
                    ),
                  ],
                ),
              ),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (int i = 0; i < projects.length; i++)
                    FadeSlideIn(
                      delay: Duration(milliseconds: 70 + i * 65),
                      child: SizedBox(
                        width: cardW,
                        height: cols == 1 ? 280 : 340,
                        child: _ProjectImageCard(project: projects[i], role: role),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              FadeSlideIn(
                delay: Duration(milliseconds: 140 + projects.length * 65),
                child: GlassPanel(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ABOUT THESE FILES',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: p.secondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      content.aboutFilesLine,
                      style: TextStyle(fontSize: 15.5, height: 1.7, color: p.text),
                    ),
                  ],
                ),
              ),
              ),
            ],
          );
      },
    ));
  }
}

class _ProjectImageCard extends StatefulWidget {
  const _ProjectImageCard({required this.project, required this.role});
  final ProjectItem project;
  final PortfolioRole role;

  @override
  State<_ProjectImageCard> createState() => _ProjectImageCardState();
}

class _ProjectImageCardState extends State<_ProjectImageCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final accent = roleThemes[widget.role]!.accent;
    return TiltCard(
      maxTilt: 7,
      borderRadius: 24,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => context.go('/${widget.role.slug}/projects/${widget.project.id}'),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: _hover ? accent.withValues(alpha: 0.85) : Colors.white.withValues(alpha: 0.18),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: _hover ? accent.withValues(alpha: 0.28) : Colors.black.withValues(alpha: 0.26),
                  blurRadius: _hover ? 28 : 18,
                  offset: const Offset(0, 12),
                  spreadRadius: -6,
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Hero(
                  tag: 'project-${widget.role.slug}-${widget.project.id}',
                  child: ProjectVisual(kind: widget.project.visualKind),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.22),
                        Colors.black.withValues(alpha: 0.84),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'FILE ${widget.project.fileNumber} / ${widget.project.type}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.project.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.08,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.project.shortDescription,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: Colors.white.withValues(alpha: 0.84),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.role == PortfolioRole.threeD) ...[
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black.withValues(alpha: 0.36),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                          ),
                          child: Icon(
                            (widget.project.videoUrl?.isNotEmpty ?? false)
                                ? Icons.play_arrow_rounded
                                : Icons.photo_library_outlined,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ] else if (widget.project.githubUrl != null &&
                          widget.project.githubUrl!.isNotEmpty) ...[
                        Tooltip(
                          message: 'Open GitHub repository',
                          child: InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: () async {
                              final uri = Uri.tryParse(widget.project.githubUrl!);
                              if (uri == null) return;
                              try {
                                await launchUrl(
                                  uri,
                                  mode: LaunchMode.externalApplication,
                                  webOnlyWindowName: '_blank',
                                );
                              } catch (_) {}
                            },
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.black.withValues(alpha: 0.36),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                              ),
                              child: const Icon(Icons.code_rounded, color: Colors.white, size: 16),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _hover ? accent : Colors.black.withValues(alpha: 0.32),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                        ),
                        child: const Icon(Icons.north_east, color: Colors.white, size: 16),
                      ),
                    ],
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
