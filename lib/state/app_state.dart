import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/academic_options.dart';
import '../models/answer_record.dart';
import '../models/quiz_session.dart';
import '../models/student.dart';
import '../models/teacher_profile.dart';

/// Central app state, exposed via Provider/ChangeNotifierProvider in main.dart.
///
/// Holds:
///  - the active class roster (per class level)
///  - the active class/subject selection (dropdowns)
///  - the current scan session and its live answers
///  - the teacher's profile + uploaded documents
///
/// All mutating methods call [notifyListeners] so the camera overlay,
/// dashboards and results screen rebuild in real time as the vision
/// pipeline reports new detections.
class AppState extends ChangeNotifier {
  final _uuid = const Uuid();

  // ---------------------------------------------------------------------
  // Role / navigation
  // ---------------------------------------------------------------------
  UserRole? activeRole;

  void setRole(UserRole? role) {
    activeRole = role;
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Teacher profile
  // ---------------------------------------------------------------------
  TeacherProfile teacherProfile = TeacherProfile(name: '', employeeId: '');

  void updateTeacherProfile(TeacherProfile profile) {
    teacherProfile = profile;
    notifyListeners();
  }

  void addTeacherDocument(UploadedDocument doc) {
    teacherProfile.documents.add(doc);
    notifyListeners();
  }

  void removeTeacherDocument(UploadedDocument doc) {
    teacherProfile.documents.remove(doc);
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Class / Subject selection (drives dropdowns across the app)
  // ---------------------------------------------------------------------
  String selectedClassLevel = kClassLevels.first;
  Subject selectedSubject = Subject.english;

  void setClassLevel(String level) {
    selectedClassLevel = level;
    notifyListeners();
  }

  void setSubject(Subject subject) {
    selectedSubject = subject;
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Rosters — keyed by class level so each grade keeps its own list.
  // ---------------------------------------------------------------------
  final Map<String, List<Student>> _rostersByClass = {};
  int get rosterClassCount => _rostersByClass.length;

  int get totalRosterStudents =>
    _rostersByClass.values.fold<int>(
      0,
      (total, students) => total + students.length,
    );
  List<Student> get activeRoster => _rostersByClass[selectedClassLevel] ?? [];

  /// Replaces the roster for [classLevel] with freshly parsed rows
  /// (from CSV or XLSX). Marker IDs are implicitly the roster index,
  /// so order matters — keep the uploaded file's row order intact.
  void setRoster(String classLevel, List<Student> students) {
    _rostersByClass[classLevel] = students;
    notifyListeners();
  }

  Student? studentForMarkerId(int markerId) {
    final roster = activeRoster;
    if (markerId < 0 || markerId >= roster.length) return null;
    return roster[markerId];
  }

  int? markerIdForStudent(String studentId) {
    final roster = activeRoster;
    final idx = roster.indexWhere((s) => s.studentId == studentId);
    return idx == -1 ? null : idx;
  }

  // ---------------------------------------------------------------------
  // Quiz sessions (scan runs)
  // ---------------------------------------------------------------------
  final List<QuizSession> sessionHistory = [];
  QuizSession? currentSession;

  QuizSession startNewSession({String questionLabel = 'Q1'}) {
    final session = QuizSession(
      id: _uuid.v4(),
      classLevel: selectedClassLevel,
      subject: selectedSubject,
      questionLabel: questionLabel,
      createdAt: DateTime.now(),
    );
    currentSession = session;
    notifyListeners();
    return session;
  }

  /// Called by the vision pipeline for every frame that yields a
  /// detected marker -> rotation -> answer mapping. Overwrites any
  /// previous answer for the same student (students can re-show a card
  /// to change their answer before the teacher ends the session).
  void recordAnswer({
    required String studentId,
    required String studentName,
    required String answer,
  }) {
    final session = currentSession;
    if (session == null) return;
    session.answers[studentId] = AnswerRecord(
      studentId: studentId,
      studentName: studentName,
      answer: answer,
      scannedAt: DateTime.now(),
    );
    notifyListeners();
  }

  void setCorrectAnswer(AnswerOption option) {
    currentSession?.correctAnswer = option;
    notifyListeners();
  }

  /// Finalizes the current session into history and clears the active one.
  void endSession() {
    if (currentSession != null) {
      sessionHistory.add(currentSession!);
      currentSession = null;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------
  // Derived analytics for dashboards
  // ---------------------------------------------------------------------

  /// Aggregate accuracy per subject across all graded sessions, for the
  /// teacher's analysis view.
  Map<Subject, double> accuracyBySubject() {
    final totals = <Subject, List<double>>{};
    for (final s in sessionHistory) {
      if (s.correctAnswer == null) continue;
      totals.putIfAbsent(s.subject, () => []).add(s.accuracyPercent);
    }
    return {
      for (final e in totals.entries)
        e.key: e.value.reduce((a, b) => a + b) / e.value.length,
    };
  }

  /// All sessions a given student participated in, newest first —
  /// used by the student dashboard.
  List<QuizSession> sessionsForStudent(String studentId) {
    return sessionHistory
        .where((s) => s.answers.containsKey(studentId))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}
