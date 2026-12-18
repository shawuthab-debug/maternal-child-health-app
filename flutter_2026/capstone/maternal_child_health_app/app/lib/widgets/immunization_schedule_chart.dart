import 'package:flutter/material.dart';

class ImmunizationScheduleChart extends StatelessWidget {
  final Map<String, dynamic> child;
  final List<Map<String, dynamic>> vaccinations;

  const ImmunizationScheduleChart({
    super.key,
    required this.child,
    required this.vaccinations,
  });

  static const _milestones = [
    _ScheduleMilestone(
      label: 'Birth',
      daysAfterBirth: 0,
      recommendations: 'Polio • Tuberculosis • Hepatitis B',
      doseCount: 3,
    ),
    _ScheduleMilestone(
      label: '6 weeks',
      daysAfterBirth: 42,
      recommendations: 'Polio • Pentavalent • PCV • Rotavirus',
      doseCount: 4,
    ),
    _ScheduleMilestone(
      label: '10 weeks',
      daysAfterBirth: 70,
      recommendations: 'Polio • Pentavalent • PCV • Rotavirus',
      doseCount: 4,
    ),
    _ScheduleMilestone(
      label: '14 weeks',
      daysAfterBirth: 98,
      recommendations: 'Polio • Pentavalent • PCV • Rotavirus',
      doseCount: 4,
    ),
    _ScheduleMilestone(
      label: '6 months',
      monthsAfterBirth: 6,
      recommendations: 'Malaria • Vitamin A',
      doseCount: 2,
    ),
    _ScheduleMilestone(
      label: '7 months',
      monthsAfterBirth: 7,
      recommendations: 'Malaria',
      doseCount: 1,
    ),
    _ScheduleMilestone(
      label: '8 months',
      monthsAfterBirth: 8,
      recommendations: 'Malaria',
      doseCount: 1,
    ),
    _ScheduleMilestone(
      label: '9 months',
      monthsAfterBirth: 9,
      recommendations: 'Measles • Rubella • Yellow fever',
      doseCount: 3,
    ),
    _ScheduleMilestone(
      label: '18 months',
      monthsAfterBirth: 18,
      recommendations: 'Measles • Rubella • Malaria • Vitamin A',
      doseCount: 4,
    ),
    _ScheduleMilestone(
      label: '10 years',
      monthsAfterBirth: 120,
      recommendations: 'HPV vaccine for girls',
      doseCount: 1,
      girlsOnly: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final dob = DateTime.tryParse(child['dob']?.toString() ?? '');
    if (dob == null) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('Add the child’s date of birth to show the schedule.'),
        ),
      );
    }
    final today = DateTime.now();
    final ageMonths =
        _completedMonths(dob, DateTime(today.year, today.month, today.day));

    final milestones = _milestones.map((milestone) {
      final expectedDate = _expectedDate(dob, milestone);
      return _MilestoneStatus(
        milestone: milestone,
        expectedDate: expectedDate,
        status: _statusFor(milestone, expectedDate),
      );
    }).toList();
    final applicable = milestones
        .where((item) => item.status.label != 'Not applicable')
        .toList();
    final completedCount =
        applicable.where((item) => item.status.label == 'Complete').length;
    final progress =
        applicable.isEmpty ? 0.0 : completedCount / applicable.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Immunization timeline',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Current age: ${_formatAge(ageMonths)}. The vaccine timeline recalculates from age and confirmed doses; weight is tracked separately.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                    color: Theme.of(context).colorScheme.primary,
                    backgroundColor:
                        Theme.of(context).colorScheme.primaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Text('$completedCount/${applicable.length}'),
              ],
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var index = 0; index < milestones.length; index++)
                    _milestoneColumn(
                      context,
                      milestones[index],
                      isLast: index == milestones.length - 1,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 14,
              runSpacing: 8,
              children: [
                _legendItem(
                  context,
                  'Complete',
                  Theme.of(context).colorScheme.primary,
                ),
                _legendItem(
                  context,
                  'Due',
                  Theme.of(context).colorScheme.secondary,
                ),
                _legendItem(
                  context,
                  'Partially recorded',
                  Theme.of(context).colorScheme.secondary,
                ),
                _legendItem(
                  context,
                  'Overdue',
                  Theme.of(context).colorScheme.error,
                ),
                _legendItem(
                  context,
                  'Upcoming / check card',
                  Theme.of(context).colorScheme.outline,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _milestoneColumn(
    BuildContext context,
    _MilestoneStatus item, {
    required bool isLast,
  }) {
    final color = item.status.color(context);
    return SizedBox(
      width: 142,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 2),
                ),
                child: Icon(
                  item.status.label == 'Complete'
                      ? Icons.check
                      : item.status.label == 'Overdue'
                          ? Icons.priority_high
                          : Icons.vaccines_outlined,
                  size: 17,
                  color: Colors.white,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    height: 3,
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.milestone.label,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Text(
            _formatDate(item.expectedDate),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 5),
          Text(
            item.status.label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 5),
          Text(
            item.milestone.recommendations,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _legendItem(BuildContext context, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  DateTime _expectedDate(DateTime dob, _ScheduleMilestone milestone) {
    if (milestone.daysAfterBirth > 0) {
      return dob.add(Duration(days: milestone.daysAfterBirth));
    }
    if (milestone.monthsAfterBirth == 0) return dob;

    final monthIndex = dob.month - 1 + milestone.monthsAfterBirth;
    final year = dob.year + monthIndex ~/ 12;
    final month = monthIndex % 12 + 1;
    final lastDay = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, dob.day.clamp(1, lastDay).toInt());
  }

  _DoseStatus _statusFor(
    _ScheduleMilestone milestone,
    DateTime expectedDate,
  ) {
    if (milestone.girlsOnly &&
        child['sex']?.toString().toLowerCase() == 'male') {
      return const _DoseStatus('Not applicable');
    }

    final matchingRecords = vaccinations.where((record) {
      final due = DateTime.tryParse(record['date_due']?.toString() ?? '');
      final given = DateTime.tryParse(record['date_given']?.toString() ?? '');
      return _isNear(due, expectedDate, 21) || _isNear(given, expectedDate, 35);
    }).toList();

    final givenRecords = matchingRecords.where((record) =>
        record['date_given'] != null ||
        record['status']?.toString().toLowerCase() == 'given');
    final completedVaccineNames = givenRecords
        .map((record) => record['vaccine']?.toString().toLowerCase())
        .whereType<String>()
        .toSet();
    if (completedVaccineNames.length >= milestone.doseCount) {
      return const _DoseStatus('Complete');
    }
    if (completedVaccineNames.isNotEmpty) {
      return _DoseStatus(
        'Partial (${completedVaccineNames.length}/${milestone.doseCount})',
      );
    }

    final pendingDue = matchingRecords
        .map(
            (record) => DateTime.tryParse(record['date_due']?.toString() ?? ''))
        .whereType<DateTime>()
        .toList();
    final today = _dateOnly(DateTime.now());
    if (pendingDue.any((date) => _dateOnly(date).isBefore(today))) {
      return const _DoseStatus('Overdue');
    }
    if (pendingDue.any((date) => !_dateOnly(date).isAfter(today))) {
      return const _DoseStatus('Due');
    }
    if (_dateOnly(expectedDate).isAfter(today)) {
      return const _DoseStatus('Upcoming');
    }
    return const _DoseStatus('Check card');
  }

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  bool _isNear(DateTime? date, DateTime target, int days) {
    return date != null && date.difference(target).inDays.abs() <= days;
  }

  int _completedMonths(DateTime dob, DateTime today) {
    var months = (today.year - dob.year) * 12 + today.month - dob.month;
    if (today.day < dob.day) months--;
    return months < 0 ? 0 : months;
  }

  String _formatAge(int months) {
    if (months < 12) return '$months months';
    final years = months ~/ 12;
    final remainingMonths = months % 12;
    return remainingMonths == 0
        ? '$years years'
        : '$years years, $remainingMonths months';
  }

  String _formatDate(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

class _ScheduleMilestone {
  final String label;
  final int daysAfterBirth;
  final int monthsAfterBirth;
  final String recommendations;
  final int doseCount;
  final bool girlsOnly;

  const _ScheduleMilestone({
    required this.label,
    this.daysAfterBirth = 0,
    this.monthsAfterBirth = 0,
    required this.recommendations,
    required this.doseCount,
    this.girlsOnly = false,
  });
}

class _MilestoneStatus {
  final _ScheduleMilestone milestone;
  final DateTime expectedDate;
  final _DoseStatus status;

  const _MilestoneStatus({
    required this.milestone,
    required this.expectedDate,
    required this.status,
  });
}

class _DoseStatus {
  final String label;

  const _DoseStatus(this.label);

  Color color(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    switch (label) {
      case 'Complete':
        return scheme.primary;
      case 'Overdue':
        return scheme.error;
      case 'Due':
      case 'Check card':
        return scheme.secondary;
      case 'Partial':
        return scheme.secondary;
      case 'Upcoming':
        return scheme.outline;
      default:
        if (label.startsWith('Partial')) return scheme.secondary;
        return scheme.outline;
    }
  }
}
