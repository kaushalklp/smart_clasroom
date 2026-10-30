/// -----------------------------------------------------------------------
/// Static dropdown data: grades/classes and subjects offered in the app.
/// Kept as simple enums + const lists so every screen (teacher dashboard,
/// roster upload, marker generator, scanner) references one source of
/// truth instead of hard-coding strings in multiple places.
/// -----------------------------------------------------------------------

/// Class / Grade levels supported: 5th through 12th standard.
const List<String> kClassLevels = [
  'Class 5',
  'Class 6',
  'Class 7',
  'Class 8',
  'Class 9',
  'Class 10',
  'Class 11',
  'Class 12',
];

/// Subjects offered for quiz/assessment creation.
enum Subject {
  firstLanguage,
  secondLanguage,
  english,
  maths,
  physics,
  science,
  bioscience,
  social,
}

extension SubjectLabel on Subject {
  /// Human-readable label used in dropdowns and dashboards.
  String get label {
    switch (this) {
      case Subject.firstLanguage:
        return '1st Language';
      case Subject.secondLanguage:
        return '2nd Language';
      case Subject.english:
        return 'English';
      case Subject.maths:
        return 'Maths';
      case Subject.physics:
        return 'Physics';
      case Subject.science:
        return 'Science';
      case Subject.bioscience:
        return 'Bioscience';
      case Subject.social:
        return 'Social Studies';
    }
  }

  static Subject fromLabel(String label) {
    return Subject.values.firstWhere(
      (s) => s.label.toLowerCase() == label.toLowerCase(),
      orElse: () => Subject.english,
    );
  }
}

/// The four possible card-rotation answers.
enum AnswerOption { a, b, c, d }

extension AnswerOptionLabel on AnswerOption {
  String get label => toString().split('.').last.toUpperCase();

  static AnswerOption? fromLabel(String? label) {
    if (label == null) return null;
    switch (label.toUpperCase()) {
      case 'A':
        return AnswerOption.a;
      case 'B':
        return AnswerOption.b;
      case 'C':
        return AnswerOption.c;
      case 'D':
        return AnswerOption.d;
      default:
        return null;
    }
  }
}

/// Role used to route into the correct dashboard after login/selection.
enum UserRole {admin, teacher, student }

/// Supported upload formats for rosters / teacher documents, used to
/// validate `file_picker` selections and pick the right parser.
enum SupportedUploadFormat { csv, xlsx, pdf, image }

extension UploadFormatExt on SupportedUploadFormat {
  List<String> get extensions {
    switch (this) {
      case SupportedUploadFormat.csv:
        return ['csv'];
      case SupportedUploadFormat.xlsx:
        return ['xlsx', 'xls'];
      case SupportedUploadFormat.pdf:
        return ['pdf'];
      case SupportedUploadFormat.image:
        return ['jpg', 'jpeg', 'png'];
    }
  }
}

/// All extensions accepted by the generic "upload details" picker
/// (teacher profile documents, certificates, syllabi, etc.)
const List<String> kAllUploadExtensions = [
  'csv', 'xlsx', 'xls', 'pdf', 'jpg', 'jpeg', 'png',
];
