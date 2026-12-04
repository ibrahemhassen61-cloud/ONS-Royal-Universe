import 'package:flutter/material.dart';

/// Original vector dragon ornament, drawn locally with Flutter Canvas.
/// No external artwork, image licensing, or network dependency.
class OnsDragonEmblem extends StatelessWidget {
  final Color color;
  final double size;
  const OnsDragonEmblem({super.key, required this.color, this.size = 76});

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _DragonPainter(color),
  );
}

class _DragonPainter extends CustomPainter {
  final Color color;
  const _DragonPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    final glow = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;
    final outline = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final gold = Paint()
      ..color = const Color(0xFFFFDB83)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    // Serpentine dragon neck and jaw.
    final dragon = Path()
      ..moveTo(18, 91)
      ..cubicTo(44, 88, 61, 77, 51, 60)
      ..cubicTo(44, 48, 46, 35, 62, 26)
      ..lineTo(75, 20)
      ..lineTo(94, 28)
      ..lineTo(83, 35)
      ..lineTo(92, 40)
      ..lineTo(75, 44)
      ..cubicTo(67, 49, 64, 55, 66, 62);
    canvas.drawPath(dragon, glow);
    canvas.drawPath(dragon, outline);
    // Crown-like horns and back spines.
    final horns = Path()
      ..moveTo(59, 28)..lineTo(53, 7)..lineTo(70, 21)
      ..moveTo(70, 21)..lineTo(82, 5)..lineTo(79, 25)
      ..moveTo(48, 48)..lineTo(32, 34)..lineTo(43, 58)
      ..moveTo(52, 62)..lineTo(31, 53)..lineTo(51, 70);
    canvas.drawPath(horns, gold);
    // Dragon wing.
    final wing = Path()
      ..moveTo(48, 71)
      ..quadraticBezierTo(22, 52, 7, 23)
      ..quadraticBezierTo(24, 30, 31, 38)
      ..lineTo(30, 15)
      ..quadraticBezierTo(46, 30, 55, 54);
    canvas.drawPath(wing, glow);
    canvas.drawPath(wing, outline);
    canvas.drawPath(Path()
      ..moveTo(48, 71)..lineTo(18, 29)
      ..moveTo(48, 71)..lineTo(31, 38), gold);
    // Eye.
    canvas.drawCircle(const Offset(77, 29), 2.4,
      Paint()..color = const Color(0xFFFFE2A0));
    // Tail curl.
    canvas.drawPath(Path()
      ..moveTo(18, 91)
      ..cubicTo(4, 85, 4, 69, 18, 68)
      ..quadraticBezierTo(29, 69, 23, 79), outline);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DragonPainter oldDelegate) =>
      oldDelegate.color != color;
}
