import 'package:flutter/material.dart';

import '../services/store.dart';

class MotherProfileScreen extends StatelessWidget {
  const MotherProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Store.current;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('Not signed in.')));
    }

    final profile =
        Store.mothers.isNotEmpty ? Store.mothers.first : <String, dynamic>{};

    return Scaffold(
      appBar: AppBar(title: const Text('Mother Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Role: ${user.role.value}'),
                  Text('Phone: ${user.phone}'),
                  Text('Email: ${user.email}'),
                  Text('Village: ${profile['village'] ?? 'Not recorded'}'),
                  Text('Date of Birth: ${profile['dob'] ?? 'Not recorded'}'),
                  Text('Expected Due Date: ${profile['due_date'] ?? 'Not recorded'}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}