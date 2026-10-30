import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../widgets/class_subject_selector.dart';
import 'roster_upload_screen.dart';
import 'marker_generator_screen.dart';
import 'scanner_screen.dart';
import 'teacher_profile_screen.dart';
import 'analytics_screen.dart';

/// Teacher's home base: pick class/subject, jump into roster management,
/// marker printing, live scanning, or the analytics/results history.
class TeacherDashboardScreen extends StatelessWidget {
  const TeacherDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final roster = state.activeRoster;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.manage_accounts),
            tooltip: 'Manage profile & documents',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const TeacherProfileScreen(),
            )),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Welcome, ${state.teacherProfile.name.isEmpty ? "Teacher" : state.teacherProfile.name}',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          const ClassSubjectSelector(),
          const SizedBox(height: 20),
          _StatRow(roster: roster.length, sessions: state.sessionHistory.length),
          const SizedBox(height: 24),
          _DashboardTile(
            icon: Icons.upload_file,
            title: 'Manage Roster',
            subtitle: roster.isEmpty
                ? 'No roster uploaded for ${state.selectedClassLevel}'
                : '${roster.length} students loaded',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const RosterUploadScreen(),
            )),
          ),
          _DashboardTile(
            icon: Icons.qr_code_2,
            title: 'Generate & Print Markers',
            subtitle: 'Create ArUco answer cards for this class',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const MarkerGeneratorScreen(),
            )),
          ),
          _DashboardTile(
            icon: Icons.camera_alt,
            title: 'Start Live Scan',
            subtitle: 'Scan cards and collect answers in real time',
            enabled: roster.isNotEmpty,
            onTap: () {
              context.read<AppState>().startNewSession();
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const ScannerScreen(),
              ));
            },
          ),
          _DashboardTile(
            icon: Icons.bar_chart,
            title: 'Analysis & Results',
            subtitle: 'Accuracy trends, history, exports',
            enabled: state.sessionHistory.isNotEmpty,
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const AnalyticsScreen(),
            )),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final int roster;
  final int sessions;
  const _StatRow({required this.roster, required this.sessions});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _StatCard(label: 'Roster size', value: '$roster')),
        const SizedBox(width: 12),
        Expanded(child: _StatCard(label: 'Sessions run', value: '$sessions')),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(value, style: Theme.of(context).textTheme.headlineMedium),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _DashboardTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool enabled;

  const _DashboardTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(child: Icon(icon)),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        enabled: enabled,
        onTap: enabled ? onTap : null,
      ),
    );
  }
}
