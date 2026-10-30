/// Teacher-entered profile + any supporting documents they upload
/// (ID proof, qualification certificates, syllabus PDFs, photo, etc.)
/// `filePaths` stores local paths to whatever was picked via
/// `file_picker`, regardless of format (csv/xlsx/pdf/image).
class TeacherProfile {
  String name;
  String employeeId;
  String subjectSpecialization; // free text, e.g. "Physics / Maths"
  List<String> assignedClasses; // subset of kClassLevels
  String? photoPath;
  List<UploadedDocument> documents;

  TeacherProfile({
    required this.name,
    required this.employeeId,
    this.subjectSpecialization = '',
    List<String>? assignedClasses,
    this.photoPath,
    List<UploadedDocument>? documents,
  })  : assignedClasses = assignedClasses ?? [],
        documents = documents ?? [];
}

/// A single uploaded teacher document, tagged with its detected format
/// so the dashboard can show the right icon / preview affordance.
class UploadedDocument {
  final String fileName;
  final String localPath;
  final String extension; // csv, xlsx, pdf, jpg, png...
  final DateTime uploadedAt;

  const UploadedDocument({
    required this.fileName,
    required this.localPath,
    required this.extension,
    required this.uploadedAt,
  });
}
