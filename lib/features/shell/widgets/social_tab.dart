import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../content/portfolio_content.dart';

/// Clickable social links row inside the top floating bezel pill.
/// Responsive down to 320px with zero horizontal overflow.
class SocialLinks extends StatelessWidget {
  const SocialLinks({
    super.key,
    required this.mobile,
    required this.tabWidth,
    required this.tabHeight,
  });

  final bool mobile;
  final double tabWidth;
  final double tabHeight;

  @override
  Widget build(BuildContext context) {
    final links = <(String, String)>[
      ('GITHUB', SiteContent.githubUrl),
      ('LINKEDIN', SiteContent.linkedinUrl),
      ('INSTAGRAM', SiteContent.instagramUrl),
    ].where((e) => e.$2.isNotEmpty).toList();

    final fontSize = mobile ? 9.5 : 10.5;
    return SizedBox(
      width: tabWidth,
      height: tabHeight,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: mobile ? 10 : 18),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < links.length; i++) ...[
                _SocialLink(label: links[i].$1, url: links[i].$2, fontSize: fontSize),
                if (i != links.length - 1) SizedBox(width: mobile ? 14 : 26),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SocialLink extends StatefulWidget {
  const _SocialLink({required this.label, required this.url, required this.fontSize});
  final String label;
  final String url;
  final double fontSize;

  @override
  State<_SocialLink> createState() => _SocialLinkState();
}

class _SocialLinkState extends State<_SocialLink> {
  bool _hover = false;

  Future<void> _open() async {
    final uri = Uri.tryParse(widget.url);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication, webOnlyWindowName: '_blank');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final color = _hover ? const Color(0xFFFF8A65) : Colors.white;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _open,
        child: FocusableActionDetector(
          onShowHoverHighlight: (v) => setState(() => _hover = v),
          onShowFocusHighlight: (v) => setState(() => _hover = v),
          mouseCursor: SystemMouseCursors.click,
          child: Semantics(
            link: true,
            label: widget.label,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 160),
                style: TextStyle(
                  color: color,
                  fontSize: widget.fontSize,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
                child: Text(widget.label, maxLines: 1, softWrap: false),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
