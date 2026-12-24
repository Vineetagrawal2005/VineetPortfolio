import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../routing/app_router.dart';

class AppNavBar extends StatefulWidget {
  const AppNavBar({
    super.key,
    required this.active,
    required this.onSelect,
    required this.accent,
    required this.axis,
  });

  final ShellSection active;
  final ValueChanged<ShellSection> onSelect;
  final Color accent;
  final Axis axis;

  @override
  State<AppNavBar> createState() => _AppNavBarState();
}

class _AppNavBarState extends State<AppNavBar> {
  DateTime _lastStep = DateTime.fromMillisecondsSinceEpoch(0);
  final ScrollController _scroll = ScrollController();
  final FocusNode _focus = FocusNode(debugLabel: 'nav');
  static const _items = ShellSection.values;
  late final Map<ShellSection, GlobalKey> _keys = {
    for (final s in _items) s: GlobalKey(),
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureActiveVisible());
  }

  @override
  void didUpdateWidget(covariant AppNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ensureActiveVisible());
    }
  }

  void _ensureActiveVisible() {
    final ctx = _keys[widget.active]?.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      alignment: 0.5,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  bool _debounced() {
    final now = DateTime.now();
    if (now.difference(_lastStep).inMilliseconds < 320) return true;
    _lastStep = now;
    return false;
  }

  void _step(int delta) {
    if (_debounced()) return;
    final idx = _items.indexOf(widget.active);
    final next = idx + delta;
    if (next < 0 || next >= _items.length) return;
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
      _step(_dragAccum > 0 ? -1 : 1);
      _dragAccum = 0;
    }
  }

  void _onDragEnd(DragEndDetails _) => _dragAccum = 0;

  @override
  void dispose() {
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isVertical = widget.axis == Axis.vertical;
    final children = [
      for (final s in _items)
        KeyedSubtree(
          key: _keys[s],
          child: _NavItem(
            section: s,
            active: widget.active == s,
            accent: widget.accent,
            onTap: () {
              if (!_debounced()) widget.onSelect(s);
            },
            vertical: isVertical,
          ),
        ),
    ];

    final content = Container(
      padding: EdgeInsets.symmetric(horizontal: isVertical ? 6 : 8, vertical: isVertical ? 8 : 6),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: p.glassBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withValues(alpha: 0.35) : Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
            spreadRadius: -4,
          ),
        ],
      ),
      child: isVertical
          ? SingleChildScrollView(
              controller: _scroll,
              child: Column(mainAxisSize: MainAxisSize.min, children: children),
            )
          : SingleChildScrollView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              child: Row(mainAxisSize: MainAxisSize.min, children: children),
            ),
    );

    final blurred = ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: content,
      ),
    );

    if (!isVertical) return blurred;

    return FocusableActionDetector(
      focusNode: _focus,
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowDown): _NavIntent(1),
        SingleActivator(LogicalKeyboardKey.arrowUp): _NavIntent(-1),
      },
      actions: {
        _NavIntent: CallbackAction<_NavIntent>(onInvoke: (i) {
          _step(i.delta);
          return null;
        }),
      },
      child: Listener(
        onPointerSignal: _onScroll,
        child: GestureDetector(
          onVerticalDragUpdate: _onDragUpdate,
          onVerticalDragEnd: _onDragEnd,
          child: blurred,
        ),
      ),
    );
  }
}

class _NavIntent extends Intent {
  const _NavIntent(this.delta);
  final int delta;
}

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.section,
    required this.active,
    required this.onTap,
    required this.accent,
    required this.vertical,
  });

  final ShellSection section;
  final bool active;
  final VoidCallback onTap;
  final Color accent;
  final bool vertical;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _hover = false;

  IconData get _icon => switch (widget.section) {
        ShellSection.home => Icons.home_outlined,
        ShellSection.about => Icons.person_outline,
        ShellSection.skills => Icons.auto_awesome_outlined,
        ShellSection.projects => Icons.folder_outlined,
        ShellSection.work => Icons.work_outline,
        ShellSection.certs => Icons.workspace_premium_outlined,
        ShellSection.connect => Icons.mail_outline,
        ShellSection.share => Icons.qr_code_2_outlined,
      };

  IconData get _activeIcon => switch (widget.section) {
        ShellSection.home => Icons.home_rounded,
        ShellSection.about => Icons.person_rounded,
        ShellSection.skills => Icons.auto_awesome_rounded,
        ShellSection.projects => Icons.folder_rounded,
        ShellSection.work => Icons.work_rounded,
        ShellSection.certs => Icons.workspace_premium_rounded,
        ShellSection.connect => Icons.mail_rounded,
        ShellSection.share => Icons.qr_code_2_rounded,
      };

  String get _label => switch (widget.section) {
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
    final activeFg = AppColors.contrastOn(widget.accent);
    final fg = widget.active ? activeFg : p.navInactiveFg;

    return Semantics(
      button: true,
      selected: widget.active,
      label: _label,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        cursor: SystemMouseCursors.click,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: widget.vertical ? 3 : 4, vertical: 3),
            child: SizedBox(
              width: widget.vertical ? 54 : 50,
              height: widget.vertical ? 54 : 48,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: widget.vertical ? 40 : 36,
                    height: widget.vertical ? 32 : 28,
                    decoration: BoxDecoration(
                      color: widget.active
                          ? widget.accent
                          : (_hover ? p.text.withValues(alpha: 0.08) : Colors.transparent),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: widget.active
                          ? [
                              BoxShadow(
                                color: widget.accent.withValues(alpha: 0.45),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Icon(widget.active ? _activeIcon : _icon, size: 18, color: fg),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: widget.active ? FontWeight.w700 : FontWeight.w600,
                      color: widget.active ? p.text : p.secondary,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
