import 'package:flutter/material.dart';

/// Gives every routed screen its own independent scrollable viewport with
/// consistent horizontal centering and max width.
///
/// Keeping [SingleChildScrollView] inside each screen (instead of wrapping
/// GoRouter's [ShellRoute] Navigator) prevents bounded-height RenderFlex
/// overflows, hit-test assertions, and mouse_tracker errors on route switches.
class PageScroll extends StatelessWidget {
  const PageScroll({
    super.key,
    required this.child,
    this.maxWidth = 1200,
    this.padding = const EdgeInsets.only(right: 4, bottom: 24),
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      primary: false,
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: padding,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}
