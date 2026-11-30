import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/store.dart';

class MotherHome extends StatefulWidget {
  const MotherHome({super.key});

  @override
  State<MotherHome> createState() => _MotherHomeState();
}

class _MotherHomeState extends State<MotherHome> {
  bool _loading = false;

  Future<void> _refresh() async {
    setState(() => _loading = true);
    try {
      await Store.syncFromBackend();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Store.current;
    if (user == null || user.role != UserRole.mother) {
      return const Scaffold(
        body: Center(child: Text('Mother access only.')),
      );
    }

    final myProfile =
        Store.mothers.isNotEmpty ? Store.mothers.first : <String, dynamic>{};
    final myChildren = Store.children;
    final myAppointments = Store.appointments;
    final myReminders = Store.reminders;

    return Scaffold(
      appBar: AppBar(
        title: Text('My Health • ${user.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _refresh,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.person),
                title: Text(user.name),
                subtitle: Text(
                  'Phone: ${user.phone}\n'
                  'Email: ${user.email}\n'
                  'Village: ${myProfile['village'] ?? 'Not set'}',
                ),
                isThreeLine: true,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'My Child(ren)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            if (myChildren.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('No child record linked to your account yet.'),
              )
            else
              ...myChildren.map(
                (c) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.child_care),
                    title: Text('${c['name'] ?? 'Child'}'),
                    subtitle: Text(
                      'DOB: ${c['dob'] ?? '-'} • Sex: ${c['sex'] ?? '-'}',
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            const Text(
              'My Upcoming Appointments',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            if (myAppointments.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('No appointments scheduled.'),
              )
            else
              ...myAppointments.map(
                (a) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.event_available),
                    title: Text('${a['type'] ?? 'Clinic'} • ${a['appt_date'] ?? ''}'),
                    subtitle: Text('Status: ${a['status'] ?? 'Pending'}'),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            const Text(
              'My Phone SMS Reminders',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            if (myReminders.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('No SMS reminders scheduled.'),
              )
            else
              ...myReminders.map(
                (r) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.sms_outlined),
                    title: Text('${r['message'] ?? ''}'),
                    subtitle: Text(
                      'Send Date: ${r['send_date'] ?? ''} • '
                      'Sent: ${(r['sent'] == true) ? 'Yes' : 'Scheduled'}',
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}