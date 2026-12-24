import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../content/portfolio_content.dart';
import '../../../core/theme/app_colors.dart';

class ProjectVisual extends StatelessWidget {
  const ProjectVisual({super.key, required this.kind});
  final ProjectVisualKind kind;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: switch (kind) {
          ProjectVisualKind.pocketPlanner => _Planner(),
          ProjectVisualKind.signalBench => _Signal(),
          ProjectVisualKind.orbitalStudy => _Orbital(),
        },
        child: const SizedBox.expand(),
      );
}

class _Planner extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFC23B22), Color(0xFF231110)],
        ).createShader(rect),
    );

    final c = Offset(size.width * 0.72, size.height * 0.44);
    canvas.drawCircle(
      c,
      size.width * 0.45,
      Paint()
        ..shader = RadialGradient(
          colors: [AppColors.flutterAccent.withValues(alpha: 0.38), Colors.transparent],
        ).createShader(Rect.fromCircle(center: c, radius: size.width * 0.45)),
    );

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFF6DCD4).withValues(alpha: 0.16)
      ..strokeWidth = 1;
    for (double r = 20; r < size.width * 0.9; r += 24) {
      canvas.drawCircle(c, r, ring);
    }

    canvas.save();
    final phoneW = size.width * 0.56;
    final phoneH = size.height * 1.04;
    canvas.translate(size.width * 0.54, size.height * 0.62);
    canvas.rotate(12 * math.pi / 180);
    final pr = Rect.fromCenter(center: Offset.zero, width: phoneW, height: phoneH);
    final rr = RRect.fromRectAndRadius(pr, const Radius.circular(24));

    // 3D floating phone shadow.
    canvas.drawRRect(
      rr.shift(const Offset(-8, 16)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.42)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.drawRRect(rr, Paint()..color = const Color(0xFFF7F4EE));
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = Colors.white.withValues(alpha: 0.65),
    );

    canvas.save();
    canvas.clipRRect(rr);
    canvas.drawRect(Rect.fromLTWH(pr.left, pr.top, phoneW, phoneH * 0.16), Paint()..color = const Color(0xFF211C1B));
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(pr.left + phoneW * 0.12, pr.top + phoneH * 0.07, phoneW * 0.34, 6), const Radius.circular(3)),
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );
    final cardTop = pr.top + phoneH * 0.24;
    final pad = phoneW * 0.1;
    final cardRect = Rect.fromLTWH(pr.left + pad, cardTop, phoneW - pad * 2, phoneH * 0.17);
    canvas.drawRRect(
      RRect.fromRectAndRadius(cardRect, const Radius.circular(12)),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFF7A50), Color(0xFFFFAB91)],
        ).createShader(cardRect),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(pr.left + pad + 12, cardTop + 12, phoneW * 0.35, 5), const Radius.circular(2)),
      Paint()..color = Colors.white.withValues(alpha: 0.92),
    );
    double rowY = cardTop + phoneH * 0.21;
    for (int i = 0; i < 3; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(pr.left + pad, rowY, phoneW - pad * 2, phoneH * 0.11), const Radius.circular(9)),
        Paint()..color = const Color(0xFFEAE3D8),
      );
      rowY += phoneH * 0.135;
    }
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Signal extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B6B51), Color(0xFF0A1D18)],
        ).createShader(rect),
    );
    final grid = Paint()
      ..color = AppColors.eceAccent.withValues(alpha: 0.10)
      ..strokeWidth = 1;
    for (double x = 0; x <= size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y <= size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    const pts = [
      Offset(0, 134),
      Offset(28, 134),
      Offset(48, 86),
      Offset(82, 205),
      Offset(119, 57),
      Offset(156, 165),
      Offset(176, 134),
      Offset(221, 134),
      Offset(241, 86),
      Offset(275, 205),
      Offset(312, 57),
      Offset(349, 165),
      Offset(369, 134),
      Offset(402, 134),
    ];
    final path = Path();
    for (int i = 0; i < pts.length; i++) {
      final p = Offset(pts[i].dx / 402 * size.width, pts[i].dy / 247 * size.height);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.signalLine.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFA7F3D0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Orbital extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6B48B8), Color(0xFF1A122B)],
        ).createShader(rect),
    );

    final center = Offset(size.width * 0.5, size.height * 0.52);
    canvas.drawCircle(
      center,
      size.width * 0.44,
      Paint()
        ..shader = RadialGradient(
          colors: [AppColors.threeDAccent.withValues(alpha: 0.35), Colors.transparent],
        ).createShader(Rect.fromCircle(center: center, radius: size.width * 0.44)),
    );

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white.withValues(alpha: 0.10)
      ..strokeWidth = 1;
    for (double r = 24; r < size.width * 0.6; r += 26) {
      canvas.drawCircle(center, r, ring);
    }

    final headW = size.width * 0.42;
    final headH = size.height * 0.50;
    final headRect = Rect.fromCenter(center: Offset(size.width * 0.5, size.height * 0.50), width: headW, height: headH);
    final head = RRect.fromRectAndRadius(headRect, Radius.circular(headW * 0.24));

    // Soft drop shadow beneath floating 3D object.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(size.width * 0.5, headRect.bottom + headH * 0.24), width: headW * 0.9, height: headH * 0.16),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.36)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    canvas.drawRRect(
      head,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFDCD6EC), Color(0xFF9F96B8)],
        ).createShader(headRect),
    );
    final visor = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(headRect.center.dx, headRect.center.dy - headH * 0.05), width: headW * 0.64, height: headH * 0.18),
      const Radius.circular(10),
    );
    canvas.drawRRect(visor, Paint()..color = const Color(0xFF211B2E));
    for (final dx in [-1.0, 1.0]) {
      final eyeCenter = Offset(headRect.center.dx + dx * headW * 0.13, headRect.center.dy - headH * 0.05);
      canvas.drawCircle(eyeCenter, headW * 0.045, Paint()..color = const Color(0xFF6EE7B7).withValues(alpha: 0.35));
      canvas.drawCircle(eyeCenter, headW * 0.032, Paint()..color = const Color(0xFFA7F3D0));
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(headRect.right - headW * 0.16, headRect.top + headH * 0.24, headW * 0.12, headH * 0.42), const Radius.circular(6)),
      Paint()..color = AppColors.flutterAccent,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(headRect.center.dx, headRect.bottom + headH * 0.12), width: headW * 0.34, height: headH * 0.15), const Radius.circular(6)),
      Paint()..color = const Color(0xFFD8D4E6),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
