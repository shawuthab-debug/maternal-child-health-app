import 'package:flutter/material.dart';
import 'manage_users_view.dart';
import 'reports_view.dart';
import '../services/store.dart';
import '../widgets/helpers.dart';
import '../widgets/stat_card.dart';

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int _tab = 0;

  Widget _homeTab() {
    final summary = Store.adminSummary;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
                child: statCard('Users', '${Store.users.length}',
                    onTap: () => setState(() => _tab = 1))),
            Expanded(
              child: statCard(
                'Children',
                '${summary['total_children'] ?? Store.children.length}',
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: statCard(
                'Visits',
                '${summary['total_antenatal_and_growth_visits'] ?? Store.visits.length}',
              ),
            ),
            Expanded(
                child: statCard('SMS sent', '${Store.smsSent}',
                    onTap: () => setState(() => _tab = 2))),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [_homeTab(), const ManageUsersView(), const ReportsView()];
    return Scaffold(
      appBar: AppBar(
        title: Text(['Admin', 'Manage users', 'Reports'][_tab]),
        actions: [
          IconButton(
              onPressed: () => logout(context), icon: const Icon(Icons.logout)),
        ],
      ),
      body: tabs[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.people), label: 'Users'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Reports'),
        ],
      ),
    );
  }
}
