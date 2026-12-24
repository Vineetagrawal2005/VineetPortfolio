import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../content/portfolio_content.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/glass.dart';
import '../../core/widgets/page_scroll.dart';
import '../../core/widgets/tilt_card.dart';
import '../../routing/app_router.dart';

class RequestSentScreen extends StatelessWidget {
  const RequestSentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final role = roleFromState(GoRouterState.of(context));
    final t = roleThemes[role]!;
    final accent = t.accent;

    return PageScroll(
      child: LayoutBuilder(
        builder: (context, c) {
        final w = c.maxWidth;
        final isMobile = w < 640;
        final isTablet = w >= 640 && w < 940;
        final gap = isMobile ? AppSpacing.gapMobile : AppSpacing.gap + 4;

        final panel = TiltCard(
          maxTilt: 5,
          borderRadius: AppRadius.cardLg,
          child: Container(
            constraints: isMobile ? null : const BoxConstraints(minHeight: 330),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [t.gradientStart, t.gradientEnd],
              ),
              borderRadius: BorderRadius.circular(AppRadius.cardLg),
              border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.28),
                  blurRadius: 28,
                  offset: const Offset(0, 14),
                  spreadRadius: -6,
                ),
              ],
            ),
            padding: EdgeInsets.all(isMobile ? 20 : 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '04 / CONTACT',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  SiteContent.requestSentPanelTitle,
                  style: TextStyle(
                    fontSize: isMobile ? 30 : 38,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.9,
                    height: 1.08,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  SiteContent.requestSentPanelBody,
                  style: TextStyle(
                    fontSize: 14.5,
                    height: 1.6,
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
                if (!isMobile) ...[
                  const SizedBox(height: 28),
                  Center(
                    child: Container(
                      width: 108,
                      height: 108,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.14),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                      ),
                      child: const Icon(Icons.check_rounded, size: 42, color: Colors.white),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );

        final card = GlassPanel(
          padding: EdgeInsets.all(isMobile ? 20 : 32),
          accentGlow: accent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                  border: Border.all(color: accent.withValues(alpha: 0.5)),
                  boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.28), blurRadius: 18)],
                ),
                child: Icon(Icons.check_rounded, color: accent, size: 30),
              ),
              const SizedBox(height: 24),
              Text(
                SiteContent.requestSentTitle,
                style: TextStyle(
                  fontSize: isMobile ? 28 : 38,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.9,
                  height: 1.08,
                  color: context.palette.text,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                SiteContent.requestSentBody,
                style: TextStyle(fontSize: 15, height: 1.6, color: context.palette.secondary),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  AppPillButton(
                    label: '← Back to the form',
                    color: accent,
                    onTap: () => context.go('/${role.slug}/contact'),
                  ),
                  AppPillButton(
                    label: 'Return to portfolio',
                    variant: AppButtonVariant.outline,
                    color: context.palette.text,
                    onTap: () => context.go('/${role.slug}'),
                  ),
                ],
              ),
            ],
          ),
        );

        if (isMobile) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [panel, SizedBox(height: gap), card],
          );
        }
        final panelW = isTablet ? 230.0 : 330.0;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: panelW, child: panel),
            SizedBox(width: gap),
            Expanded(child: card),
          ],
        );
      },
    ));
  }
}
