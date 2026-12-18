import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/api_service.dart';
import '../services/store.dart';
import '../widgets/helpers.dart' show logout;

class RegisterChildScreen extends StatefulWidget {
  const RegisterChildScreen({super.key});

  @override
  State<RegisterChildScreen> createState() => _RegisterChildScreenState();
}

class _RegisterChildScreenState extends State<RegisterChildScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _birthWeightCtrl = TextEditingController();

  int? _selectedMotherId;
  String _sex = 'Female';
  DateTime _dob = DateTime.now();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (Store.current?.role == UserRole.mother && Store.mothers.isNotEmpty) {
      _selectedMotherId = Store.mothers.first['id'] as int?;
    } else if (Store.mothers.isNotEmpty) {
      _selectedMotherId = Store.mothers.first['id'] as int?;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _birthWeightCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveChild() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMotherId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a mother first.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ApiService.post('/children', {
        'mother_id': _selectedMotherId,
        'name': _nameCtrl.text.trim(),
        'dob': _dob.toIso8601String().split('T').first,
        'sex': _sex,
        if (_birthWeightCtrl.text.trim().isNotEmpty)
          'birth_weight': double.tryParse(_birthWeightCtrl.text.trim()),
      });

      await Store.syncFromBackend();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Child registered.')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to register child: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMother = Store.current?.role == UserRole.mother;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Register Child'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            onPressed: () => logout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!isMother)
                DropdownButtonFormField<int>(
                  initialValue: _selectedMotherId,
                  decoration: const InputDecoration(
                    labelText: 'Mother',
                    border: OutlineInputBorder(),
                  ),
                  items: Store.mothers.map((m) {
                    final mid = m['id'] as int;
                    final uid = m['user_id'];
                    final uName = Store.users
                            .where((u) => u.id == uid)
                            .map((u) => u.name)
                            .firstOrNull ??
                        'Mother #$mid';
                    return DropdownMenuItem<int>(
                      value: mid,
                      child: Text('$uName (${m['village'] ?? ''})'),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() => _selectedMotherId = v),
                ),
              if (!isMother) const SizedBox(height: 12),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Child Name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter child name' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _sex,
                decoration: const InputDecoration(
                  labelText: 'Sex',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Female', child: Text('Female')),
                  DropdownMenuItem(value: 'Male', child: Text('Male')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _sex = v);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _birthWeightCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Birth Weight (kg, optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('DOB: ${_dob.toIso8601String().split('T').first}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _dob,
                    firstDate: DateTime(2015),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) setState(() => _dob = picked);
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _saving ? null : _saveChild,
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Save Child'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
