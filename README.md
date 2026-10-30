# Smart Classroom Assessment

A Plickers-style Flutter app: students hold up printed ArUco cards, the
teacher scans the class with the device camera, and the card's rotation
is decoded into an A/B/C/D answer in real time.

## Project layout

```
lib/
  main.dart                        # app entry, Provider setup
  models/
    academic_options.dart          # Class levels, Subjects, AnswerOption, UserRole enums
    student.dart                   # Roster row
    answer_record.dart             # One scanned answer
    quiz_session.dart              # A scan run: answers + grading + analytics
    teacher_profile.dart           # Teacher profile + uploaded documents
  state/
    app_state.dart                 # ChangeNotifier: roster, session, teacher profile, analytics
  services/
    vision_service.dart            # Camera frame -> Mat -> ArUco detect -> angle -> answer
    file_service.dart              # CSV/XLSX roster parsing, PDF/image uploads, downloads
  screens/
    home_screen.dart                       # Role selection
    teacher_dashboard_screen.dart          # Teacher home
    teacher_profile_screen.dart            # Profile + document uploads
    roster_upload_screen.dart              # CSV/XLSX roster upload & download
    marker_generator_screen.dart           # Printable ArUco cards per student
    scanner_screen.dart                    # Live camera scan + progress overlay
    results_screen.dart                    # Grade + color-coded results + CSV export
    analytics_screen.dart                  # Accuracy-by-subject chart + session history
    student_dashboard_screen.dart          # Student's own answer history
  widgets/
    class_subject_selector.dart    # Shared Class (5-12) + Subject dropdowns
```

## Setup

1. `flutter create .` is NOT needed — this is a pure `lib/` + `pubspec.yaml`
   drop-in; run `flutter create --project-name smart_classroom_assessment .`
   once in this folder if you need the platform (android/ios) scaffolding,
   then `flutter pub get`.
2. Add camera permissions:
   - **Android** `android/app/src/main/AndroidManifest.xml`:
     ```xml
     <uses-permission android:name="android.permission.CAMERA"/>
     <uses-feature android:name="android.hardware.camera"/>
     ```
   - **iOS** `ios/Runner/Info.plist`:
     ```xml
     <key>NSCameraUsageDescription</key>
     <string>Camera access is required to scan answer cards.</string>
     ```
3. `opencv_dart` ships prebuilt native binaries per platform; follow its
   package README for the one-time platform setup step (CMake/Gradle
   config is handled by the plugin, but first-run asset download can
   take a few minutes).
4. `flutter run`.

## How the answer-detection math works

- `VisionService._yPlaneToMat` takes only the Y (luminance) plane of the
  YUV420 camera frame — ArUco detection is grayscale-only, so this skips
  a full YUV→RGB→gray conversion.
- `ArucoDetector.detectMarkers` returns each marker's 4 corners in the
  *marker's own* printed order: `[topLeft, topRight, bottomRight,
  bottomLeft]`. That ordering rotates together with the physical card.
- `_topEdgeAngleDegrees` takes the vector from corner 0 → corner 1 (the
  printed "top edge") and runs `atan2(dy, dx)` (with `dy` negated to
  convert from image coordinates, where Y grows downward, into standard
  math coordinates) to get the edge's angle in degrees, range
  `(-180, 180]`.
- `_angleToAnswer` buckets that angle into A/B/C/D using a 45° window
  around 0°/90°/180°(±180°)/-90° respectively — so any orientation the
  student holds the card at maps unambiguously to one answer.
- Marker ID → student identity is just the student's index in the
  uploaded roster (`AppState.studentForMarkerId`), matching the marker
  ID used when generating that student's printable card.

## Notes on scope

- PDF/image uploads in the Teacher Profile screen are stored as file
  references (not parsed) — they're meant for certificates, ID proof,
  syllabi, etc., not roster data. Roster data is parsed from CSV/XLSX
  only, per the `Student ID, Name` column contract.
- Marker IDs are capped at 0-49 (`DICT_4X4_50`); for classes bigger
  than 50 students, switch the dictionary to `DICT_5X5_100` (or larger)
  in both `VisionService.init()` and `generateMarkerPng`.
