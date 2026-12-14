import 'dart:math' as math;

import 'package:flutter/material.dart';

const _chartPink = Color(0xFFE91E63);

class AnnualImmunizationLineChart extends StatefulWidget {
  final List<Map<String, dynamic>> vaccinations;

  const AnnualImmunizationLineChart({
    super.key,
    required this.vaccinations,
  });

  @override
  State<AnnualImmunizationLineChart> createState() =>
      _AnnualImmunizationLineChartState();
}

class _AnnualImmunizationLineChartState
    extends State<AnnualImmunizationLineChart> {
  int? _selectedYear;

  List<_YearCoverage> _summarizeRecords() {
    final counts = <int, _YearCounts>{};
    for (final record in widget.vaccinations) {
      final dueDate = DateTime.tryParse(record['date_due']?.toString() ?? '');
      if (dueDate == null) continue;

      final yearCounts = counts.putIfAbsent(dueDate.year, _YearCounts.new);
      yearCounts.total++;
      if (record['date_given'] != null ||
          record['status']?.toString().toLowerCase() == 'given') {
        yearCounts.given++;
      }
    }

    return counts.entries
        .map((entry) => _YearCoverage(
              year: entry.key,
              total: entry.value.total,
              given: entry.value.given,
            ))
        .toList()
      ..sort((a, b) => a.year.compareTo(b.year));
  }

  @override
  Widget build(BuildContext context) {
    final data = _summarizeRecords();
    if (data.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Annual immunization graph',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const Text(
                'The graph will appear after vaccine records with due dates are entered.',
              ),
            ],
          ),
        ),
      );
    }

    final selectedIndex = _selectedYear == null
        ? data.length - 1
        : data.indexWhere((item) => item.year == _selectedYear);
    final safeSelectedIndex =
        selectedIndex < 0 ? data.length - 1 : selectedIndex;
    final selected = data[safeSelectedIndex];
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Annual immunization graph',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Share of recorded doses due each year that are marked given. Tap a point for details.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  width: 22,
                  height: 3,
                  decoration: BoxDecoration(
                    color: _chartPink,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Recorded doses given',
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final chartWidth =
                    math.max(constraints.maxWidth, data.length * 72.0)
                        .toDouble();
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: chartWidth,
                    height: 270,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (details) {
                        const leftInset = 48.0;
                        const rightInset = 16.0;
                        final plotWidth =
                            math.max(1.0, chartWidth - leftInset - rightInset);
                        final position =
                            ((details.localPosition.dx - leftInset) / plotWidth)
                                .clamp(0.0, 1.0);
                        final index = data.length == 1
                            ? 0
                            : (position * (data.length - 1)).round();
                        setState(() => _selectedYear = data[index].year);
                      },
                      child: CustomPaint(
                        painter: _CoverageLinePainter(
                          data: data,
                          selectedYear: selected.year,
                          lineColor: _chartPink,
                          fillColor: _chartPink.withValues(alpha: 0.18),
                          gridColor: theme.colorScheme.outlineVariant,
                          textColor: theme.colorScheme.onSurfaceVariant,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1F5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFF3B5CC)),
              ),
              child: Text(
                '${selected.year}: ${selected.percentage.toStringAsFixed(0)}% '
                '(${selected.given} of ${selected.total} recorded doses marked given)',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'This summarizes records entered in this app; it is not a population coverage estimate.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _YearCounts {
  int total = 0;
  int given = 0;
}

class _YearCoverage {
  final int year;
  final int total;
  final int given;

  const _YearCoverage({
    required this.year,
    required this.total,
    required this.given,
  });

  double get percentage => total == 0 ? 0 : given * 100 / total;
}

class _CoverageLinePainter extends CustomPainter {
  final List<_YearCoverage> data;
  final int selectedYear;
  final Color lineColor;
  final Color fillColor;
  final Color gridColor;
  final Color textColor;

