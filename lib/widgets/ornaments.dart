/// Islamic geometric ornaments, all drawn in code so they stay sharp at any
/// size and need no image files.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// An eight-pointed star (Rub el Hizb): two squares, one turned 45°.
Path eightPointStarPath(Offset center, double radius) {
  Path square(double turn) {
    final path = Path();
    for (var i = 0; i < 4; i++) {
      final a = turn + i * math.pi / 2;
      final p = center + Offset(math.cos(a), math.sin(a)) * radius;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  return Path.combine(PathOperation.union, square(0), square(math.pi / 4));
}

/// A number (or anything) inside an eight-pointed star.
class EightPointStar extends StatelessWidget {
  const EightPointStar({
    super.key,
    required this.child,
    this.size = 44,
    this.color = AppColors.gold,
    this.fill = AppColors.cream,
  });

  final Widget child;
  final double size;
  final Color color;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _StarPainter(color: color, fill: fill),
        child: Center(child: child),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  _StarPainter({required this.color, required this.fill});

  final Color color;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    if (r <= 1) return;
    final c = size.center(Offset.zero);
    final star = eightPointStarPath(c, r * 0.98);
    canvas.drawPath(star, Paint()..color = fill);
    canvas.drawPath(
      star,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, r * 0.08),
    );
    canvas.drawCircle(
      c,
      r * 0.62,
      Paint()
        ..color = color.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.6, r * 0.04),
    );
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.color != color || old.fill != fill;
}

/// A horizontal strip of repeating stars and diamonds between gold rules,
/// used under headers.
class GeometricBand extends StatelessWidget {
  const GeometricBand({
    super.key,
    this.height = 22,
    this.color = AppColors.gold,
  });

  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _BandPainter(color)),
    );
  }
}

class _BandPainter extends CustomPainter {
  _BandPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    if (h <= 2 || size.width <= 2) return;
    final line = Paint()
      ..color = color
      ..strokeWidth = math.max(1, h * 0.05);
    canvas.drawLine(Offset(0, h * 0.06), Offset(size.width, h * 0.06), line);
    canvas.drawLine(Offset(0, h * 0.94), Offset(size.width, h * 0.94), line);

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.8, h * 0.05);
    final fill = Paint()..color = color;
    final tile = h * 1.4;
    final count = (size.width / tile).ceil() + 1;
    final offsetX = (size.width - (count - 1) * tile) / 2;
    for (var i = 0; i < count; i++) {
      final c = Offset(offsetX + i * tile, h / 2);
      canvas.drawPath(eightPointStarPath(c, h * 0.32), stroke);
      canvas.drawCircle(c, h * 0.07, fill);
      final d = c + Offset(tile / 2, 0);
      final s = h * 0.12;
      canvas.drawPath(
        Path()
          ..moveTo(d.dx, d.dy - s)
          ..lineTo(d.dx + s, d.dy)
          ..lineTo(d.dx, d.dy + s)
          ..lineTo(d.dx - s, d.dy)
          ..close(),
        fill,
      );
    }
  }

  @override
  bool shouldRepaint(_BandPainter old) => old.color != color;
}

/// A faint tiled star-and-cross pattern behind [child].
class PatternBackground extends StatelessWidget {
  const PatternBackground({
    super.key,
    required this.child,
    this.color = AppColors.green,
    this.opacity = 0.06,
    this.background = AppColors.cream,
  });

  final Widget child;
  final Color color;
  final double opacity;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PatternPainter(color.withValues(alpha: opacity), background),
      child: child,
    );
  }
}

class _PatternPainter extends CustomPainter {
  _PatternPainter(this.color, this.background);

  final Color color;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    if (size.isEmpty) return;
    const cell = 56.0;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var y = 0.0; y <= size.height + cell; y += cell) {
      for (var x = 0.0; x <= size.width + cell; x += cell) {
        final c = Offset(x, y);
        canvas.drawPath(eightPointStarPath(c, cell * 0.36), stroke);
        // A small turned square at the middle of each cell ties the stars into
        // the familiar star-and-cross lattice.
        final m = c + const Offset(cell / 2, cell / 2);
        const s = cell * 0.16;
        canvas.drawPath(
          Path()
            ..moveTo(m.dx, m.dy - s)
            ..lineTo(m.dx + s, m.dy)
            ..lineTo(m.dx, m.dy + s)
            ..lineTo(m.dx - s, m.dy)
            ..close(),
          stroke,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PatternPainter old) => old.color != color || old.background != background;
}

/// Arch shape (a rectangle with a pointed top), as in a mihrab.
Path archPath(Size size) {
  final w = size.width, h = size.height;
  final shoulder = math.min(h * 0.42, w * 0.62);
  return Path()
    ..moveTo(0, h)
    ..lineTo(0, shoulder)
    ..quadraticBezierTo(0, shoulder * 0.25, w / 2, 0)
    ..quadraticBezierTo(w, shoulder * 0.25, w, shoulder)
    ..lineTo(w, h)
    ..close();
}

/// Clips [child] to an arch and draws a double gold border with a star at
/// its top.
class OrnamentalFrame extends StatelessWidget {
  const OrnamentalFrame({super.key, required this.child, this.color = AppColors.gold});

  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _FramePainter(color),
      child: ClipPath(clipper: _ArchClipper(), child: child),
    );
  }
}

class _ArchClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => archPath(size);

  @override
  bool shouldReclip(_ArchClipper oldClipper) => false;
}

class _FramePainter extends CustomPainter {
  _FramePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.shortestSide < 8) return;
    final outer = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawPath(archPath(size), outer);
    const inset = 6.0;
    canvas.save();
    canvas.translate(inset, inset);
    canvas.drawPath(
      archPath(Size(size.width - 2 * inset, size.height - 2 * inset)),
      Paint()
        ..color = color.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();
    final top = Offset(size.width / 2, 0);
    canvas.drawPath(eightPointStarPath(top, 9), Paint()..color = color);
    canvas.drawCircle(top, 3, Paint()..color = AppColors.cream);
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.color != color;
}
