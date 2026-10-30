import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/academic_options.dart';
import '../state/app_state.dart';

/// Teacher-facing analysis dashboard: accuracy by subject across all
/// completed sessions, plus a scrollable history list.
class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final bySubject = state.accuracyBySubject();
    final history = state.sessionHistory.reversed.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Analysis & Results')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Accuracy by Subject', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          SizedBox(
            height: 220,
            child: bySubject.isEmpty
                ? const Center(child: Text('No graded sessions yet.'))
                : BarChart(
                    BarChartData(
                      maxY: 100,
                      barGroups: [
                        for (final entry in bySubject.entries)
                          BarChartGroupData(
                            x: Subject.values.indexOf(entry.key),
                            barRods: [
                              BarChartRodData(toY: entry.value, width: 18, color: Colors.blue),
                            ],
                          ),
                      ],
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final subject = Subject.values[value.toInt()];
                              return Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(subject.label.split(' ').first,
                                    style: const TextStyle(fontSize: 10)),
                              );
                            },
                          ),
                        ),
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: true, reservedSize: 32),
                        ),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 24),
          Text('Session History', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (history.isEmpty) const Text('No sessions recorded yet.'),
          ...history.map((s) => Card(
                child: ListTile(
                  title: Text('${s.classLevel} • ${s.subject.label} • ${s.questionLabel}'),
                  subtitle: Text(
                    '${s.respondedCount} responses'
                    '${s.correctAnswer != null ? ' • ${s.accuracyPercent.toStringAsFixed(1)}% accuracy' : ' • not graded'}',
                  ),
                  trailing: Text(
                    '${s.createdAt.hour.toString().padLeft(2, '0')}:'
                    '${s.createdAt.minute.toString().padLeft(2, '0')}',
                  ),
                ),
              )),
        ],
      ),
    );
  }
}
