import 'package:flutter/material.dart';

import '../models/auth_session.dart';
import '../services/api_service.dart';
import '../services/store.dart';
import '../widgets/helpers.dart' show logout;
import '../widgets/growth_chart.dart';
import '../widgets/immunization_schedule_chart.dart';
import 'immunization_screen.dart';

class PatientRecordScreen extends StatelessWidget {
  final Map<String, dynamic> mother;
  final List<Map<String, dynamic>> children;
  final ApiService apiService;
  final AuthSession session;
  final int? selectedChildId;

  const PatientRecordScreen({
    super.key,
    required this.mother,
    required this.children,
    required this.apiService,
    required this.session,
    this.selectedChildId,
  });

  @override
  Widget build(BuildContext context) {
    final visibleChildren = selectedChildId == null
        ? children
        : children.where((child) => child['id'] == selectedChildId).toList();
    final visibleVisits = Store.visits
        .where(
          (visit) =>
              visit['mother_id'] == mother['id'] &&
              (selectedChildId == null || visit['child_id'] == selectedChildId),
        )
        .toList()
      ..sort((a, b) => (b['visit_date']?.toString() ?? '')
          .compareTo(a['visit_date']?.toString() ?? ''));

    return Scaffold(
      appBar: AppBar(
        title: Text(mother['name']?.toString() ?? 'Child record'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            onPressed: () => logout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (mother.isNotEmpty)
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.pregnant_woman),
                    ),
                    title: Text(mother['name']?.toString() ?? 'Mother'),
                    subtitle: Text(
                      '${mother['phone'] ?? 'No phone'} • '
                      '${mother['village'] ?? 'No village'}',
                    ),
                  ),
                  _detailRow('Date of birth', mother['dob']),
                  _detailRow('Due date', mother['due_date']),
                  _detailRow("Father's name", mother['father_name']),
                  _detailRow("Father's phone", mother['father_phone']),
                  _detailRow(
                      "Father's occupation", mother['father_occupation']),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Text('Clinic visits', style: Theme.of(context).textTheme.titleLarge),
          if (visibleVisits.isEmpty)
            const Card(
              child: ListTile(title: Text('No clinic visits recorded.')),
            )
          else
            ...visibleVisits.map((visit) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.medical_services_outlined),
                    title: Text('Visit on ${visit['visit_date'] ?? '—'}'),
                    subtitle: Text(
                      [
                        if (visit['weight'] != null)
                          'Weight: ${visit['weight']} kg',
                        if (visit['height_cm'] != null)
                          'Height: ${visit['height_cm']} cm',
                        if ((visit['bp']?.toString() ?? '').isNotEmpty)
                          'BP: ${visit['bp']}',
                        if ((visit['notes']?.toString() ?? '').isNotEmpty)
                          visit['notes'].toString(),
                      ].join(' • '),
                    ),
                  ),
                )),
          const SizedBox(height: 12),
          Text('Children', style: Theme.of(context).textTheme.titleLarge),
          if (visibleChildren.isEmpty)
            const Card(
              child: ListTile(title: Text('No child records found.')),
            ),
          ...visibleChildren.map((child) => Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.child_care)),
                  title: Text(child['name']?.toString() ?? 'Child'),
                  subtitle: Text(
                    'Born ${child['dob'] ?? '—'} • ${child['sex'] ?? ''}'
                    '${child['birth_weight'] == null ? '' : ' • ${child['birth_weight']} kg'}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ChildRecordScreen(
                        child: child,
                        mother: mother,
                        apiService: apiService,
                        session: session,
                      ),
                    ),
                  ),
                ),
              )),
        ],
      ),
    );
  }

  Widget _detailRow(String label, dynamic value) => ListTile(
        dense: true,
        title: Text(label),
        subtitle: Text(
          value == null || value.toString().isEmpty
              ? 'Not recorded'
              : value.toString(),
        ),
      );
}

class ChildRecordScreen extends StatelessWidget {
  final Map<String, dynamic> child;
  final Map<String, dynamic> mother;
  final ApiService apiService;
  final AuthSession session;

  const ChildRecordScreen({
    super.key,
    required this.child,
    required this.mother,
    required this.apiService,
    required this.session,
  });

  @override
  Widget build(BuildContext context) {
    final childId = child['id'];
    final vaccines = Store.vaccinations
        .where((record) => record['child_id'] == childId)
        .toList()
      ..sort((a, b) => (a['date_due']?.toString() ?? '')
          .compareTo(b['date_due']?.toString() ?? ''));
    final visits = Store.visits
        .where((record) => record['child_id'] == childId)
        .toList()
      ..sort((a, b) => (b['visit_date']?.toString() ?? '')
          .compareTo(a['visit_date']?.toString() ?? ''));
    final isWorker = session.role == 'health_worker';

    return Scaffold(
      appBar: AppBar(
        title: Text(child['name']?.toString() ?? 'Child record'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            onPressed: () => logout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                _detailRow('Mother', mother['name']),
                _detailRow('Date of birth', child['dob']),
                _detailRow('Sex', child['sex']),
                _detailRow('Birth weight (kg)', child['birth_weight']),
              ],
            ),
          ),
          const SizedBox(height: 12),
          growthChart(context, childId as int?),
          const SizedBox(height: 12),
          Text('Clinic visits', style: Theme.of(context).textTheme.titleLarge),
          if (visits.isEmpty)
            const Card(
              child: ListTile(title: Text('No clinic visits recorded.')),
            )
          else
            ...visits.map((visit) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.medical_services_outlined),
                    title: Text('Visit on ${visit['visit_date'] ?? '—'}'),
                    subtitle: Text(
                      [
                        if (visit['weight'] != null)
                          'Weight: ${visit['weight']} kg',
                        if (visit['height_cm'] != null)
                          'Height: ${visit['height_cm']} cm',
                        if ((visit['bp']?.toString() ?? '').isNotEmpty)
                          'BP: ${visit['bp']}',
                        if ((visit['notes']?.toString() ?? '').isNotEmpty)
                          visit['notes'].toString(),
                      ].join(' • '),
                    ),
                  ),
                )),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Immunization chart',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              if (isWorker)
                IconButton.filledTonal(
                  tooltip: 'Add vaccine record',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ImmunizationScreen(
                        initialChildId: childId as int?,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.add),
                ),
            ],
          ),
          ImmunizationScheduleChart(
            child: child,
            vaccinations: vaccines,
          ),
          if (vaccines.isEmpty)
            const Card(
              child: ListTile(title: Text('No immunization records yet.')),
            )
          else
            ...vaccines.map((record) {
              final given = record['date_given'];
              final isGiven =
                  record['status']?.toString().toLowerCase() == 'given';
              return Card(
                child: ListTile(
                  leading: Icon(
                    isGiven ? Icons.check_circle : Icons.vaccines,
                    color: isGiven
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.tertiary,
                  ),
                  title: Text(record['vaccine']?.toString() ?? 'Vaccine'),
                  subtitle: Text(
                    'Due ${record['date_due'] ?? '—'}'
                    '${given == null ? '' : ' • Given $given'}',
                  ),
                  trailing: Text(record['status']?.toString() ?? 'Pending'),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _detailRow(String label, dynamic value) => ListTile(
        dense: true,
        title: Text(label),
        subtitle: Text(value?.toString() ?? 'Not recorded'),
      );
}
