import 'package:flutter/material.dart';

import '../services/store.dart';

class ReportsView extends StatelessWidget {
  const ReportsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Clinic Summary Reports')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: const Text('Total Mothers'),
              trailing: Text('${Store.mothers.length}'),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Total Children'),
              trailing: Text('${Store.children.length}'),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Total Visits'),
              trailing: Text('${Store.visits.length}'),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Total Appointments'),
              trailing: Text('${Store.appointments.length}'),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Total Phone Reminders'),
              trailing: Text('${Store.reminders.length}'),
            ),
          ),
        ],
      ),
    );
  }
}