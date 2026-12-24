import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../content/portfolio_content.dart';

/// Custom-painted modern 3D showcase artwork for each portfolio role.
/// Gives immediate visual impact even before custom hero photography is added.
class Role3DStage extends StatefulWidget {
  const Role3DStage({super.key, required this.role, this.compact = false});
  final PortfolioRole role;
  final bool compact;

  @override
  State<Role3DStage> createState() => _Role3DStageState();
}

class _Role3DStageState extends State<Role3DStage> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final t = roleThemes[widget.role]!;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [t.gradientStart, t.gradientEnd],
        ),
      ),
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final phase = reduce ? 0.0 : _ctrl.value * 2 * math.pi;
          return CustomPaint(
            painter: switch (widget.role) {
              PortfolioRole.flutter => _Flutter3DPainter(phase: phase, accent: t.accent),
              PortfolioRole.ece => _Ece3DPainter(phase: phase, accent: t.accent),
              PortfolioRole.threeD => _Design3DPainter(phase: phase, accent: t.accent),
            },
            child: const SizedBox.expand(),
          );
        },
      ),
    );
  }
}

class _Flutter3DPainter extends CustomPainter {
  const _Flutter3DPainter({required this.phase, required this.accent});
  final double phase;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.52;

    // Ambient radial glow behind the floating 3D stack.
    canvas.drawCircle(
      Offset(cx, cy),
      math.min(w, h) * 0.48,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accent.withValues(alpha: 0.42),
            accent.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: math.min(w, h) * 0.48)),
    );

    // Subtle concentric depth rings.
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = Colors.white.withValues(alpha: 0.10);
    for (int i = 1; i <= 4; i++) {
      final r = math.min(w, h) * (0.18 + i * 0.11);
      canvas.drawCircle(Offset(cx, cy), r, ringPaint);
    }

    // Three floating 3D glass UI planes with gentle vertical bobbing.
    final floatA = math.sin(phase) * 7;
    final floatB = math.sin(phase + 1.4) * 9;
    final floatC = math.sin(phase + 2.8) * 6;

    _drawIsoCard(
      canvas,
      center: Offset(cx - w * 0.11, cy + h * 0.10 + floatA),
      w: w * 0.46,
      h: h * 0.38,
      angle: -0.22,
      color: Colors.white.withValues(alpha: 0.10),
      borderColor: Colors.white.withValues(alpha: 0.25),
    );

    // Middle phone frame card.
    final midCenter = Offset(cx, cy - h * 0.01 + floatB);
    _drawIsoCard(
      canvas,
      center: midCenter,
      w: w * 0.44,
      h: h * 0.56,
      angle: -0.10,
      color: const Color(0xFF1F1414).withValues(alpha: 0.88),
      borderColor: Colors.white.withValues(alpha: 0.34),
      shadow: true,
    );

    // Mini UI widgets inside the middle 3D device plane.
    canvas.save();
    canvas.translate(midCenter.dx, midCenter.dy);
    canvas.rotate(-0.10);
    final pw = w * 0.44;
    final ph = h * 0.56;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(-pw * 0.38, -ph * 0.36, pw * 0.76, ph * 0.22), const Radius.circular(10)),
      Paint()
        ..shader = LinearGradient(
          colors: [accent, const Color(0xFFFFB199)],
        ).createShader(Rect.fromLTWH(-pw * 0.38, -ph * 0.36, pw * 0.76, ph * 0.22)),
    );
    for (int i = 0; i < 3; i++) {
      final y = -ph * 0.06 + i * (ph * 0.13);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(-pw * 0.38, y, pw * 0.76, ph * 0.09), const Radius.circular(7)),
        Paint()..color = Colors.white.withValues(alpha: i == 0 ? 0.22 : 0.12),
      );
      canvas.drawCircle(Offset(-pw * 0.28, y + ph * 0.045), 4, Paint()..color = accent.withValues(alpha: 0.9));
    }
    canvas.restore();

    // Top-right floating accent badge chip.
    _drawIsoCard(
      canvas,
      center: Offset(cx + w * 0.22, cy - h * 0.16 + floatC),
      w: w * 0.22,
      h: h * 0.14,
      angle: 0.12,
      color: accent.withValues(alpha: 0.92),
      borderColor: Colors.white.withValues(alpha: 0.5),
      shadow: true,
    );
  }

  void _drawIsoCard(
    Canvas canvas, {
    required Offset center,
    required double w,
    required double h,
    required double angle,
    required Color color,
    required Color borderColor,
    bool shadow = false,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    final rr = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: w, height: h),
      const Radius.circular(20),
    );
    if (shadow) {
      canvas.drawRRect(
        rr.shift(const Offset(0, 14)),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.36)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );
    }
    canvas.drawRRect(rr, Paint()..color = color);
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = borderColor,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _Flutter3DPainter old) => old.phase != phase || old.accent != accent;
}

class _Ece3DPainter extends CustomPainter {
  const _Ece3DPainter({required this.phase, required this.accent});
  final double phase;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.5;

