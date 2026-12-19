import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/store.dart';

const _growthLineColor = Color(0xFF1976D2);

Widget growthChart(BuildContext context, int? childId) {
  if (childId == null) {
    return const Card(
      child: ListTile(title: Text('Select a child to view the growth chart.')),
    );
  }

  final child =
      Store.children.where((record) => record['id'] == childId).firstOrNull;
  final dob = DateTime.tryParse(child?['dob']?.toString() ?? '');
  if (child == null || dob == null) {
    return const Card(
      child: ListTile(
        title: Text('Add the child’s date of birth to show weight by age.'),
      ),
    );
  }

  final measurements = <_WeightMeasurement>[];
  final birthWeight =
      num.tryParse(child['birth_weight']?.toString() ?? '')?.toDouble();
  if (birthWeight != null && birthWeight > 0) {
    measurements.add(_WeightMeasurement(months: 0, weight: birthWeight));
  }

  for (final visit in Store.visits.where(
    (record) => record['child_id'] == childId && record['weight'] != null,
  )) {
    final date = DateTime.tryParse(visit['visit_date']?.toString() ?? '');
    final weight = num.tryParse(visit['weight'].toString())?.toDouble();
    if (date == null || weight == null || weight <= 0 || date.isBefore(dob)) {
      continue;
    }
    measurements.add(
      _WeightMeasurement(
        months: date.difference(dob).inDays / 30.4375,
        weight: weight,
      ),
    );
  }

  measurements.sort((a, b) => a.months.compareTo(b.months));
  if (measurements.isEmpty) {
    return const Card(
      child: ListTile(
        leading: Icon(Icons.monitor_weight_outlined),
        title: Text('No child weights recorded yet.'),
        subtitle: Text('Save a child health visit to start this graph.'),
      ),
    );
  }

  final latest = measurements.last;
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weight by age',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Recorded child weights at clinic visits',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 220,
            width: double.infinity,
            child: CustomPaint(
              painter: _WeightForAgePainter(
                measurements: measurements,
                lineColor: _growthLineColor,
                gridColor: Theme.of(context).colorScheme.outlineVariant,
                textColor: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            'Latest: ${latest.weight.toStringAsFixed(1)} kg at '
            '${latest.months.toStringAsFixed(1)} months',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: _growthLineColor,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Recorded measurements only; a health worker should interpret growth using the child’s age and sex.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
  );
}

class _WeightMeasurement {
  final double months;
  final double weight;

  const _WeightMeasurement({required this.months, required this.weight});
}

class _WeightForAgePainter extends CustomPainter {
  final List<_WeightMeasurement> measurements;
  final Color lineColor;
  final Color gridColor;
  final Color textColor;

  const _WeightForAgePainter({
    required this.measurements,
    required this.lineColor,
    required this.gridColor,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const leftInset = 46.0;
    const rightInset = 12.0;
    const topInset = 12.0;
    const bottomInset = 38.0;
    final plot = Rect.fromLTRB(
      leftInset,
      topInset,
      size.width - rightInset,
      size.height - bottomInset,
    );

    final minimumWeight = measurements
        .map((item) => item.weight)
        .reduce((left, right) => left < right ? left : right);
    final maximumWeight = measurements
        .map((item) => item.weight)
        .reduce((left, right) => left > right ? left : right);
    final minWeight = math.max(0.0, minimumWeight - 0.5).toDouble();
    final maxWeight = math
        .max(
          minWeight + 1,
          maximumWeight + 0.5,
        )
        .toDouble();
    final maxAge =
        math.max(1.0, measurements.last.months.ceilToDouble()).toDouble();
    final labelStyle = TextStyle(color: textColor, fontSize: 10);
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (var index = 0; index <= 4; index++) {
      final fraction = index / 4;
      final y = plot.bottom - plot.height * fraction;
      final weight = minWeight + (maxWeight - minWeight) * fraction;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
      _drawLabel(
        canvas,
        weight.toStringAsFixed(1),
        Offset(0, y - 6),
        labelStyle,
        leftInset - 6,
        TextAlign.right,
      );
    }

    final points = measurements.map((measurement) {
      final x = plot.left + plot.width * measurement.months / maxAge;
      final y = plot.bottom -
          plot.height *
              (measurement.weight - minWeight) /
              (maxWeight - minWeight);
      return Offset(x, y);
    }).toList();

    if (points.length > 1) {
      final path = _smoothPath(points, plot);
      canvas.drawPath(
        path,
        Paint()
          ..color = lineColor.withValues(alpha: 0.16)
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = lineColor
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      );
    }

    for (var index = 0; index < points.length; index++) {
      final point = points[index];
      canvas.drawCircle(point, 6, Paint()..color = Colors.white);
      canvas.drawCircle(point, 4.5, Paint()..color = lineColor);
    }

    final monthStep = math.max(1, (maxAge / 4).ceil()).toInt();
    for (var month = 0; month <= maxAge; month += monthStep) {
      final x = plot.left + plot.width * month / maxAge;
      canvas.drawLine(
        Offset(x, plot.bottom),
        Offset(x, plot.bottom + 3),
        gridPaint,
      );
      _drawLabel(
        canvas,
        '${month}m',
        Offset(x - 18, plot.bottom + 5),
        labelStyle,
        36,
        TextAlign.center,
      );
    }
    if (maxAge.round() % monthStep != 0) {
      _drawLabel(
        canvas,
        '${maxAge.round()}m',
        Offset(plot.right - 18, plot.bottom + 5),
        labelStyle,
        36,
        TextAlign.center,
      );
    }
    _drawLabel(
      canvas,
      'Age (months)',
      Offset(plot.left, size.height - 14),
      labelStyle,
      plot.width,
      TextAlign.center,
    );
  }

  Path _smoothPath(List<Offset> points, Rect plot) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var index = 0; index < points.length - 1; index++) {
      final start = points[index];
      final end = points[index + 1];
      final previous = index == 0 ? start : points[index - 1];
      final next = index + 2 < points.length ? points[index + 2] : end;
      final control1 = Offset(
        start.dx + (end.dx - previous.dx) / 6,
        (start.dy + (end.dy - previous.dy) / 6)
            .clamp(plot.top, plot.bottom)
            .toDouble(),
      );
      final control2 = Offset(
        end.dx - (next.dx - start.dx) / 6,
        (end.dy - (next.dy - start.dy) / 6)
            .clamp(plot.top, plot.bottom)
            .toDouble(),
      );
      path.cubicTo(
        control1.dx,
        control1.dy,
        control2.dx,
        control2.dy,
        end.dx,
        end.dy,
      );
    }
    return path;
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset offset,
    TextStyle style,
    double width,
    TextAlign align,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textAlign: align,
    )..layout(maxWidth: width);
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _WeightForAgePainter oldDelegate) {
    if (oldDelegate.measurements.length != measurements.length ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.textColor != textColor) {
      return true;
    }
    for (var index = 0; index < measurements.length; index++) {
      if (oldDelegate.measurements[index].months !=
              measurements[index].months ||
          oldDelegate.measurements[index].weight !=
              measurements[index].weight) {
        return true;
      }
    }
    return false;
  }
}
