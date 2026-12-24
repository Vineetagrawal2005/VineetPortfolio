import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../content/portfolio_content.dart';
import '../../core/theme/app_palette.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/glass.dart';
import '../../core/widgets/page_scroll.dart';
import '../../core/widgets/tilt_card.dart';
import '../../routing/app_router.dart';

class CertificateDetailScreen extends StatelessWidget {
  const CertificateDetailScreen({super.key, required this.certificateId});
  final String certificateId;

  Future<void> _openVerify(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication, webOnlyWindowName: '_blank');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final role = roleFromState(GoRouterState.of(context));
    final certs = PortfolioContent.certificatesFor(role);
    final cert = PortfolioContent.certificateById(role, certificateId);

    if (cert == null) {
      return PageScroll(
        child: GlassPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Certificate not found for this role.'),
              const SizedBox(height: 12),
              AppPillButton(
                label: '← All certificates',
                onTap: () => context.go('/${role.slug}/certificates'),
              ),
            ],
          ),
        ),
      );
    }

    final idx = certs.indexWhere((c) => c.id == cert.id);
    final next = (idx >= 0 && certs.length > 1) ? certs[(idx + 1) % certs.length] : null;
    final p = context.palette;
    final accent = roleThemes[role]!.accent;
    final hasVerify = cert.verifyUrl != null && cert.verifyUrl!.isNotEmpty;

    return PageScroll(
      child: LayoutBuilder(
        builder: (context, c) {
        final isMobile = c.maxWidth < 900;
        final visual = TiltCard(
          maxTilt: 6,
          borderRadius: 24,
          child: GestureDetector(
            onTap: () => _zoom(context, cert, role),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: AspectRatio(aspectRatio: 4 / 3, child: _CertImage(cert: cert, role: role)),
            ),
          ),
        );

        final text = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppPillButton(
              label: '← All certificates',
              variant: AppButtonVariant.outline,
              compact: true,
              color: accent,
              onTap: () => context.go('/${role.slug}/certificates'),
            ),
            const SizedBox(height: 22),
            Text(
              '${role.label.toUpperCase()} / ${cert.issuer.toUpperCase()} / ${cert.date.toUpperCase()}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: accent,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              cert.title,
              style: TextStyle(
                fontSize: isMobile ? 38 : 52,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.3,
                height: 1.0,
                color: p.text,
              ),
            ),
            const SizedBox(height: 24),
            _Block(label: '01 / ABOUT', body: cert.about),
            const SizedBox(height: 14),
            _Block(label: '02 / WHAT I LEARNED', body: cert.whatILearned),
            const SizedBox(height: 14),
            _Block(
              label: '03 / VERIFY',
              body: hasVerify
                  ? 'Open the verification link to confirm this credential.'
                  : 'Verification link coming soon.',
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                AppPillButton(
                  label: hasVerify ? 'Verify ↗' : 'Verify ↗ · Coming soon',
                  color: accent,
                  onTap: hasVerify ? () => _openVerify(cert.verifyUrl!) : null,
                ),
                if (next != null)
                  AppPillButton(
                    label: 'Next certificate →',
                    variant: AppButtonVariant.outline,
                    color: accent,
                    onTap: () => context.go('/${role.slug}/certificates/${next.id}'),
                  ),
              ],
            ),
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

  void _zoom(BuildContext context, CertificateSlot cert, PortfolioRole role) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.88),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4,
                child: Center(child: _CertImage(cert: cert, role: role, fit: BoxFit.contain)),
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
}

class _CertImage extends StatelessWidget {
  const _CertImage({required this.cert, required this.role, this.fit = BoxFit.cover});
  final CertificateSlot cert;
  final PortfolioRole role;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (cert.imageAsset != null && cert.imageAsset!.isNotEmpty) {
      return Image.asset(
        cert.imageAsset!,
        fit: fit,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }
    return _placeholder();
  }

  Widget _placeholder() {
    final t = roleThemes[role]!;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [t.gradientStart, t.gradientEnd],
        ),
      ),
      child: const Center(
        child: Icon(Icons.workspace_premium_outlined, size: 54, color: Colors.white70),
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
