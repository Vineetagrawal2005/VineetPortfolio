import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../content/portfolio_content.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/glass.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/page_scroll.dart';
import '../../core/widgets/tilt_card.dart';
import '../../routing/app_router.dart';

class ShareScreen extends StatefulWidget {
  const ShareScreen({super.key});

  @override
  State<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends State<ShareScreen> {
  int _portfolioIndex = 0;
  int _socialIndex = 0;

  Future<void> _copy(BuildContext context, String text, String label) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('$label link copied!'),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
    } catch (_) {}
  }

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication, webOnlyWindowName: '_blank');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final role = roleFromState(GoRouterState.of(context));
    final content = PortfolioContent.byRole[role]!;
    final p = context.palette;
    final accent = roleThemes[role]!.accent;

    final activeResumeUrl = (content.resumeUrl != null && content.resumeUrl!.isNotEmpty)
        ? content.resumeUrl!
        : SiteContent.resumeUrl;

    final portfolioOptions = <(String, String, IconData)>[
      if (SiteContent.portfolioUrl.isNotEmpty)
        ('Portfolio', SiteContent.portfolioUrl, Icons.public_rounded),
      if (activeResumeUrl.isNotEmpty)
        ('${role.label} Resume', activeResumeUrl, Icons.description_outlined),
    ];

    final socialOptions = <(String, String, IconData)>[
      if (SiteContent.githubUrl.isNotEmpty)
        ('GitHub', SiteContent.githubUrl, Icons.code_rounded),
      if (SiteContent.linkedinUrl.isNotEmpty)
        ('LinkedIn', SiteContent.linkedinUrl, Icons.work_outline_rounded),
      if (SiteContent.instagramUrl.isNotEmpty)
        ('Instagram', SiteContent.instagramUrl, Icons.photo_camera_outlined),
    ];

    final safePortfolioIdx = portfolioOptions.isEmpty
        ? 0
        : _portfolioIndex.clamp(0, portfolioOptions.length - 1);
    final safeSocialIdx = socialOptions.isEmpty
        ? 0
        : _socialIndex.clamp(0, socialOptions.length - 1);

    return PageScroll(
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final isMobile = w < 700;
          final sideBySide = w >= 760;

          final portfolioCard = _InteractiveQrCard(
            eyebrow: 'QR 01 / ${role.label.toUpperCase()} RESUME & SITE',
            title: 'Website & Resume',
            subtitle: 'Tap Portfolio or ${role.label} Resume below. Switching role updates the resume QR.',
            options: portfolioOptions,
            selectedIndex: safePortfolioIdx,
            onSelect: (i) => setState(() => _portfolioIndex = i),
            accent: accent,
            fallbackUrl: 'https://yourportfolio.com',
            onCopy: (label, url) => _copy(context, url, label),
            onOpen: _open,
          );

          final socialCard = _InteractiveQrCard(
            eyebrow: 'QR 02 / SOCIAL MEDIA',
            title: 'Social Profiles',
            subtitle: 'Select GitHub, LinkedIn, or Instagram to generate its QR code.',
            options: socialOptions,
            selectedIndex: safeSocialIdx,
            onSelect: (i) => setState(() => _socialIndex = i),
            accent: accent,
            fallbackUrl: 'https://github.com/yourname',
            onCopy: (label, url) => _copy(context, url, label),
            onOpen: _open,
          );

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
                      '05 / QUICK SHARE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Scan & connect',
                      style: TextStyle(
                        fontSize: isMobile ? 36 : 52,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.4,
                        height: 1.0,
                        color: p.text,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Switch roles to get the matching resume QR, or pick any social profile for a direct QR code.',
                      style: TextStyle(fontSize: 15.5, height: 1.6, color: p.secondary),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final r in PortfolioRole.values)
                          _OptionPill(
                            label: r.label,
                            icon: Icons.badge_outlined,
                            selected: r == role,
                            accent: roleThemes[r]!.accent,
                            onTap: () => context.go('/${r.slug}/share'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (sideBySide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: FadeSlideIn(delay: const Duration(milliseconds: 70), child: portfolioCard)),
                    const SizedBox(width: 24),
                    Expanded(child: FadeSlideIn(delay: const Duration(milliseconds: 140), child: socialCard)),
                  ],
                )
              else
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FadeSlideIn(delay: const Duration(milliseconds: 70), child: portfolioCard),
                    const SizedBox(height: 20),
                    FadeSlideIn(delay: const Duration(milliseconds: 140), child: socialCard),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

class _InteractiveQrCard extends StatelessWidget {
  const _InteractiveQrCard({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.options,
    required this.selectedIndex,
    required this.onSelect,
    required this.accent,
    required this.fallbackUrl,
    required this.onCopy,
    required this.onOpen,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final List<(String, String, IconData)> options;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final Color accent;
  final String fallbackUrl;
  final void Function(String label, String url) onCopy;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasOptions = options.isNotEmpty;
    final currentLabel = hasOptions ? options[selectedIndex].$1 : title;
    final currentUrl = hasOptions ? options[selectedIndex].$2 : fallbackUrl;
    final currentIcon = hasOptions ? options[selectedIndex].$3 : Icons.qr_code_2_rounded;

    return TiltCard(
      maxTilt: 5,
      borderRadius: 24,
      child: GlassPanel(
        padding: const EdgeInsets.all(24),
        accentGlow: accent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(currentIcon, size: 18, color: accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    eyebrow,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: p.text,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(fontSize: 14, height: 1.55, color: p.secondary),
            ),
            if (hasOptions) ...[
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (int i = 0; i < options.length; i++)
                    _OptionPill(
                      label: options[i].$1,
                      icon: options[i].$3,
                      selected: i == selectedIndex,
                      accent: accent,
                      onTap: () => onSelect(i),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 22),
            Center(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: accent.withValues(alpha: 0.6),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: isDark ? 0.28 : 0.18),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                      spreadRadius: -4,
                    ),
                  ],
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 210, maxHeight: 210),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.90, end: 1.0).animate(anim),
                          child: child,
                        ),
                      ),
                      child: QrImageView(
                        key: ValueKey('$currentLabel::$currentUrl'),
                        data: currentUrl,
                        version: QrVersions.auto,
                        gapless: true,
                        backgroundColor: Colors.white,
                        errorCorrectionLevel: QrErrorCorrectLevel.M,
                        eyeStyle: const QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: Color(0xFF0F172A),
                        ),
                        dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.black.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.glassBorder),
              ),
              child: Row(
                children: [
                  Text(
                    '$currentLabel: ',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      currentUrl,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: p.secondary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                AppPillButton(
                  label: 'Copy $currentLabel',
                  color: accent,
                  onTap: () => onCopy(currentLabel, currentUrl),
                ),
                AppPillButton(
                  label: 'Open $currentLabel ↗',
                  variant: AppButtonVariant.outline,
                  color: p.text,
                  onTap: () => onOpen(currentUrl),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionPill extends StatelessWidget {
  const _OptionPill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = selected ? AppColors.contrastOn(accent) : p.text;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? accent : p.glassFill,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? accent : p.glassBorder,
              width: 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
