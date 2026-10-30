import 'vision_service_stub.dart'
    if (dart.library.io) 'vision_service_native.dart' as implementation;

export 'vision_service_stub.dart'
    if (dart.library.io) 'vision_service_native.dart';

typedef VisionService = implementation.VisionService;
typedef DetectedMarker = implementation.DetectedMarker;
