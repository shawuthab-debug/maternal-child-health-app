import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/store.dart';
import '../widgets/helpers.dart' show logout;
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
  final _fatherNameCtrl = TextEditingController();
  final _fatherPhoneCtrl = TextEditingController();
  final _fatherOccupationCtrl = TextEditingController();

  DateTime? _dob;
  DateTime? _dueDate;
  DateTime? _nextApptDate;
  int _step = 0;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    _villageCtrl.dispose();
    _fatherNameCtrl.dispose();
    _fatherPhoneCtrl.dispose();
    _fatherOccupationCtrl.dispose();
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
        fatherName: _fatherNameCtrl.text,
        fatherPhone: _fatherPhoneCtrl.text,
        fatherOccupation: _fatherOccupationCtrl.text,
      );

      final createdUser = result['user'] as AppUser;
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Mother registered successfully. Login email: ${createdUser.email}'
            '${_nextApptDate == null ? '' : '. Appointment reminder scheduled.'}',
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

  void _nextStep() {
    if (!_formKey.currentState!.validate()) return;
    if (_dob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Select the mother's date of birth.")),
      );
      return;
    }
    setState(() => _step = 1);
  }

  @override
  Widget build(BuildContext context) {
    final previewEmail = AppUser.generateMotherEmail(
      _nameCtrl.text,
      UserValidators.normalizePhone(_phoneCtrl.text),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Register Mother'),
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
              Text(
                'Step ${_step + 1} of 2',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              if (_step == 0) ...[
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
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.primary,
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
              ] else ...[
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Father's information (optional)",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _fatherNameCtrl,
                  decoration: const InputDecoration(
                    labelText: "Father's full name",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _fatherPhoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: "Father's phone (07XXXXXXXX)",
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? null
                      : UserValidators.validatePhone(value),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _fatherOccupationCtrl,
                  decoration: const InputDecoration(
                    labelText: "Father's occupation",
                    border: OutlineInputBorder(),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    _nextApptDate == null
                        ? 'Next Appointment Date (Optional)'
                        : 'Next Appointment: ${_nextApptDate!.toIso8601String().split('T').first}',
                  ),
                  trailing: const Icon(Icons.notifications_active_outlined),
                  onTap: () => _pickDate(
                    context,
                    DateTime.now().add(const Duration(days: 14)),
                    (d) => _nextApptDate = d,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  if (_step > 0) ...[
                    OutlinedButton(
                      onPressed:
                          _saving ? null : () => setState(() => _step = 0),
                      child: const Text('Back'),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: _saving
                          ? null
                          : _step == 0
                              ? _nextStep
                              : _submit,
                      child: _saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(_step == 0 ? 'Next' : 'Register mother'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
