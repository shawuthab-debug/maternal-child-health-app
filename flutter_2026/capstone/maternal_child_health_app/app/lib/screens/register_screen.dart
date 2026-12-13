import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/store.dart';
import '../widgets/user_validators.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _villageCtrl = TextEditingController();

  DateTime? _dob;
  DateTime? _dueDate;
  DateTime? _nextApptDate;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    _villageCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(
    BuildContext context,
    DateTime initial,
    ValueChanged<DateTime> onSelected,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1960),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => onSelected(picked));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final staff = Store.current;
    if (staff == null || staff.role != UserRole.worker) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Only a logged-in health worker can register a mother.'),
        ),
      );
      return;
    }
    if (_dob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Select the mother's date of birth.")),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final normalizedPhone = UserValidators.normalizePhone(_phoneCtrl.text);
      final result = await Store.registerMotherByHealthWorker(
        name: _nameCtrl.text.trim(),
        phone: normalizedPhone,
        initialPassword: _passCtrl.text,
        village: _villageCtrl.text.trim(),
        dob: _dob!,
        dueDate: _dueDate,
        nextAppointmentDate: _nextApptDate,
      );

      final createdUser = result['user'] as AppUser;
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Mother registered (${createdUser.email}). Phone reminder scheduled.',
          ),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Registration failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final previewEmail = AppUser.generateMotherEmail(
      _nameCtrl.text,
      UserValidators.normalizePhone(_phoneCtrl.text),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Register Mother (Health Worker)')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Mother Full Name',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
                validator: UserValidators.validateTwoFullNames,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Mother Phone Number (for SMS reminders)',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
                validator: UserValidators.validatePhone,
              ),
              const SizedBox(height: 8),
              Text(
                'System-generated email: $previewEmail',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.teal,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _villageCtrl,
                decoration: const InputDecoration(
                  labelText: 'Village / Address',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Initial Login Password',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.length < 4) ? 'Min 4 characters' : null,
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  _dob == null
                      ? 'Date of Birth (Required)'
                      : 'DOB: ${_dob!.toIso8601String().split('T').first}',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _pickDate(
                  context,
                  DateTime(1995, 1, 1),
                  (d) => _dob = d,
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  _dueDate == null
                      ? 'Expected Delivery Date (Optional)'
                      : 'Due Date: ${_dueDate!.toIso8601String().split('T').first}',
                ),
                trailing: const Icon(Icons.event),
                onTap: () => _pickDate(
                  context,
                  DateTime.now().add(const Duration(days: 90)),
                  (d) => _dueDate = d,
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  _nextApptDate == null
                      ? 'Next Appointment Date (Sends Phone Reminder)'
                      : 'Next Appointment: ${_nextApptDate!.toIso8601String().split('T').first}',
                ),
                trailing: const Icon(Icons.notifications_active_outlined),
                onTap: () => _pickDate(
                  context,
                  DateTime.now().add(const Duration(days: 14)),
                  (d) => _nextApptDate = d,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _saving ? null : _submit,
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Register Mother & Schedule SMS'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
