import 'package:flutter/material.dart';

import '../format.dart';
import '../src/runway.dart';

/// Balance over the projection with the zero line and the buffer drawn in.
class BalanceChart extends StatelessWidget {
  const BalanceChart({super.key, required this.days, required this.buffer});

  final List<DayBalance> days;
  final double buffer;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      size: Size.infinite,
      painter: _ChartPainter(
        days: days,
        buffer: buffer,
        line: scheme.primary,
        fill: scheme.primary.withValues(alpha: 0.12),
        zero: scheme.error,
        bufferLine: Colors.amber.shade700,
        grid: scheme.outlineVariant,
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.days,
    required this.buffer,
    required this.line,
    required this.fill,
    required this.zero,
    required this.bufferLine,
    required this.grid,
  });

  final List<DayBalance> days;
  final double buffer;
  final Color line;
  final Color fill;
  final Color zero;
  final Color bufferLine;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty) return;
    final values = days.map((d) => d.balance).toList();
    var max = values.reduce((a, b) => a > b ? a : b);
    var min = values.reduce((a, b) => a < b ? a : b);
    if (buffer > max) max = buffer;
    if (buffer < min) min = buffer;
    if (0 > max) max = 0;
    if (0 < min) min = 0;
    final span = (max - min).abs() < 1 ? 1.0 : max - min;
    const top = 22.0;
    final bottom = size.height - 22;
    final left = 0.0;
    final right = size.width;

    double yFor(double value) =>
        bottom - (value - min) / span * (bottom - top);
    double xFor(int index) =>
        left + index / (days.length - 1).clamp(1, 100000) * (right - left);

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = top + (bottom - top) * i / 3;
      canvas.drawLine(Offset(left, y), Offset(right, y), gridPaint);
    }

    final zeroY = yFor(0);
    canvas.drawLine(
      Offset(left, zeroY),
      Offset(right, zeroY),
      Paint()
        ..color = zero.withValues(alpha: 0.7)
        ..strokeWidth = 1.4,
    );
    final bufferY = yFor(buffer);
    canvas.drawLine(
      Offset(left, bufferY),
      Offset(right, bufferY),
      Paint()
        ..color = bufferLine
        ..strokeWidth = 1.2,
    );

    final path = Path()..moveTo(xFor(0), yFor(values.first));
    for (var i = 1; i < values.length; i++) {
      path.lineTo(xFor(i), yFor(values[i]));
    }
    final area = Path.from(path)
      ..lineTo(xFor(values.length - 1), bottom)
      ..lineTo(xFor(0), bottom)
      ..close();
    canvas.drawPath(area, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    _label(canvas, money(max), Offset(left + 2, top - 14), grid);
    _label(canvas, money(min), Offset(left + 2, bottom + 4), grid);
    _label(
      canvas,
      'buffer ${money(buffer)}',
      Offset(right, bufferY - 14),
      bufferLine,
      rightAlign: true,
    );
  }

  void _label(Canvas canvas, String text, Offset at, Color color,
      {bool rightAlign = false}) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: 10, color: color),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, rightAlign ? Offset(at.dx - painter.width, at.dy) : at);
  }

  @override
  bool shouldRepaint(_ChartPainter oldDelegate) =>
      oldDelegate.days != days || oldDelegate.buffer != buffer;
}
