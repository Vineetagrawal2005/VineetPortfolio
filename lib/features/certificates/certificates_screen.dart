import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../content/portfolio_content.dart';
import '../../core/theme/app_palette.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/glass.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/page_scroll.dart';
import '../../core/widgets/tilt_card.dart';
import '../../routing/app_router.dart';

class CertificatesScreen extends StatelessWidget {
  const CertificatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final role = roleFromState(GoRouterState.of(context));
    final content = PortfolioContent.byRole[role]!;
    final certs = PortfolioContent.certificatesFor(role);
    final p = context.palette;
    final accent = roleThemes[role]!.accent;

    return PageScroll(
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final cols = w < 700 ? 1 : (w < 1000 ? 2 : 3);
          const gap = 24.0;
          final cardW = cols == 1 ? w : ((w - gap * (cols - 1)) / cols);
          final isMobile = w < 700;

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
                      '03 / CREDENTIALS',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Certificates',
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
                      content.certificatesIntro,
                      style: TextStyle(fontSize: 15.5, height: 1.6, color: p.secondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (certs.isEmpty)
                GlassPanel(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CREDENTIAL DETAILS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: p.secondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No certificates have been listed yet.',
                        style: TextStyle(fontSize: 15.5, height: 1.6, color: p.text),
                      ),
                      const SizedBox(height: 16),
                      AppPillButton(
                        label: 'Connect ↗',
                        color: accent,
                        onTap: () => context.go('/${role.slug}/contact'),
                      ),
                    ],
                  ),
                )
              else
                Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (int i = 0; i < certs.length; i++)
                      FadeSlideIn(
                        delay: Duration(milliseconds: 70 + i * 65),
                        child: SizedBox(width: cardW, child: _CertThumb(cert: certs[i], role: role)),
                      ),
                  ],
                ),
            ],
          );
      },
    ));
  }
}

class _CertThumb extends StatefulWidget {
  const _CertThumb({required this.cert, required this.role});
  final CertificateSlot cert;
  final PortfolioRole role;

  @override
  State<_CertThumb> createState() => _CertThumbState();
}

class _CertThumbState extends State<_CertThumb> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = roleThemes[widget.role]!;
    final accent = t.accent;
    final cert = widget.cert;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtitle = (cert.issuer == 'Add issuer' || cert.date == 'Add completion date')
        ? 'Add the course title, issuer, and completion date.'
        : '${cert.issuer} · ${cert.date}';

    return TiltCard(
      maxTilt: 6,
      borderRadius: 24,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => context.go('/${widget.role.slug}/certificates/${cert.id}'),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.85),
              border: Border.all(
                color: _hover ? accent.withValues(alpha: 0.85) : p.glassBorder,
                width: 1.1,
              ),
              boxShadow: [
                BoxShadow(
                  color: _hover ? accent.withValues(alpha: 0.24) : Colors.black.withValues(alpha: isDark ? 0.30 : 0.08),
                  blurRadius: _hover ? 26 : 16,
                  offset: const Offset(0, 10),
                  spreadRadius: -4,
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (cert.imageAsset != null && cert.imageAsset!.isNotEmpty)
                        Image.asset(
                          cert.imageAsset!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _placeholder(t, accent),
                        )
                      else
                        _placeholder(t, accent),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Colors.black.withValues(alpha: 0.32)],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CERTIFICATE SLOT / ${cert.fileNumber}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                          color: accent,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        cert.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: p.text),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13.5, height: 1.45, color: p.secondary),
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

  Widget _placeholder(RoleTheme t, Color accent) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [t.gradientStart, t.gradientEnd],
        ),
      ),
      child: Center(
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: accent.withValues(alpha: 0.22),
            border: Border.all(color: accent.withValues(alpha: 0.55)),
          ),
          child: const Icon(Icons.workspace_premium_outlined, size: 34, color: Colors.white),
        ),
      ),
    );
  }
}
