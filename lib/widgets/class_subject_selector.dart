import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/academic_options.dart';
import '../state/app_state.dart';

/// Reusable pair of dropdowns (Class 5-12, Subject) bound to [AppState].
/// Used on the teacher dashboard, roster upload screen, marker generator
/// and scanner setup — every screen that needs to know "which class/
/// subject are we working with right now".
class ClassSubjectSelector extends StatelessWidget {
  final bool compact;
  const ClassSubjectSelector({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            initialValue: state.selectedClassLevel,
            decoration: const InputDecoration(
              labelText: 'Class',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            items: kClassLevels
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) {
              if (v != null) context.read<AppState>().setClassLevel(v);
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonFormField<Subject>(
            initialValue: state.selectedSubject,
            decoration: const InputDecoration(
              labelText: 'Subject',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            items: Subject.values
                .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                .toList(),
            onChanged: (v) {
              if (v != null) context.read<AppState>().setSubject(v);
            },
          ),
        ),
      ],
    );
  }
}
