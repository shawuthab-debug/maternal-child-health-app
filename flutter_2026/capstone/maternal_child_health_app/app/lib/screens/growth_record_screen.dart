import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/store.dart';
import '../widgets/form_widgets.dart';
import '../widgets/growth_chart.dart';
import '../widgets/helpers.dart';

class GrowthRecordScreen extends StatefulWidget {
  const GrowthRecordScreen({super.key});

  @override
  State<GrowthRecordScreen> createState() => _GrowthRecordScreenState();
}

class _GrowthRecordScreenState extends State<GrowthRecordScreen> {
  final _form = GlobalKey<FormState>();
  final _weight = TextEditingController();
  final _height = TextEditingController();
  int? _childId;
  DateTime? _date;
  bool _saving = false;

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_childId == null || _date == null) {
      snack(context, 'Select a child and date');
      return;
    }
    final child = Store.children
        .where((record) => record['id'] == _childId)
        .firstOrNull;
    final motherId = child?['mother_id'];
    if (motherId is! int) {
      snack(context, 'This child is not linked to a mother profile.');
      return;
    }
    final dateOnly = DateTime(_date!.year, _date!.month, _date!.day);
    final dob = DateTime.tryParse(child?['dob']?.toString() ?? '');
    if (dob != null &&
        dateOnly.isBefore(DateTime(dob.year, dob.month, dob.day))) {
      snack(context, 'The visit date cannot be before the child’s birth date.');
      return;
    }
    final today = DateTime.now();
    if (dateOnly.isAfter(DateTime(today.year, today.month, today.day))) {
      snack(context, 'The child visit date cannot be in the future.');
      return;
    }

    final weight = double.parse(_weight.text.trim());
    if (weight <= 0) {
      snack(context, 'Enter a weight greater than zero.');
      return;
    }
    final heightText = _height.text.trim();
    final height = heightText.isEmpty ? null : double.parse(heightText);
    if (height != null && height <= 0) {
      snack(context, 'Enter a height greater than zero.');
      return;
    }

    setState(() => _saving = true);
    try {
      await ApiService.post('/visits', {
        'mother_id': motherId,
        'child_id': _childId,
        'visit_date': dateOnly.toIso8601String().split('T').first,
        'weight': weight,
        if (height != null) 'height_cm': height,
      });
      await Store.syncFromBackend();
      if (!mounted) return;
      snack(context, 'Child health visit saved. Growth and vaccine timelines updated.');
      Navigator.pop(context, true);
    } catch (error) {
      if (mounted) snack(context, 'Could not save child health visit: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Child health visit',
      children: [
        const Card(
          child: ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Weight is recorded for growth tracking.'),
            subtitle: Text(
              'The immunization schedule updates from age and confirmed vaccine records; a health worker must confirm doses given.',
            ),
          ),
        ),
        Form(
          key: _form,
          child: Column(
            children: [
              dropdown<int>(
                label: 'Select child',
                initialValue: _childId,
                items: Store.children.map((c) => c['id'] as int).toList(),
                text: (id) =>
                    Store.children
                        .where((c) => c['id'] == id)
                        .map((c) => c['name']?.toString() ?? 'Child #$id')
                        .firstOrNull ??
                    'Child #$id',
                onChanged: (v) => setState(() => _childId = v),
              ),
              gap(),
              DateField(label: 'Date measured', onPicked: (d) => _date = d),
              gap(),
              Row(
                children: [
                  Expanded(
                      child: field('Weight (kg)', _weight,
                          numeric: true, type: TextInputType.number)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: field('Height (cm)', _height,
                          required: false,
                          numeric: true,
                          type: TextInputType.number)),
                ],
              ),
              gap(),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Weight over time (kg)'),
              ),
              gap(6),
              growthChart(context, _childId),
              gap(),
              ElevatedButton(
                onPressed: () => showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Normal range'),
                    content: const Text(
                        'Compare the child\'s weight and height with the WHO child growth standards for their age and sex. A health worker should interpret the result.'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('OK'))
                    ],
                  ),
                ),
                child: const Text('Normal range'),
              ),
              gap(8),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Save child visit'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
