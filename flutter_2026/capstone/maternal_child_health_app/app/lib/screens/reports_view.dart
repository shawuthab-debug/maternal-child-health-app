import 'package:flutter/material.dart';

import '../services/store.dart';

class ReportsView extends StatelessWidget {
  const ReportsView({super.key});

  @override
  Widget build(BuildContext context) {
    final summary = Store.adminSummary;
    final appointments = summary['appointments'] as Map<String, dynamic>? ?? {};
    final vaccinations = summary['vaccinations'] as Map<String, dynamic>? ?? {};
    return Scaffold(
      appBar: AppBar(title: const Text('Clinic Summary Reports')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: const Text('Total Mothers'),
              trailing: Text(
                '${summary['total_mothers'] ?? Store.mothers.length}',
              ),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Total Children'),
              trailing: Text(
                '${summary['total_children'] ?? Store.children.length}',
              ),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Total Visits'),
              trailing: Text(
                '${summary['total_antenatal_and_growth_visits'] ?? Store.visits.length}',
              ),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Total Appointments'),
              trailing: Text(
                '${appointments['total'] ?? Store.appointments.length}',
              ),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Total Health Workers'),
              trailing: Text('${summary['total_health_workers'] ?? 0}'),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Total Vaccinations'),
              trailing: Text('${vaccinations['total'] ?? 0}'),
            ),
          ),
        ],
      ),
    );
  }
}
