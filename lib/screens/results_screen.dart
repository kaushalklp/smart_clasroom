import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/academic_options.dart';
import '../services/file_service.dart';
import '../state/app_state.dart';

/// Post-scan results: teacher selects the correct answer, then sees
/// every roster student color-coded by correctness, plus overall
/// class accuracy. Ending the session archives it into history for
/// the analytics dashboard.
class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  final _fileService = FileService();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final session = state.currentSession;
    final roster = state.activeRoster;

    if (session == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Results')),
        body: const Center(child: Text('No active session.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Results'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Download results CSV',
            onPressed: () async {
              final rows = <List<String>>[
                ['Student ID', 'Name', 'Answer', 'Correct?'],
                for (final s in roster)
                  [
                    s.studentId,
                    s.name,
                    session.answers[s.studentId]?.answer ?? '-',
                    session.correctAnswer == null
                        ? '-'
                        : (session.answers[s.studentId]?.answer ==
                                session.correctAnswer!.label
                            ? 'Correct'
                            : 'Incorrect'),
                  ],
              ];
              await _fileService.downloadResultsCsv(
                classLevel: session.classLevel,
                subjectLabel: session.subject.label,
                rows: rows,
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text('${session.classLevel} • ${session.subject.label}',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                const Text('Correct Answer'),
                const SizedBox(height: 8),
                SegmentedButton<AnswerOption>(
                  segments: AnswerOption.values
                      .map((o) => ButtonSegment(value: o, label: Text(o.label)))
                      .toList(),
                  selected: session.correctAnswer == null ? {} : {session.correctAnswer!},
                  emptySelectionAllowed: true,
                  onSelectionChanged: (set) {
                    if (set.isNotEmpty) {
                      context.read<AppState>().setCorrectAnswer(set.first);
                    }
                  },
                ),
                if (session.correctAnswer != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    '${session.accuracyPercent.toStringAsFixed(1)}% class accuracy',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text('${session.respondedCount} of ${roster.length} responded'),
                ],
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              itemCount: roster.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final s = roster[i];
                final record = session.answers[s.studentId];
                final hasGrade = session.correctAnswer != null;
                final isCorrect = hasGrade && record?.answer == session.correctAnswer!.label;

                Color? tileColor;
                if (hasGrade && record != null) {
                  tileColor = (isCorrect ? Colors.green : Colors.red).withValues(alpha: 0.12);
                }

                return ListTile(
                  tileColor: tileColor,
                  leading: CircleAvatar(
                    backgroundColor: record == null
                        ? Colors.grey.shade300
                        : (hasGrade
                            ? (isCorrect ? Colors.green : Colors.red)
                            : Colors.blueGrey),
                    child: Text(
                      record?.answer ?? '-',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(s.name),
                  subtitle: Text('ID: ${s.studentId}'),
                  trailing: record == null
                      ? const Text('No response', style: TextStyle(color: Colors.grey))
                      : (hasGrade
                          ? Icon(isCorrect ? Icons.check_circle : Icons.cancel,
                              color: isCorrect ? Colors.green : Colors.red)
                          : null),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.icon(
                icon: const Icon(Icons.save_alt),
                label: const Text('Save Session & Finish'),
                onPressed: () {
                  context.read<AppState>().endSession();
                  // ScannerScreen used pushReplacement to get here, so a
                  // single pop returns straight to the teacher dashboard.
                  Navigator.of(context).pop();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