    // Perspective grid floor.
    final gridPaint = Paint()
      ..color = accent.withValues(alpha: 0.14)
      ..strokeWidth = 1;
    final step = math.max(24.0, w / 14);
    for (double x = 0; x <= w; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), gridPaint);
    }
    for (double y = 0; y <= h; y += step) {
      canvas.drawLine(Offset(0, y), Offset(w, y), gridPaint);
    }

    // Glowing aura.
    canvas.drawCircle(
      Offset(cx, cy),
      math.min(w, h) * 0.44,
      Paint()
        ..shader = RadialGradient(
          colors: [accent.withValues(alpha: 0.36), accent.withValues(alpha: 0.0)],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: math.min(w, h) * 0.44)),
    );

    // Floating holographic chip card.
    final chipSize = math.min(w, h) * 0.40;
    final chipRect = Rect.fromCenter(center: Offset(cx, cy - 6 + math.sin(phase) * 5), width: chipSize, height: chipSize);
    final chipRR = RRect.fromRectAndRadius(chipRect, const Radius.circular(22));
    canvas.drawRRect(
      chipRR.shift(const Offset(0, 14)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.36)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.drawRRect(
      chipRR,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF15382E), Color(0xFF0B1F19)],
        ).createShader(chipRect),
    );
    canvas.drawRRect(
      chipRR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = accent.withValues(alpha: 0.65),
    );

    // Live animated waveform across the card.
    final wavePath = Path();
    const samples = 48;
    for (int i = 0; i <= samples; i++) {
      final t = i / samples;
      final x = w * 0.06 + t * w * 0.88;
      final envelope = math.sin(t * math.pi);
      final y = cy + math.sin(t * 14 - phase * 2) * (h * 0.16) * envelope + math.sin(t * 27 + phase) * (h * 0.04) * envelope;
      if (i == 0) {
        wavePath.moveTo(x, y);
      } else {
        wavePath.lineTo(x, y);
      }
    }
    canvas.drawPath(
      wavePath,
      Paint()
        ..color = accent.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawPath(
      wavePath,
      Paint()
        ..color = const Color(0xFFA7F3D0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    // Orbiting signal nodes.
    for (int i = 0; i < 4; i++) {
      final a = phase + i * math.pi / 2;
      final rx = w * 0.30;
      final ry = h * 0.24;
      final p = Offset(cx + math.cos(a) * rx, cy + math.sin(a) * ry);
      canvas.drawCircle(p, 5.5, Paint()..color = accent.withValues(alpha: 0.9));
      canvas.drawCircle(p, 11, Paint()..color = accent.withValues(alpha: 0.20));
    }
  }

  @override
  bool shouldRepaint(covariant _Ece3DPainter old) => old.phase != phase || old.accent != accent;
}

class _Design3DPainter extends CustomPainter {
  const _Design3DPainter({required this.phase, required this.accent});
  final double phase;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.52;
    final r = math.min(w, h) * 0.25;

    // Ambient studio lighting glow.
    canvas.drawCircle(
      Offset(cx, cy - r * 0.2),
      r * 2.1,
      Paint()
        ..shader = RadialGradient(
          colors: [accent.withValues(alpha: 0.42), accent.withValues(alpha: 0.0)],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy - r * 0.2), radius: r * 2.1)),
    );

    // Floating orbital rings.
    final orbitRect1 = Rect.fromCenter(center: Offset(cx, cy), width: r * 3.1, height: r * 1.15);
    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(-0.35 + math.sin(phase) * 0.08);
    canvas.translate(-cx, -cy);
    canvas.drawOval(
      orbitRect1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = Colors.white.withValues(alpha: 0.28),
    );
    final satAngle = phase * 1.2;
    final sx = cx + math.cos(satAngle) * (r * 1.55);
    final sy = cy + math.sin(satAngle) * (r * 0.575);
    canvas.drawCircle(Offset(sx, sy), 9, Paint()..color = const Color(0xFFF5D0FE));
    canvas.drawCircle(Offset(sx, sy), 18, Paint()..color = accent.withValues(alpha: 0.28));
    canvas.restore();

    // Central glossy 3D sphere with realistic rim lighting.
    final bob = math.sin(phase) * 7;
    final sc = Offset(cx, cy + bob);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + r * 1.28), width: r * 1.7, height: r * 0.34),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.34)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    final sphereRect = Rect.fromCircle(center: sc, radius: r);
    canvas.drawCircle(
      sc,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.42, -0.45),
          radius: 1.05,
          colors: [
            Colors.white.withValues(alpha: 0.95),
            const Color(0xFFD8B4FE),
            accent,
            const Color(0xFF3B0764),
          ],
          stops: const [0.0, 0.25, 0.62, 1.0],
        ).createShader(sphereRect),
    );

    // Second tilted halo ring in front.
    canvas.save();
    canvas.translate(cx, cy + bob);
    canvas.rotate(0.45 + math.cos(phase) * 0.06);
    canvas.drawArc(
      Rect.fromCenter(center: Offset.zero, width: r * 2.7, height: r * 0.85),
      0.0,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.55),
    );
    canvas.restore();

    // Secondary floating mini glass sphere.
    final miniCenter = Offset(cx - r * 1.25, cy - r * 0.65 - bob * 0.6);
    final mr = r * 0.28;
    canvas.drawCircle(
      miniCenter,
      mr,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [Colors.white, accent.withValues(alpha: 0.7), const Color(0xFF2E1065)],
        ).createShader(Rect.fromCircle(center: miniCenter, radius: mr)),
    );
  }

  @override
  bool shouldRepaint(covariant _Design3DPainter old) => old.phase != phase || old.accent != accent;
}
