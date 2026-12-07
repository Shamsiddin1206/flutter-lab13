import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// T16: a progress ring. Grey full circle + teal arc from 12 o'clock.
class RingPainter extends CustomPainter {
  const RingPainter(
    this.progress, {
    this.color = Colors.teal,
    this.trackColor = const Color(0xFFE0E0E0), // light grey
    this.strokeWidth = 14,
  });

  final double progress; // 0.0 = empty, 1.0 = full circle
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    // Shrink by half a stroke so the thick line stays inside the box
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    // 1. The grey track: a full circle outline
    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, track);

    // 2. The teal arc on top of it
    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round; // rounded ends
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2, // start angle: 12 o'clock
      progress * 2 * math.pi, // sweep: progress of a full turn
      false, // false = only the arc line, not a pie slice
      arc,
    );
  }

  // Repaint only when something visible changed (checked by a test)
  @override
  bool shouldRepaint(RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.strokeWidth != strokeWidth;
}

/// T17: three dots that grow and shrink one after another.
class DotsPainter extends CustomPainter {
  DotsPainter(this.progress, {this.color = Colors.teal}) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const base = 8.0; // average radius
    const amp = 4.0; // how much it grows / shrinks
    final step = size.width / 3; // each dot gets a third of the width

    for (var i = 0; i < 3; i++) {
      final r = base + amp * math.sin((progress.value + i / 3) * 2 * math.pi);
      canvas.drawCircle(Offset(step * i + step / 2, size.height / 2), r, paint);
    }
  }

  @override
  bool shouldRepaint(DotsPainter oldDelegate) => oldDelegate.color != color;
}