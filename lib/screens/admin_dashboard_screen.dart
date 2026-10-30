
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import 'login_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () {
              appState.setRole(null);
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute<void>(
                  builder: (_) => const LoginScreen(),
                ),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Card(
            child: ListTile(
              leading: Icon(Icons.admin_panel_settings, size: 36),
              title: Text('Welcome, Administrator'),
              subtitle: Text(
                'Smart Classroom Assessment demonstration',
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.class_outlined),
              title: const Text('Classes with uploaded rosters'),
              trailing: Text('${appState.rosterClassCount}'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.groups_outlined),
              title: const Text('Students across all rosters'),
              trailing: Text('${appState.totalRosterStudents}'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.assessment_outlined),
              title: const Text('Assessment sessions'),
              trailing: Text('${appState.sessionHistory.length}'),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Demo administrator view. Server-backed authentication, '
            'user management, and production permissions are not '
            'implemented yet.',
          ),
        ],
      ),
    );
  }
}
