import 'package:flutter/material.dart';
class FourPointStar extends StatelessWidget {
  const FourPointStar({super.key, required this.size, required this.color});
  final double size; final Color color;
  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size, child: CustomPaint(painter: _P(color)));
}
class _P extends CustomPainter {
  _P(this.color); final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color..style = PaintingStyle.fill;
    final cx = size.width / 2; final cy = size.height / 2; final ox = size.width / 2; final oy = size.height / 2; final i = size.width * 0.18;
    final path = Path()..moveTo(cx, cy - oy)
      ..quadraticBezierTo(cx + i, cy - i, cx + ox, cy)
      ..quadraticBezierTo(cx + i, cy + i, cx, cy + oy)
      ..quadraticBezierTo(cx - i, cy + i, cx - ox, cy)
      ..quadraticBezierTo(cx - i, cy - i, cx, cy - oy)..close();
    canvas.drawPath(path, p);
  }
  @override
  bool shouldRepaint(covariant _P old) => old.color != color;
}
