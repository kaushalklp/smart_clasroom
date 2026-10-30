import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';
import '../services/file_service.dart';
import '../services/vision_service.dart';
import '../state/app_state.dart';

/// Generates one ArUco marker per roster entry (marker ID == roster
/// index, matching `AppState.studentForMarkerId`) so each student's
/// printed card is wired to their identity. Teachers can export/share
/// individual markers for printing.
class MarkerGeneratorScreen extends StatefulWidget {
  const MarkerGeneratorScreen({super.key});

  @override
  State<MarkerGeneratorScreen> createState() => _MarkerGeneratorScreenState();
}

class _MarkerGeneratorScreenState extends State<MarkerGeneratorScreen> {
  final _vision = VisionService()..init();
  final _fileService = FileService();

  @override
  void dispose() {
    _vision.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
  return Scaffold(
    appBar: AppBar(title: const Text('Student Answer Cards')),
    body: const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Printable ArUco card generation currently requires '
          'the native app.',
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}
    final roster = context.watch<AppState>().activeRoster;

    return Scaffold(
      appBar: AppBar(title: const Text('Student Answer Cards')),
      body: roster.isEmpty
          ? const Center(child: Text('Upload a roster first to generate cards.'))
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              itemCount: roster.length,
              itemBuilder: (context, markerId) {
                final student = roster[markerId];
                final pngBytes = _vision.generateMarkerPng(markerId);
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        Expanded(child: Image.memory(pngBytes, gaplessPlayback: true)),
                        const SizedBox(height: 4),
                        Text(student.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('ID: ${student.studentId}  •  #$markerId',
                            style: const TextStyle(fontSize: 11)),
                        IconButton(
                          icon: const Icon(Icons.ios_share, size: 18),
                          onPressed: () => _fileService.downloadMarkerPng(pngBytes, markerId),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
