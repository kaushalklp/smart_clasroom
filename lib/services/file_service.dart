import 'dart:io';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:excel/excel.dart' as xl;
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/academic_options.dart';
import '../models/student.dart';
import '../models/teacher_profile.dart';

/// Centralizes every "upload" / "download" operation in the app:
///  - roster upload (CSV or XLSX) -> List<Student>
///  - roster download (export current roster back to CSV)
///  - generic teacher document upload (csv/xlsx/pdf/image passthrough)
///  - saving generated marker PNGs for printing/sharing
class FileService {
  /// Opens the system file picker restricted to roster formats
  /// (csv/xlsx/xls) and returns the parsed students, or null if the
  /// user cancelled.
  Future<List<Student>?> pickAndParseRoster() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: [
        ...SupportedUploadFormat.csv.extensions,
        ...SupportedUploadFormat.xlsx.extensions,
      ],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;

    final file = result.files.first;
    final ext = (file.extension ?? '').toLowerCase();
    final bytes = file.bytes;
    if (bytes == null) return null;

    if (ext == 'csv') {
      return _parseCsvRoster(bytes);
    } else if (ext == 'xlsx' || ext == 'xls') {
      return _parseXlsxRoster(bytes);
    }
    return null;
  }

  List<Student> _parseCsvRoster(Uint8List bytes) {
    final content = String.fromCharCodes(bytes);
    final rows = const CsvToListConverter(eol: '\n').convert(content);
    if (rows.isEmpty) return [];

    // First row is assumed to be the header: "Student ID,Name".
    final header = rows.first.map((e) => e.toString().trim()).toList();
    final idIdx = header.indexWhere((h) => h.toLowerCase() == 'student id');
    final nameIdx = header.indexWhere((h) => h.toLowerCase() == 'name');

    final students = <Student>[];
    for (final row in rows.skip(1)) {
      if (row.isEmpty) continue;
      final id = idIdx >= 0 && idIdx < row.length
          ? row[idIdx].toString().trim()
          : '';
      final name = nameIdx >= 0 && nameIdx < row.length
          ? row[nameIdx].toString().trim()
          : '';
      if (id.isEmpty && name.isEmpty) continue;
      students.add(Student(studentId: id, name: name));
    }
    return students;
  }

  List<Student> _parseXlsxRoster(Uint8List bytes) {
    final workbook = xl.Excel.decodeBytes(bytes);
    final sheet = workbook.tables.values.first; // first sheet in the file
    final rows = sheet.rows;
    if (rows.isEmpty) return [];

    final header =
        rows.first.map((c) => c?.value?.toString().trim() ?? '').toList();
    final idIdx = header.indexWhere((h) => h.toLowerCase() == 'student id');
    final nameIdx = header.indexWhere((h) => h.toLowerCase() == 'name');

    final students = <Student>[];
    for (final row in rows.skip(1)) {
      final id = idIdx >= 0 && idIdx < row.length
          ? (row[idIdx]?.value?.toString().trim() ?? '')
          : '';
      final name = nameIdx >= 0 && nameIdx < row.length
          ? (row[nameIdx]?.value?.toString().trim() ?? '')
          : '';
      if (id.isEmpty && name.isEmpty) continue;
      students.add(Student(studentId: id, name: name));
    }
    return students;
  }

  /// Exports the given roster back out as a CSV file and opens the
  /// native share/"save as" sheet so the teacher can download/send it.
  Future<void> downloadRosterAsCsv(
    List<Student> students,
    String classLevel,
  ) async {
    final rows = [
      ['Student ID', 'Name'],
      ...students.map((s) => [s.studentId, s.name]),
    ];
    final csvString = const ListToCsvConverter().convert(rows);

    final dir = await getTemporaryDirectory();
    final safeClass = classLevel.replaceAll(' ', '_');
    final file = File('${dir.path}/roster_$safeClass.csv');
    await file.writeAsString(csvString);

    await Share.shareXFiles([XFile(file.path)],
        text: 'Roster export — $classLevel');
  }

  /// Generic picker for teacher "custom upload details" — accepts any
  /// of CSV / XLSX / PDF / image. Content is not parsed here; the file
  /// is simply stored as an [UploadedDocument] reference. Returns null
  /// if the user cancelled.
  Future<UploadedDocument?> pickTeacherDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: kAllUploadExtensions,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;

    final picked = result.files.first;
    final bytes = picked.bytes;
    if (bytes == null) return null;

    final dir = await getApplicationDocumentsDirectory();
    final savedPath = '${dir.path}/${DateTime.now().millisecondsSinceEpoch}_'
        '${picked.name}';
    final file = File(savedPath);
    await file.writeAsBytes(bytes);

    return UploadedDocument(
      fileName: picked.name,
      localPath: savedPath,
      extension: (picked.extension ?? '').toLowerCase(),
      uploadedAt: DateTime.now(),
    );
  }

  /// Saves a generated marker PNG to a temp file and opens the
  /// share/export sheet so the teacher can print or send it.
  Future<void> downloadMarkerPng(Uint8List pngBytes, int markerId) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/marker_$markerId.png');
    await file.writeAsBytes(pngBytes);
    await Share.shareXFiles([XFile(file.path)],
        text: 'ArUco marker #$markerId');
  }

  /// Exports a full results session (roster + answers + correctness)
  /// as a CSV for the teacher's records.
  Future<void> downloadResultsCsv({
    required String classLevel,
    required String subjectLabel,
    required List<List<String>> rows, // pre-built by the caller
  }) async {
    final csvString = const ListToCsvConverter().convert(rows);
    final dir = await getTemporaryDirectory();
    final safeClass = classLevel.replaceAll(' ', '_');
    final file = File('${dir.path}/results_${safeClass}_$subjectLabel.csv');
    await file.writeAsString(csvString);
    await Share.shareXFiles([XFile(file.path)], text: 'Assessment results');
  }
}
