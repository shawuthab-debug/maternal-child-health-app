import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/api_service.dart';
import '../services/store.dart';
import '../widgets/annual_immunization_line_chart.dart';
import '../widgets/form_widgets.dart';
import '../widgets/helpers.dart';
import '../widgets/immunization_schedule_chart.dart';

class ImmunizationScreen extends StatefulWidget {
  final int? initialChildId;

  const ImmunizationScreen({super.key, this.initialChildId});

  @override
  State<ImmunizationScreen> createState() => _ImmunizationScreenState();
}

class _ImmunizationScreenState extends State<ImmunizationScreen> {
  final _form = GlobalKey<FormState>();
  int? _childId;
  String? _vaccine;
  String _status = 'Pending';
  DateTime? _dateDue;
  DateTime? _dateGiven;
  bool _saving = false;

  bool get _canRecord => Store.current?.role == UserRole.worker;

  @override
  void initState() {
    super.initState();
    _childId = widget.initialChildId ??
        (Store.children.isEmpty ? null : Store.children.first['id'] as int?);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_childId == null || _vaccine == null || _dateDue == null) {
      snack(context, 'Select a child, vaccine, and due date.');
      return;
    }
    if (_status == 'Given' && _dateGiven == null) {
      snack(context, 'Select the date the vaccine was given.');
      return;
    }

    setState(() => _saving = true);
    try {
      await ApiService.post('/vaccinations', {
        'child_id': _childId,
        'vaccine': _vaccine,
        'date_due': _dateDue!.toIso8601String().split('T').first,
        if (_dateGiven != null)
          'date_given': _dateGiven!.toIso8601String().split('T').first,
        'status': _status,
      });
      await Store.syncFromBackend();
      if (!mounted) return;
      snack(context, 'Immunization record saved.');
      Navigator.pop(context, true);
    } catch (error) {
      if (mounted) snack(context, 'Could not save vaccine record: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedChild =
        Store.children.where((child) => child['id'] == _childId).firstOrNull;
    final childVaccinations = Store.vaccinations
        .where((record) => record['child_id'] == _childId)
        .toList();

    return FormPage(
      title: 'Child immunization chart',
      children: [
        AnnualImmunizationLineChart(
          vaccinations: Store.vaccinations,
        ),
        const SizedBox(height: 16),
        if (Store.children.isEmpty)
          const Card(
            child: ListTile(title: Text('No child records are available.')),
          )
        else ...[
          dropdown<int>(
            label: 'Select child',
            initialValue: _childId,
            items: Store.children.map((child) => child['id'] as int).toList(),
            text: (id) =>
                Store.children
                    .where((child) => child['id'] == id)
                    .map((child) => child['name']?.toString() ?? 'Child #$id')
                    .firstOrNull ??
                'Child #$id',
            onChanged: (value) => setState(() => _childId = value),
          ),
          const SizedBox(height: 16),
          if (selectedChild != null)
            ImmunizationScheduleChart(
              child: selectedChild,
              vaccinations: childVaccinations,
            ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Vaccine records',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          ...childVaccinations.map((record) => Card(
                child: ListTile(
                  leading: const Icon(Icons.vaccines),
                  title: Text(
                    record['vaccine']?.toString() ?? 'Vaccine',
                  ),
                  subtitle: Text(
                    'Due ${record['date_due'] ?? '—'}'
                    '${record['date_given'] == null ? '' : ' • Given ${record['date_given']}'}',
                  ),
                  trailing: Text(record['status']?.toString() ?? 'Pending'),
                ),
              )),
          if (childVaccinations.isEmpty)
            const Card(
              child: ListTile(title: Text('No vaccine records yet.')),
            ),
          if (_canRecord) ...[
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Add a vaccine record',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Form(
              key: _form,
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  dropdown<String>(
                    label: 'Vaccine',
                    initialValue: _vaccine,
                    items: const [
                      'BCG',
                      'OPV',
                      'Hepatitis B',
                      'Pentavalent',
                      'PCV',
                      'Rotavirus',
                      'Malaria',
                      'Vitamin A',
                      'Measles / Rubella',
                      'Yellow fever',
                      'HPV',
                    ],
                    text: (value) => value,
                    onChanged: (value) => setState(() => _vaccine = value),
                  ),
                  const SizedBox(height: 12),
                  DateField(
                    label: 'Due date',
                    onPicked: (value) => setState(() => _dateDue = value),
                  ),
                  const SizedBox(height: 12),
                  dropdown<String>(
                    label: 'Status',
                    initialValue: _status,
                    items: const ['Pending', 'Given'],
                    text: (value) => value,
                    onChanged: (value) {
                      if (value != null) setState(() => _status = value);
                    },
                  ),
                  if (_status == 'Given') ...[
                    const SizedBox(height: 12),
                    DateField(
                      label: 'Date given',
                      required: false,
                      onPicked: (value) => setState(() => _dateGiven = value),
                    ),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text('Save immunization'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ],
    );
  }
}
