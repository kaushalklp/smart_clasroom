import 'academic_options.dart';
import 'answer_record.dart';

/// One scan session: a specific class + subject + question, holding the
/// live answers collected by the scanner and (once graded) the correct
/// answer and resulting per-student correctness.
class QuizSession {
  final String id;
  final String classLevel; // one of kClassLevels
  final Subject subject;
  final String questionLabel; // e.g. "Q1" or a short prompt
  final DateTime createdAt;

  /// studentId -> AnswerRecord, updated live by the vision pipeline.
  final Map<String, AnswerRecord> answers;

  AnswerOption? correctAnswer; // set on the results screen after scanning

  QuizSession({
    required this.id,
    required this.classLevel,
    required this.subject,
    required this.questionLabel,
    required this.createdAt,
    Map<String, AnswerRecord>? answers,
    this.correctAnswer,
  }) : answers = answers ?? {};

  int get respondedCount => answers.length;

  /// Percentage of roster that has answered (0-100), given a roster size.
  double responseRate(int rosterSize) =>
      rosterSize == 0 ? 0 : (respondedCount / rosterSize) * 100;

  /// Accuracy percentage among students who answered, once graded.
  double get accuracyPercent {
    if (correctAnswer == null || answers.isEmpty) return 0;
    final correctLabel = correctAnswer!.label;
    final correctCount =
        answers.values.where((a) => a.answer == correctLabel).length;
    return (correctCount / answers.length) * 100;
  }

  Map<String, int> get answerDistribution {
    final dist = {'A': 0, 'B': 0, 'C': 0, 'D': 0};
    for (final a in answers.values) {
      dist[a.answer] = (dist[a.answer] ?? 0) + 1;
    }
    return dist;
  }
}
