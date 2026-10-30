import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/academic_options.dart';
import '../services/vision_service.dart';
import '../state/app_state.dart';
import 'results_screen.dart';
import 'package:flutter/foundation.dart';
/// Full-screen live scanner. Streams camera frames through
/// [VisionService], which decodes any visible ArUco markers and their
/// rotation-derived answer, then writes results straight into the
/// active [QuizSession] via [AppState.recordAnswer].
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  CameraController? _controller;
  final _vision = VisionService()..init();
  List<DetectedMarker> _lastDetections = [];
  bool _starting = true;
  String? _error;

  @override
  
void initState() {
  super.initState();

  if (!kIsWeb) {
    _startCamera();
  } else {
    _starting = false;
    _error = 'Live ArUco scanning is not available in the web demo yet.';
  }
}

  Future<void> _startCamera() async {
    try {
      final cameras = await availableCameras();
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        back,
        ResolutionPreset.medium, // enough resolution for marker decoding,
        // kept modest so the Y-plane conversion + detection stays real-time
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await controller.initialize();
      await controller.startImageStream(_onFrame);
      if (!mounted) return;
      setState(() {
        _controller = controller;
        _starting = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Camera unavailable: $e';
        _starting = false;
      });
    }
  }

  /// Called for every frame from `startImageStream`. The
  /// [VisionService] itself drops overlapping frames, so this callback
  /// can be invoked faster than processing completes without piling
  /// up work.
  void _onFrame(CameraImage image) async {
    final detections = await _vision.processFrame(image);
    if (detections.isEmpty || !mounted) return;

    final state = context.read<AppState>();
    for (final d in detections) {
      final student = state.studentForMarkerId(d.markerId);
      if (student == null) continue; // marker not on current roster
      state.recordAnswer(
        studentId: student.studentId,
        studentName: student.name,
        answer: d.answer,
      );
    }
    if (mounted) setState(() => _lastDetections = detections);
  }

  Future<void> _endScan() async {
    await _controller?.stopImageStream();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const ResultsScreen()),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    _vision.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
  return Scaffold(
    appBar: AppBar(title: const Text('Answer Scanner')),
    body: const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Live ArUco scanning requires the native app. '
          'You can continue using the Smart Classroom web demo '
          'for login, dashboards, and other supported features.',
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}
    final state = context.watch<AppState>();
    final session = state.currentSession;
    final rosterSize = state.activeRoster.length;
    final answered = session?.respondedCount ?? 0;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_controller != null && _controller!.value.isInitialized)
            CameraPreview(_controller!)
          else
            Center(
              child: _error != null
                  ? Text(_error!, style: const TextStyle(color: Colors.white))
                  : (_starting
                      ? const CircularProgressIndicator()
                      : const Text('Camera not ready', style: TextStyle(color: Colors.white))),
            ),

          // --- Top overlay: progress ---
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                color: Colors.black54,
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${session?.classLevel ?? ''} • ${session?.subject.label ?? ''}',
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                          Text(
                            '$answered / $rosterSize answered',
                            style: const TextStyle(
                                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: rosterSize == 0 ? 0 : answered / rosterSize,
                              minHeight: 6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // --- Live detection chips ---
          if (_lastDetections.isNotEmpty)
            Positioned(
              bottom: 100,
              left: 16,
              right: 16,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _lastDetections.map((d) {
                  return Chip(
                    backgroundColor: Colors.greenAccent.withValues(alpha: 0.9),
                    label: Text('Marker #${d.markerId} → ${d.answer}'),
                  );
                }).toList(),
              ),
            ),

          // --- End scan button ---
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: SafeArea(
              top: false,
              child: FilledButton.icon(
                icon: const Icon(Icons.stop_circle_outlined),
                label: const Text('End Scan & View Results'),
                onPressed: _endScan,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
