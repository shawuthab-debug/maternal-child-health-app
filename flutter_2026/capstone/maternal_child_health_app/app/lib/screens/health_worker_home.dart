import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/store.dart';
import 'register_child_screen.dart';
import 'register_screen.dart';

class HealthWorkerHome extends StatelessWidget {
  const HealthWorkerHome({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Store.current;
    return Scaffold(
      appBar: AppBar(
        title: Text('Clinic Desk • ${user?.name ?? 'Staff'}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: const Text('Mothers Registered'),
              trailing: Text('${Store.mothers.length}'),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Children Registered'),
              trailing: Text('${Store.children.length}'),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Scheduled Appointments'),
              trailing: Text('${Store.appointments.length}'),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Phone SMS Reminders'),
              trailing: Text('${Store.reminders.length}'),
            ),
          ),
          const SizedBox(height: 16),
          if (user?.role == UserRole.worker || user?.role == UserRole.admin)
            ElevatedButton.icon(
              icon: const Icon(Icons.person_add),
              label: const Text('Register Mother & Schedule SMS'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                );
              },
            ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            icon: const Icon(Icons.child_care),
            label: const Text('Register Child'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RegisterChildScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}