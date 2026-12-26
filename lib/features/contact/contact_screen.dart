import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import '../../content/portfolio_content.dart';
import '../../core/storage/app_storage.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/glass.dart';
import '../../core/widgets/page_scroll.dart';
import '../../core/widgets/tilt_card.dart';
import '../../routing/app_router.dart';

const _apiUrl = String.fromEnvironment('API_URL', defaultValue: 'https://vineetportfolio.onrender.com');

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});
  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _reason = TextEditingController();
  final _message = TextEditingController();
  final _honeypot = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final d = AppStorage.readDraft();
    _name.text = d['name'] ?? '';
    _email.text = d['email'] ?? '';
    _reason.text = d['reason'] ?? '';
    _message.text = d['message'] ?? '';
    for (final c in [_name, _email, _reason, _message]) {
      c.addListener(_save);
    }
  }

  void _save() => AppStorage.saveDraft({
        'name': _name.text,
        'email': _email.text,
        'reason': _reason.text,
        'message': _message.text,
      });

  @override
  void dispose() {
    for (final c in [_name, _email, _reason, _message, _honeypot]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit(PortfolioRole role) async {
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _sending = true);
    _save();
    try {
      final res = await http
          .post(
            Uri.parse('$_apiUrl/queries'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': _name.text.trim(),
              'email': _email.text.trim(),
              'reason': _reason.text.trim(),
              'message': _message.text.trim(),
              'role': role.slug,
              'website': _honeypot.text,
            }),
          )
          .timeout(const Duration(seconds: 90));

      if (res.statusCode >= 200 && res.statusCode < 300) {
        await AppStorage.clearDraft();
        if (!mounted) return;
        context.go('/${role.slug}/contact/sent');
        return;
      }
      String msg = 'Something went wrong. Please try again.';
      try {
        final b = jsonDecode(res.body);
        if (b is Map && b['detail'] is String) msg = b['detail'] as String;
      } catch (_) {}
      if (mounted) setState(() => _error = msg);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not reach the server right now. Your draft is saved — please retry.');
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = roleFromState(GoRouterState.of(context));
    final accent = roleThemes[role]!.accent;

    return PageScroll(
      child: LayoutBuilder(
        builder: (context, c) {
        final w = c.maxWidth;
        final isMobile = w < 640;
        final isTablet = w >= 640 && w < 940;
        final gap = isMobile ? AppSpacing.gapMobile : AppSpacing.gap + 4;

        final panel = _Panel(
          isMobile: isMobile,
          role: role,
          title: 'Let’s connect',
          body: 'Have a project, an opportunity, or something you’d like to ask? Tell me a little about it.',
          icon: Icons.mail_outline_rounded,
        );

        final twoColFields = w >= 760;

        final form = GlassPanel(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Send a connection request',
                  style: TextStyle(
                    fontSize: isMobile ? 20 : 24,
                    fontWeight: FontWeight.w800,
                    color: context.palette.text,
                  ),
                ),
                const SizedBox(height: 18),
                // Honeypot field kept safely out of layout & focus traversal.
                Offstage(
                  offstage: true,
                  child: ExcludeFocus(
                    child: IgnorePointer(
                      child: TextFormField(
                        controller: _honeypot,
                        decoration: const InputDecoration(labelText: 'Website'),
                      ),
                    ),
                  ),
                ),
                if (!twoColFields) ...[
                  _Field(label: 'Your name', hint: 'e.g. Alex Chen', controller: _name, validator: _req(80, 'name')),
                  const SizedBox(height: 14),
                  _Field(
                    label: 'Email address',
                    hint: 'you@example.com',
                    controller: _email,
                    validator: _emailV,
                    keyboardType: TextInputType.emailAddress,
                  ),
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _Field(label: 'Your name', hint: 'e.g. Alex Chen', controller: _name, validator: _req(80, 'name')),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _Field(
                          label: 'Email address',
                          hint: 'you@example.com',
                          controller: _email,
                          validator: _emailV,
                          keyboardType: TextInputType.emailAddress,
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 14),
                _Field(
                  label: 'Reason for reaching out',
                  hint: 'e.g. Project collaboration',
                  controller: _reason,
                  validator: _req(120, 'reason'),
                ),
                const SizedBox(height: 14),
                _Field(
                  label: 'Message',
                  hint: 'Tell me what you have in mind…',
                  controller: _message,
                  validator: _req(2000, 'message'),
                  maxLines: isMobile ? 4 : 6,
                  minHeight: isMobile ? 78 : 112,
                ),
                const SizedBox(height: 18),
                if (_error != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBEAEA),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5A4A4)),
                    ),
                    child: Text(
                      _error!,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF8A1F1F), height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                AppPillButton(
                  label: _sending ? 'Sending…' : 'Send request ↗',
                  color: accent,
                  onTap: _sending ? null : () => _submit(role),
                ),
                const SizedBox(height: 14),
                Text(
                  'Your message goes directly to me.',
                  style: TextStyle(fontSize: 12, color: context.palette.secondary),
                ),
              ],
            ),
          ),
        );

        if (isMobile) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [panel, SizedBox(height: gap), form],
          );
        }
        final panelW = isTablet ? 230.0 : 330.0;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: panelW, child: panel),
            SizedBox(width: gap),
            Expanded(child: form),
          ],
        );
      },
    ));
  }

  static String? Function(String?) _req(int max, String name) => (v) {
        final s = (v ?? '').trim();
        if (s.isEmpty) return 'Please enter your $name.';
        if (s.length > max) return 'Must be $max characters or fewer.';
        return null;
      };

  static String? _emailV(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Please enter your email address.';
    if (s.length > 254 || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.isMobile,
    required this.role,
    required this.title,
    required this.body,
    required this.icon,
  });

  final bool isMobile;
  final PortfolioRole role;
  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final t = roleThemes[role]!;
    return TiltCard(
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
              color: t.accent.withValues(alpha: 0.28),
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
              title,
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
              body,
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
                    color: Colors.white.withValues(alpha: 0.12),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                    boxShadow: [
                      BoxShadow(
                        color: t.accent.withValues(alpha: 0.35),
                        blurRadius: 24,
                      ),
                    ],
                  ),
                  child: Icon(icon, size: 38, color: Colors.white),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.hint,
    required this.controller,
    required this.validator,
    this.maxLines = 1,
    this.minHeight,
    this.keyboardType,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final String? Function(String?) validator;
  final int maxLines;
  final double? minHeight;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: context.palette.text),
        ),
        const SizedBox(height: 7),
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight ?? 0),
          child: TextFormField(
            controller: controller,
            validator: validator,
            maxLines: maxLines,
            keyboardType: keyboardType,
            style: TextStyle(fontSize: 14, color: isDark ? AppColors.darkText : AppColors.lightText),
            decoration: InputDecoration(hintText: hint),
          ),
        ),
      ],
    );
  }
}
