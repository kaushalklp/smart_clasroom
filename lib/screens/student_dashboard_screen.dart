import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';

/// Student-facing view: enter their Student ID once, then see their own
/// answer history and accuracy across every session they appeared in,
/// without exposing the rest of the class's data.
class StudentDashboardScreen extends StatefulWidget {
  const StudentDashboardScreen({super.key});

  @override
  State<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen> {
  final _idController = TextEditingController();
  String? _lookupId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final sessions = _lookupId == null ? [] : state.sessionsForStudent(_lookupId!);

    return Scaffold(
      appBar: AppBar(title: const Text('Student Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _idController,
                    decoration: const InputDecoration(
                      labelText: 'Your Student ID',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: () => setState(() => _lookupId = _idController.text.trim()),
                  child: const Text('View'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (_lookupId != null)
              Expanded(
                child: sessions.isEmpty
                    ? const Center(child: Text('No recorded answers for this ID yet.'))
                    : ListView.separated(
                        itemCount: sessions.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final s = sessions[i];
                          final record = s.answers[_lookupId];
                          final graded = s.correctAnswer != null;
                          final correct = graded && record?.answer == s.correctAnswer!.label;
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: !graded
                                    ? Colors.blueGrey
                                    : (correct ? Colors.green : Colors.red),
                                child: Text(record?.answer ?? '-',
                                    style: const TextStyle(color: Colors.white)),
                              ),
                              title: Text('${s.classLevel} • ${s.subject.label}'),
                              subtitle: Text(s.questionLabel),
                              trailing: graded
                                  ? Icon(correct ? Icons.check_circle : Icons.cancel,
                                      color: correct ? Colors.green : Colors.red)
                                  : const Text('Pending'),
                            ),
                          );
                        },
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