  const _CoverageLinePainter({
    required this.data,
    required this.selectedYear,
    required this.lineColor,
    required this.fillColor,
    required this.gridColor,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const leftInset = 48.0;
    const rightInset = 16.0;
    const topInset = 18.0;
    const bottomInset = 44.0;
    final chart = Rect.fromLTRB(
      leftInset,
      topInset,
      size.width - rightInset,
      size.height - bottomInset,
    );
    final chartHeight = chart.height;
    final chartWidth = chart.width;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    final labelStyle = TextStyle(color: textColor, fontSize: 11);

    for (var percentage = 0; percentage <= 100; percentage += 25) {
      final y = chart.bottom - chartHeight * percentage / 100;
      canvas.drawLine(Offset(chart.left, y), Offset(chart.right, y), gridPaint);
      _drawLabel(
        canvas,
        '$percentage%',
        Offset(0, y - 7),
        labelStyle,
        width: leftInset - 8,
        alignRight: true,
      );
    }

    final points = <Offset>[];
    for (var index = 0; index < data.length; index++) {
      final x = data.length == 1
          ? chart.left + chartWidth / 2
          : chart.left + chartWidth * index / (data.length - 1);
      final y = chart.bottom - chartHeight * data[index].percentage / 100;
      points.add(Offset(x, y));
    }

    final linePath = _smoothLinePath(points, chart);
    final areaPath = Path.from(linePath)
      ..lineTo(points.last.dx, chart.bottom)
      ..lineTo(points.first.dx, chart.bottom)
      ..close();
    canvas.drawPath(
      areaPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            fillColor,
            fillColor.withValues(alpha: 0.01),
          ],
        ).createShader(chart),
    );
    canvas.drawPath(
      linePath,
      Paint()
        ..color = lineColor.withValues(alpha: 0.16)
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawPath(
      linePath,
      Paint()
        ..color = lineColor
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );

    for (var index = 0; index < points.length; index++) {
      final point = points[index];
      final isSelected = data[index].year == selectedYear;
      if (isSelected) {
        canvas.drawCircle(
          point,
          10,
          Paint()..color = lineColor.withValues(alpha: 0.18),
        );
      }
      canvas.drawCircle(
        point,
        isSelected ? 6 : 4.5,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        point,
        isSelected ? 6 : 4.5,
        Paint()
          ..color = lineColor
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke,
      );

      final shouldDrawYear = data.length <= 8 ||
          index == 0 ||
          index == points.length - 1 ||
          index % ((data.length / 6).ceil()) == 0;
      if (shouldDrawYear) {
        _drawLabel(
          canvas,
          '${data[index].year}',
          Offset(point.dx - 24, chart.bottom + 12),
          labelStyle,
          width: 48,
          alignRight: false,
        );
      }
    }
  }

  Path _smoothLinePath(List<Offset> points, Rect chart) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var index = 0; index < points.length - 1; index++) {
      final start = points[index];
      final end = points[index + 1];
      final previous = index == 0 ? start : points[index - 1];
      final next = index + 2 < points.length ? points[index + 2] : end;
      final control1 = Offset(
        start.dx + (end.dx - previous.dx) / 6,
        (start.dy + (end.dy - previous.dy) / 6)
            .clamp(chart.top, chart.bottom)
            .toDouble(),
      );
      final control2 = Offset(
        end.dx - (next.dx - start.dx) / 6,
        (end.dy - (next.dy - start.dy) / 6)
            .clamp(chart.top, chart.bottom)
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
    String label,
    Offset offset,
    TextStyle style, {
    required double width,
    required bool alignRight,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: TextDirection.ltr,
      textAlign: alignRight ? TextAlign.right : TextAlign.center,
    )..layout(maxWidth: width);
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _CoverageLinePainter oldDelegate) {
    if (oldDelegate.selectedYear != selectedYear ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.textColor != textColor ||
        oldDelegate.data.length != data.length) {
      return true;
    }
    for (var index = 0; index < data.length; index++) {
      final old = oldDelegate.data[index];
      final current = data[index];
      if (old.year != current.year ||
          old.total != current.total ||
          old.given != current.given) {
        return true;
      }
    }
    return false;
  }
}
