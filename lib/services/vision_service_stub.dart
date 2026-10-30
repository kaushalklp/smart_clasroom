import 'dart:typed_data';
import 'package:camera/camera.dart';

class DetectedMarker {
  final int markerId;
  final String answer;
  final double angleDegrees;

  const DetectedMarker(this.markerId, this.answer, this.angleDegrees);
}

/// Browser fallback. It deliberately does not pretend to detect markers.
class VisionService {
  bool _isProcessing = false;

  bool get isProcessing => _isProcessing;

  void init() {}

  void dispose() {}

  Future<List<DetectedMarker>> processFrame(CameraImage image) async {
    return const <DetectedMarker>[];
  }

  Uint8List generateMarkerPng(int markerId) {
    throw UnsupportedError(
      'ArUco marker generation requires the native OpenCV implementation.',
    );
  }
}
