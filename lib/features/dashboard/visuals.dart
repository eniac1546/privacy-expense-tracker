import 'dart:math' as math;
import 'package:flutter/material.dart';

const green = Color(0xff30ed82);
const muted = Color(0xffa4b7c0);
const ink = Color(0xff041016);
const panel = Color(0xff0d1e26);
const palette = [
  Color(0xff4ca3ff),
  Color(0xffcb8af1),
  Color(0xffffd450),
  green,
  Color(0xff8ad7df),
  Color(0xffff9863),
  Color(0xffafa9ff),
  Color(0xffb0bdca),
];

IconData symbol(String name) => switch (name) {
  'Groceries' => Icons.shopping_cart_outlined,
  'Transport' => Icons.directions_car_outlined,
  'Dining' => Icons.local_cafe_outlined,
  'Entertainment' => Icons.movie_outlined,
  'Shopping' => Icons.shopping_bag_outlined,
  'Health' => Icons.favorite_border,
  'Utilities' => Icons.bolt,
  _ => Icons.more_horiz,
};

Widget badge(IconData icon, [Color color = green]) => Container(
  padding: const EdgeInsets.all(10),
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(14),
    color: color.withValues(alpha: .14),
  ),
  child: Icon(icon, color: color, size: 22),
);

Widget card(Widget child, {bool hero = false}) => Container(
  width: double.infinity,
  margin: const EdgeInsets.only(bottom: 12),
  padding: const EdgeInsets.all(16),
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(22),
    border: Border.all(color: Colors.white.withValues(alpha: .055)),
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: hero
          ? const [Color(0xff123637), Color(0xff052225)]
          : const [Color(0xff10232b), Color(0xff09181f)],
    ),
  ),
  child: child,
);

class Ring extends CustomPainter {
  final List<double> parts;
  final List<Color> colors;
  Ring(this.parts, [this.colors = palette]);
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.shortestSide * .155;
    final rect = (Offset.zero & size).deflate(w / 2);
    final brush = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..color = Colors.white12;
    canvas.drawOval(rect, brush);
    double start = -math.pi / 2;
    for (int i = 0; i < parts.length; i++) {
      final sweep = parts[i] * 2 * math.pi;
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        brush..color = colors[i % colors.length],
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(Ring old) => true;
}

class Trend extends CustomPainter {
  final List<int> values;
  Trend(this.values);
  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final sum = values.fold(0, (a, b) => a + b);
    if (sum == 0) return;
    final path = Path()..moveTo(0, size.height);
    double x = 0, y = size.height;
    for (final v in values) {
      final nx = x + size.width / values.length;
      final ny = y - size.height * v / sum;
      path.cubicTo((x + nx) / 2, y, (x + nx) / 2, ny, nx, ny);
      x = nx;
      y = ny;
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = green,
    );
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x8830ed82), Color(0x0030ed82)],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(Trend old) => true;
}
