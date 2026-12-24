import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Interactive 3D perspective tilt card with pointer-reactive specular glare
/// and smooth hover lift. Safe against zero-size render boxes and respects
/// reduced-motion accessibility settings.
class TiltCard extends StatefulWidget {
  const TiltCard({
    super.key,
    required this.child,
    this.maxTilt = 6,
    this.borderRadius = 24,
    this.glare = true,
    this.lift = true,
  });

  final Widget child;
  final double maxTilt;
  final double borderRadius;
  final bool glare;
  final bool lift;

  @override
  State<TiltCard> createState() => _TiltCardState();
}

class _TiltCardState extends State<TiltCard> {
  Offset _o = Offset.zero;
  bool _hover = false;

  void _update(Offset local, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final nx = (((local.dx / size.width) - 0.5) * 2).clamp(-1.0, 1.0);
    final ny = (((local.dy / size.height) - 0.5) * 2).clamp(-1.0, 1.0);
    if ((_o.dx - nx).abs() < 0.01 && (_o.dy - ny).abs() < 0.01 && _hover) return;
    setState(() {
      _o = Offset(nx, ny);
      _hover = true;
    });
  }

  void _reset() {
    if (!_hover && _o == Offset.zero) return;
    setState(() {
      _o = Offset.zero;
      _hover = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      return widget.child;
    }

    final maxRad = widget.maxTilt * math.pi / 180;
    final liftY = (widget.lift && _hover) ? -4.0 : 0.0;
    final scale = (widget.lift && _hover) ? 1.012 : 1.0;

    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.0012)
      ..translateByDouble(0.0, liftY, 0.0, 1.0)
      ..scaleByDouble(scale, scale, 1.0, 1.0)
      ..rotateX(-_o.dy * maxRad)
      ..rotateY(_o.dx * maxRad);

    return MouseRegion(
      onHover: (e) {
        final box = context.findRenderObject() as RenderBox?;
        if (box != null && box.hasSize) _update(e.localPosition, box.size);
      },
      onExit: (_) => _reset(),
      child: Listener(
        onPointerDown: (e) {
          final box = context.findRenderObject() as RenderBox?;
          if (box != null && box.hasSize) _update(e.localPosition, box.size);
        },
        onPointerMove: (e) {
          final box = context.findRenderObject() as RenderBox?;
          if (box != null && box.hasSize) _update(e.localPosition, box.size);
        },
        onPointerUp: (_) => _reset(),
        onPointerCancel: (_) => _reset(),
        child: AnimatedContainer(
          duration: Duration(milliseconds: _hover ? 90 : 280),
          curve: Curves.easeOutCubic,
          transform: matrix,
          transformAlignment: Alignment.center,
          child: widget.glare
              ? Stack(
                  children: [
                    widget.child,
                    Positioned.fill(
                      child: IgnorePointer(
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: _hover ? 1.0 : 0.0,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(widget.borderRadius),
                              gradient: RadialGradient(
                                center: Alignment(_o.dx * 0.85, _o.dy * 0.85),
                                radius: 1.05,
                                colors: [
                                  Colors.white.withValues(alpha: 0.16),
                                  Colors.white.withValues(alpha: 0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : widget.child,
        ),
      ),
    );
  }
}
