import 'package:flutter/gestures.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_palette.dart';
import '../../../routing/app_router.dart';
import '../../../core/widgets/glass.dart';

class DesktopNavPill extends StatefulWidget {
  const DesktopNavPill({super.key, required this.active, required this.onSelect, required this.accent});
  final ShellSection active;
  final ValueChanged<ShellSection> onSelect;
  final Color accent;
  @override
  State<DesktopNavPill> createState() => _DesktopNavPillState();
}

class _DesktopNavPillState extends State<DesktopNavPill> {
  DateTime _lastStep = DateTime.fromMillisecondsSinceEpoch(0);
  final ScrollController _scroll = ScrollController();
  final FocusNode _focus = FocusNode(debugLabel: 'nav-pill');
  static const _items = ShellSection.values;

  bool _debounced() {
    final now = DateTime.now();
    if (now.difference(_lastStep).inMilliseconds < 400) return true;
    _lastStep = now;
    return false;
  }

  void _step(int delta) {
    if (_debounced()) return;
    final idx = _items.indexOf(widget.active);
    final next = idx + delta;
    if (next < 0 || next >= _items.length) return; // no wrap
    widget.onSelect(_items[next]);
  }

  void _onScroll(PointerSignalEvent e) {
    if (e is! PointerScrollEvent) return;
    if (e.scrollDelta.dy.abs() < 0.01) return;
    _step(e.scrollDelta.dy > 0 ? 1 : -1);
  }

  double _dragAccum = 0;
  void _onDragUpdate(DragUpdateDetails d) {
    _dragAccum += d.delta.dy;
    if (_dragAccum.abs() > 18) {
      _step(_dragAccum > 0 ? -1 : 1); // drag down = previous
      _dragAccum = 0;
    }
  }
  void _onDragEnd(DragEndDetails _) { _dragAccum = 0; }

  @override
  void didUpdateWidget(covariant DesktopNavPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      // keep active in view
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scroll.hasClients) return;
        final idx = _items.indexOf(widget.active);
        final target = (idx * 60.0) - 60.0;
        _scroll.animateTo(target.clamp(0.0, _scroll.position.maxScrollExtent), duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
      });
    }
  }

  @override
  void dispose() { _scroll.dispose(); _focus.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      focusNode: _focus,
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowDown): _NavIntent(1),
        SingleActivator(LogicalKeyboardKey.arrowUp): _NavIntent(-1),
      },
      actions: {
        _NavIntent: CallbackAction<_NavIntent>(onInvoke: (i) { _step(i.delta); return null; }),
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Listener(
          onPointerSignal: _onScroll,
          child: GestureDetector(
            onVerticalDragUpdate: _onDragUpdate,
            onVerticalDragEnd: _onDragEnd,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: GlassPanel(
                  radius: 30,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
                  child: SizedBox(
                width: 60,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 320),
                  child: SingleChildScrollView(
                    controller: _scroll,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final s in _items)
                          _Item(
                            section: s,
                            active: widget.active == s,
                            accent: widget.accent,
                            onTap: () { if (!_debounced()) widget.onSelect(s); },
                          ),
                      ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavIntent extends Intent { const _NavIntent(this.delta); final int delta; }

class _Item extends StatelessWidget {
  const _Item({required this.section, required this.active, required this.onTap, required this.accent});
  final ShellSection section; final bool active; final VoidCallback onTap; final Color accent;

  IconData get _icon => switch (section) {
    ShellSection.home => Icons.home_outlined,
    ShellSection.about => Icons.person_outline,
    ShellSection.skills => Icons.auto_awesome_outlined,
    ShellSection.projects => Icons.folder_outlined,
    ShellSection.work => Icons.work_outline,
    ShellSection.certs => Icons.workspace_premium_outlined,
    ShellSection.connect => Icons.mail_outline,
    ShellSection.share => Icons.qr_code_2_outlined,
  };
  String get _label => switch (section) {
    ShellSection.home => 'Home',
    ShellSection.about => 'About',
    ShellSection.skills => 'Skills',
    ShellSection.projects => 'Projects',
    ShellSection.work => 'Work',
    ShellSection.certs => 'Certs',
    ShellSection.connect => 'Connect',
    ShellSection.share => 'QR',
  };

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = active ? Colors.white : p.navInactiveFg;
    return Semantics(
      button: true, selected: active, label: _label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 60, height: 60,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              width: 48, height: 34,
              decoration: BoxDecoration(color: active ? accent : Colors.transparent, shape: BoxShape.circle),
              child: Icon(_icon, size: 20, color: fg),
            ),
            const SizedBox(height: 4),
            Text(_label, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: p.navInactiveFg, height: 1)),
          ]),
        ),
      ),
    );
  }
}
