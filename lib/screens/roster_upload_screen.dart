import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/file_service.dart';
import '../state/app_state.dart';
import '../widgets/class_subject_selector.dart';

/// Upload (CSV or XLSX) and manage the student roster for the currently
/// selected class. Supports download/export of the roster too.
class RosterUploadScreen extends StatefulWidget {
  const RosterUploadScreen({super.key});

  @override
  State<RosterUploadScreen> createState() => _RosterUploadScreenState();
}

class _RosterUploadScreenState extends State<RosterUploadScreen> {
  final _fileService = FileService();
  bool _busy = false;
  String? _error;

  Future<void> _upload() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final students = await _fileService.pickAndParseRoster();
      if (students != null && mounted) {
        final state = context.read<AppState>();
        state.setRoster(state.selectedClassLevel, students);
      }
    } catch (e) {
      _error = 'Could not parse that file. Expected columns: Student ID, Name.';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _download() async {
    final state = context.read<AppState>();
    await _fileService.downloadRosterAsCsv(state.activeRoster, state.selectedClassLevel);
  }

  @override
  Widget build(BuildContext context) {
    final roster = context.watch<AppState>().activeRoster;

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Roster')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ClassSubjectSelector(),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    icon: const Icon(Icons.upload_file),
                    label: Text(_busy ? 'Uploading...' : 'Upload CSV / XLSX'),
                    onPressed: _busy ? null : _upload,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.download),
                    label: const Text('Download Roster'),
                    onPressed: roster.isEmpty ? null : _download,
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 16),
            Text('${roster.length} students', style: Theme.of(context).textTheme.titleMedium),
            const Divider(),
            Expanded(
              child: roster.isEmpty
                  ? const Center(child: Text('No roster uploaded for this class yet.'))
                  : ListView.separated(
                      itemCount: roster.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final s = roster[i];
                        return ListTile(
                          leading: CircleAvatar(child: Text('${i}')), // marker ID = index
                          title: Text(s.name),
                          subtitle: Text('ID: ${s.studentId}  •  Marker #$i'),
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
