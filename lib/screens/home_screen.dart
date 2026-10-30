import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/academic_options.dart';
import '../state/app_state.dart';
import 'teacher_dashboard_screen.dart';
import 'student_dashboard_screen.dart';

/// Entry point: choose Teacher or Student role, then route into the
/// matching dashboard.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.fact_check_rounded, size: 72, color: Color(0xFF2E6AE8)),
                const SizedBox(height: 16),
                Text('Smart Classroom Assessment',
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center),
                const SizedBox(height: 8),
                const Text(
                  'Scan answer cards, grade instantly, track progress.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: 280,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.school),
                    label: const Text('Continue as Teacher'),
                    onPressed: () {
                      context.read<AppState>().setRole(UserRole.teacher);
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const TeacherDashboardScreen(),
                      ));
                    },
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: 280,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.person),
                    label: const Text('Continue as Student'),
                    onPressed: () {
                      context.read<AppState>().setRole(UserRole.student);
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const StudentDashboardScreen(),
                      ));
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
