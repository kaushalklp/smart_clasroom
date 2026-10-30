import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/academic_options.dart';
import '../models/teacher_profile.dart';
import '../services/file_service.dart';
import '../state/app_state.dart';

/// Teacher profile management: editable name/ID/specialization/assigned
/// classes, plus a generic document upload area that accepts CSV, XLSX,
/// PDF and image files (certificates, syllabi, ID proof, photos, etc.)
class TeacherProfileScreen extends StatefulWidget {
  const TeacherProfileScreen({super.key});

  @override
  State<TeacherProfileScreen> createState() => _TeacherProfileScreenState();
}

class _TeacherProfileScreenState extends State<TeacherProfileScreen> {
  final _fileService = FileService();
  late TextEditingController _nameCtrl;
  late TextEditingController _idCtrl;
  late TextEditingController _specCtrl;
  late Set<String> _assignedClasses;

  @override
  void initState() {
    super.initState();
    final profile = context.read<AppState>().teacherProfile;
    _nameCtrl = TextEditingController(text: profile.name);
    _idCtrl = TextEditingController(text: profile.employeeId);
    _specCtrl = TextEditingController(text: profile.subjectSpecialization);
    _assignedClasses = profile.assignedClasses.toSet();
  }

  void _save() {
    final state = context.read<AppState>();
    state.updateTeacherProfile(TeacherProfile(
      name: _nameCtrl.text.trim(),
      employeeId: _idCtrl.text.trim(),
      subjectSpecialization: _specCtrl.text.trim(),
      assignedClasses: _assignedClasses.toList(),
      photoPath: state.teacherProfile.photoPath,
      documents: state.teacherProfile.documents,
    ));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved')),
    );
  }

  Future<void> _uploadDocument() async {
    final doc = await _fileService.pickTeacherDocument();
    if (doc != null && mounted) {
      context.read<AppState>().addTeacherDocument(doc);
    }
  }

  IconData _iconFor(String ext) {
    switch (ext) {
      case 'csv':
      case 'xlsx':
      case 'xls':
        return Icons.table_chart;
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image;
      default:
        return Icons.insert_drive_file;
    }
  }

  @override
  Widget build(BuildContext context) {
    final docs = context.watch<AppState>().teacherProfile.documents;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Profile'),
        actions: [IconButton(icon: const Icon(Icons.save), onPressed: _save)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _idCtrl,
            decoration: const InputDecoration(labelText: 'Employee ID', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _specCtrl,
            decoration: const InputDecoration(
              labelText: 'Subject Specialization',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Text('Assigned Classes', style: Theme.of(context).textTheme.titleMedium),
          Wrap(
            spacing: 8,
            children: kClassLevels.map((c) {
              final selected = _assignedClasses.contains(c);
              return FilterChip(
                label: Text(c),
                selected: selected,
                onSelected: (v) => setState(() {
                  v ? _assignedClasses.add(c) : _assignedClasses.remove(c);
                }),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Text('Documents', style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              TextButton.icon(
                icon: const Icon(Icons.upload),
                label: const Text('Upload'),
                onPressed: _uploadDocument,
              ),
            ],
          ),
          const Text(
            'Supports CSV, Excel (.xlsx), PDF and images (.jpg/.png)',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          if (docs.isEmpty) const Text('No documents uploaded yet.'),
          ...docs.map((d) => Card(
                child: ListTile(
                  leading: Icon(_iconFor(d.extension)),
                  title: Text(d.fileName),
                  subtitle: Text('${d.extension.toUpperCase()} • ${d.uploadedAt.toLocal()}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => context.read<AppState>().removeTeacherDocument(d),
                  ),
                ),
              )),
        ],
      ),
    );
  }
}
