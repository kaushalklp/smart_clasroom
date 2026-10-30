import 'dart:math';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:opencv_dart/opencv_dart.dart' as cv;

/// Result of processing a single camera frame: zero or more detected
/// markers, each already resolved to a marker ID + computed answer.
class DetectedMarker {
  final int markerId;
  final String answer; // 'A' | 'B' | 'C' | 'D'
  final double angleDegrees; // raw angle, kept for debugging/overlay
  const DetectedMarker(this.markerId, this.answer, this.angleDegrees);
}

/// Wraps OpenCV's ArUco detector and all the YUV420 -> Mat plumbing
/// needed to feed it frames from `camera`'s `startImageStream`.
///
/// Usage:
///   final vision = VisionService()..init();
///   controller.startImageStream((image) => vision.processFrame(image));
///   ...
///   vision.dispose();
class VisionService {
  late final cv.ArucoDictionary _dictionary;
  late final cv.ArucoDetectorParameters _params;
  late final cv.ArucoDetector _detector;

  /// Guards against overlapping frame processing: `startImageStream`
  /// delivers frames faster than a full detect-and-decode pass can run
  /// on most devices, so we drop any frame that arrives while the
  /// previous one is still being processed rather than queueing them.
  bool _isProcessing = false;
  bool get isProcessing => _isProcessing;

  void init() {
    // DICT_4X4_50: 50 unique 4x4-bit markers — plenty for a classroom
    // roster and fast to decode, matching the markers we generate for
    // printing in MarkerGeneratorScreen.
    _dictionary =
        cv.ArucoDictionary.predefined(cv.PredefinedDictionaryType.DICT_4X4_50);
    _params = cv.ArucoDetectorParameters.empty();
    _detector = cv.ArucoDetector.create(_dictionary, _params);
  }

  void dispose() {
    _detector.dispose();
  }

  /// Processes one [CameraImage] from `startImageStream`.
  ///
  /// Returns the list of markers detected in this frame, each already
  /// mapped to an answer via [_angleToAnswer]. Returns an empty list
  /// (without doing any work) if a previous call is still running.
  Future<List<DetectedMarker>> processFrame(CameraImage image) async {
    if (_isProcessing) return const [];
    _isProcessing = true;
    try {
      final mat = _yPlaneToMat(image);
      try {
        final (corners, ids, _) = _detector.detectMarkers(mat);
        final results = <DetectedMarker>[];
        for (var i = 0; i < ids.length; i++) {
          final markerCorners = corners[i]; // 4 points: TL, TR, BR, BL
          final angle = _topEdgeAngleDegrees(markerCorners);
          final answer = _angleToAnswer(angle);
          if (answer != null) {
            results.add(DetectedMarker(ids[i], answer, angle));
          }
        }
        return results;
      } finally {
        mat.dispose();
      }
    } finally {
      _isProcessing = false;
    }
  }

  // -----------------------------------------------------------------
  // YUV420 -> single-channel luminance Mat
  // -----------------------------------------------------------------
  //
  // `camera`'s Android/iOS image stream delivers frames as YUV420
  // (three planes: Y, U, V). ArUco detection only needs grayscale
  // intensity, which is exactly the Y (luma) plane — so instead of
  // converting the whole frame to RGB and then to gray (wasteful),
  // we read the Y plane directly and wrap its bytes in an 8-bit,
  // 1-channel (CV_8UC1) Mat. This is the cheapest possible path from
  // camera frame to something ArucoDetector can consume.
  cv.Mat _yPlaneToMat(CameraImage image) {
    final yPlane = image.planes[0];
    final width = image.width;
    final height = image.height;
    final bytesPerRow = yPlane.bytesPerRow;

    // Some devices pad each row to a stride > width. If there's no
    // padding we can use the bytes as-is; otherwise we copy row-by-row
    // into a tightly packed buffer so the Mat's row length matches
    // `width` exactly (OpenCV expects a contiguous, unpadded buffer
    // when we hand it width/height directly).
    Uint8List pixels;
    if (bytesPerRow == width) {
      pixels = yPlane.bytes;
    } else {
      pixels = Uint8List(width * height);
      for (var row = 0; row < height; row++) {
        final srcStart = row * bytesPerRow;
        pixels.setRange(
          row * width,
          row * width + width,
          yPlane.bytes,
          srcStart,
        );
      }
    }

    // CV_8UC1: 8-bit unsigned, 1 channel — exactly a grayscale image.
    return cv.Mat.fromList(height, width, cv.MatType.CV_8UC1, pixels);
  }

  // -----------------------------------------------------------------
  // Rotation -> answer mapping
  // -----------------------------------------------------------------
  //
  // ArucoDetector returns each marker's 4 corners in order
  // [topLeft, topRight, bottomRight, bottomLeft] *as printed on the
  // marker*, i.e. the order is fixed to the marker's own orientation,
  // not the camera frame's. So when a student physically rotates their
  // card, corner 0 and corner 1 rotate together with it, and the
  // vector from corner 0 -> corner 1 always points "along the marker's
  // top edge" in the marker's own frame — which lets us read off how
  // far the student has rotated the card relative to its printed
  // (0°, "A") orientation just from that vector's angle in the image.
  double _topEdgeAngleDegrees(cv.VecPoint2f corners) {
    final topLeft = corners[0];
    final topRight = corners[1];

    final dx = topRight.x - topLeft.x;
    // Image Y grows downward, so we negate dy to get a conventional
    // math angle (counter-clockwise positive, 0° pointing "right").
    final dy = -(topRight.y - topLeft.y);

    final radians = atan2(dy, dx);
    return radians * 180 / pi;
  }

  /// Buckets a raw angle into A/B/C/D using a 45° margin around each
  /// cardinal orientation:
  ///   0°            -> A  (card held "upright", top edge horizontal)
  ///   90°           -> B  (card rotated 90° counter-clockwise)
  ///   180° / -180°  -> C  (card upside down)
  ///   -90°          -> D  (card rotated 90° clockwise)
  /// Angles are normalized to (-180, 180] by atan2 already, so each
  /// bucket is simply "within 45° of" its target angle, with the C
  /// bucket wrapping across the +180/-180 seam.
  String? _angleToAnswer(double angleDegrees) {
    double diff(double a, double b) {
      var d = (a - b).abs() % 360;
      if (d > 180) d = 360 - d;
      return d;
    }

    if (diff(angleDegrees, 0) <= 45) return 'A';
    if (diff(angleDegrees, 90) <= 45) return 'B';
    if (diff(angleDegrees, 180) <= 45) return 'C';
    if (diff(angleDegrees, -180) <= 45) return 'C';
    if (diff(angleDegrees, -90) <= 45) return 'D';
    return null; // shouldn't happen — four 45° windows cover 360°
  }

  // -----------------------------------------------------------------
  // Marker generation (for MarkerGeneratorScreen)
  // -----------------------------------------------------------------

  /// Generates a printable PNG for marker [markerId] (0-49 for
  /// DICT_4X4_50), 400x400px with a 1px quiet-zone border, matching
  /// what the detector expects to find on a physical card.
  Uint8List generateMarkerPng(int markerId) {
    
    final marker = cv.arucoGenerateImageMarker(
  cv.PredefinedDictionaryType.DICT_4X4_50,
  markerId,
  400,
  1,
  );
    try {
      final (success, bytes) = cv.imencode('.png', marker);
      if (!success) {
        throw StateError('Failed to encode marker $markerId as PNG');
      }
      return bytes;
    } finally {
      marker.dispose();
    }
  }
}
