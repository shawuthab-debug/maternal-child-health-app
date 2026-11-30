import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/store.dart';

class ManageUsersView extends StatefulWidget {
  const ManageUsersView({super.key});

  @override
  State<ManageUsersView> createState() => _ManageUsersViewState();
}

class _ManageUsersViewState extends State<ManageUsersView> {
  bool _refreshing = false;

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    try {
      await Store.syncFromBackend();
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  String _roleLabel(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.worker:
        return 'Health Worker';
      case UserRole.mother:
        return 'Mother';
    }
  }

  @override
  Widget build(BuildContext context) {
    final users = Store.users;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage System Users'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshing ? null : _refresh,
          ),
        ],
      ),
      body: users.isEmpty
          ? const Center(child: Text('No users found in backend.'))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: users.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final u = users[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        u.name.isNotEmpty ? u.name[0].toUpperCase() : '?',
                      ),
                    ),
                    title: Text(u.name),
                    subtitle: Text(
                      '${_roleLabel(u.role)} • ${u.phone}\n${u.email}',
                    ),
                    isThreeLine: true,
                    trailing: Switch(
                      value: u.active,
                      onChanged: (v) => setState(() => u.active = v),
                    ),
                  ),
                );
              },
            ),
    );
  }
}