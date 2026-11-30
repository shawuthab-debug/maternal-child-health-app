import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/store.dart';
import '../widgets/form_widgets.dart';
import '../widgets/helpers.dart';

class AncVisitScreen extends StatefulWidget {
  const AncVisitScreen({super.key});

  @override
  State<AncVisitScreen> createState() => _AncVisitScreenState();
}

class _AncVisitScreenState extends State<AncVisitScreen> {
  final _form = GlobalKey<FormState>();
  final _bp = TextEditingController();
  final _weight = TextEditingController();
  final _notes = TextEditingController();
  int? _motherId;
  DateTime? _date;

  bool get _highBp {
    final p = _bp.text.split('/');
    if (p.length != 2) return false;
    final s = int.tryParse(p[0].trim());
    final d = int.tryParse(p[1].trim());
    return (s != null && s >= 140) || (d != null && d >= 90);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    if (_motherId == null || _date == null) {
      snack(context, 'Select a mother and visit date');
      return;
    }
    ApiService.post('/visits', {
      'mother_id': _motherId,
      'visit_date': _date!.toIso8601String().split('T').first,
      'blood_pressure': _bp.text.trim(),
      'weight': double.parse(_weight.text.trim()),
      'notes': _notes.text.trim(),
    }).then((_) async {
      await Store.syncFromBackend();
      if (!mounted) return;
      snack(context, 'Visit saved');
      Navigator.pop(context);
    }).catchError((Object error) {
      if (mounted) snack(context, 'Failed to save visit: $error');
    });
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'ANC visit',
      children: [
        Form(
          key: _form,
          child: Column(
            children: [
              dropdown<int>(
                label: 'Select mother',
                initialValue: _motherId,
                items: Store.mothers.map((m) => m['id'] as int).toList(),
                text: (id) {
                  final profile =
                      Store.mothers.where((m) => m['id'] == id).firstOrNull;
                  final userId = profile?['user_id'];
                  final user =
                      Store.users.where((u) => u.id == userId).firstOrNull;
                  return user?.name ?? 'Mother #$id';
                },
                onChanged: (v) => setState(() => _motherId = v),
              ),
              gap(),
              DateField(label: 'Visit date', onPicked: (d) => _date = d),
              gap(),
              field('Blood pressure (e.g. 120/80)', _bp,
                  onChanged: (_) => setState(() {})),
              if (_highBp)
                Card(
                  color: Colors.red.shade100,
                  child: const ListTile(
                    leading: Icon(Icons.warning, color: Colors.red),
                    title: Text('High BP alert'),
                    subtitle: Text('Refer to a clinician.'),
                  ),
                ),
              gap(),
              field('Weight (kg)', _weight,
                  numeric: true, type: TextInputType.number),
              gap(),
              field('Notes', _notes, required: false, lines: 3),
              gap(20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                    onPressed: _save, child: const Text('Save visit')),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
