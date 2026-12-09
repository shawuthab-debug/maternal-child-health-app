import 'package:flutter/material.dart';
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

  void _save() {
    if (!_form.currentState!.validate()) return;
    if (_childId == null || _date == null) {
      snack(context, 'Select a child and date');
      return;
    }
    Store.growth.add({
      'child_id': _childId,
      'date': _date!.toIso8601String().split('T').first,
      'weight': double.parse(_weight.text.trim()),
      'height': double.parse(_height.text.trim()),
    });
    _weight.clear();
    _height.clear();
    setState(() {});
    snack(context, 'Growth record saved');
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Growth record',
      children: [
        Form(
          key: _form,
          child: Column(
            children: [
              dropdown<int>(
                label: 'Select child',
                initialValue: _childId,
                items: Store.children.map((c) => c['id'] as int).toList(),
                text: (id) => Store.children
                    .where((c) => c['id'] == id)
                    .map((c) => c['name']?.toString() ?? 'Child #$id')
                    .firstOrNull ?? 'Child #$id',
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
                          numeric: true, type: TextInputType.number)),
                ],
              ),
              gap(),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Weight over time (kg)'),
              ),
              gap(6),
              growthChart(_childId),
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
                    onPressed: _save, child: const Text('Save record')),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
