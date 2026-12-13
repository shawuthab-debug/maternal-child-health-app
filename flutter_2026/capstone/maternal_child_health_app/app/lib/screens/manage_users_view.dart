import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/api_service.dart';
import '../services/store.dart';

class ManageUsersView extends StatefulWidget {
  final Future<void> Function() onChanged;

  const ManageUsersView({super.key, required this.onChanged});

  @override
  State<ManageUsersView> createState() => _ManageUsersViewState();
}

class _ManageUsersViewState extends State<ManageUsersView> {
  final Set<int> _busyUsers = {};

  Future<void> _refresh() async {
    try {
      await widget.onChanged();
    } catch (error) {
      if (mounted) _showMessage('Could not refresh accounts: $error');
    }
  }

  Future<void> _setActive(AppUser user, bool active) async {
    final id = user.id;
    if (id == null) return;
    setState(() => _busyUsers.add(id));
    try {
      await ApiService.put('/admin/users/$id', {'is_active': active});
      await _refresh();
      if (mounted) {
        _showMessage(
          '${user.name} ${active ? 'reactivated' : 'deactivated'}.',
        );
      }
    } catch (error) {
      if (mounted) _showMessage('Could not update account: $error');
    } finally {
      if (mounted) setState(() => _busyUsers.remove(id));
    }
  }

  Future<void> _deleteWorker(AppUser user) async {
    final id = user.id;
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permanently remove health worker?'),
        content: Text(
          'Remove ${user.name} permanently? Workers linked to clinical history '
          'cannot be deleted; deactivate them instead to preserve records.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _busyUsers.add(id));
    try {
      await ApiService.delete('/admin/users/$id');
      await _refresh();
      if (mounted) _showMessage('${user.name} removed.');
    } catch (error) {
      if (mounted) _showMessage('Could not remove health worker: $error');
    } finally {
      if (mounted) setState(() => _busyUsers.remove(id));
    }
  }

  Future<void> _createWorker() async {
    final controllers = List.generate(7, (_) => TextEditingController());
    final formKey = GlobalKey<FormState>();
    var saving = false;
    String? errorMessage;

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Register health worker'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _workerField(controllers[0], 'Full name'),
                    _workerField(controllers[1], 'Work email'),
                    _workerField(
                      controllers[2],
                      'Phone (07XXXXXXXX)',
                      keyboardType: TextInputType.phone,
                    ),
                    _workerField(controllers[3], 'Staff ID'),
                    _workerField(controllers[4], 'Facility / clinic'),
                    _workerField(
                      controllers[5],
                      'Responsibilities',
                      maxLines: 2,
                    ),
                    _workerField(
                      controllers[6],
                      'Initial password',
                      obscureText: true,
                    ),
                    if (errorMessage != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          errorMessage!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed:
                  saving ? null : () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() {
                        saving = true;
                        errorMessage = null;
                      });
                      try {
                        await ApiService.post('/admin/health-workers', {
                          'name': controllers[0].text.trim(),
                          'email': controllers[1].text.trim(),
                          'phone': controllers[2].text.trim(),
                          'staff_id': controllers[3].text.trim(),
                          'facility': controllers[4].text.trim(),
                          'responsibilities': controllers[5].text.trim(),
                          'password': controllers[6].text,
                        });
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext, true);
                        }
                      } catch (error) {
                        setDialogState(() {
                          saving = false;
                          errorMessage = error.toString();
                        });
                      }
                    },
              child: saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Create account'),
            ),
          ],
        ),
      ),
    );

    for (final controller in controllers) {
      controller.dispose();
    }
    if (created == true && mounted) {
      await _refresh();
      if (mounted) _showMessage('Health worker registered successfully.');
    }
  }

  Widget _workerField(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    int maxLines = 1,
    bool obscureText = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: obscureText ? 1 : maxLines,
        obscureText: obscureText,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) =>
            value == null || value.trim().isEmpty ? 'Enter $label' : null,
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final workers =
        Store.users.where((user) => user.role == UserRole.worker).toList();
    final mothers =
        Store.users.where((user) => user.role == UserRole.mother).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton.icon(
          onPressed: _createWorker,
          icon: const Icon(Icons.person_add_alt_1),
          label: const Text('Register health worker'),
        ),
        const SizedBox(height: 16),
        Text('Health workers', style: Theme.of(context).textTheme.titleLarge),
        if (workers.isEmpty)
          const Card(child: ListTile(title: Text('No health workers found.')))
        else
          ...workers.map((user) => _accountCard(user, canDelete: true)),
        const SizedBox(height: 20),
        Text('Mother accounts', style: Theme.of(context).textTheme.titleLarge),
        const Text(
            'Deactivation preserves clinical records and can be reversed.'),
        if (mothers.isEmpty)
          const Card(child: ListTile(title: Text('No mother accounts found.')))
        else
          ...mothers.map((user) => _accountCard(user)),
      ],
    );
  }

  Widget _accountCard(AppUser user, {bool canDelete = false}) {
    final id = user.id;
    final busy = id != null && _busyUsers.contains(id);
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(
            user.role == UserRole.worker
                ? Icons.medical_services_outlined
                : Icons.pregnant_woman,
          ),
        ),
        title: Text(user.name),
        subtitle: Text('${user.email} • ${user.phone}'),
        isThreeLine: false,
        trailing: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (busy)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Switch(
                value: user.active,
                onChanged:
                    id == null ? null : (value) => _setActive(user, value),
              ),
            if (canDelete)
              IconButton(
                tooltip: 'Permanently remove',
                onPressed: busy ? null : () => _deleteWorker(user),
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
      ),
    );
  }
}
