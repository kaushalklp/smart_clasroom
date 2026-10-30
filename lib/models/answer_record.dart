/// Captures one student's scanned answer during a live session.
class AnswerRecord {
  final String studentId;
  final String studentName;
  final String answer; // 'A' | 'B' | 'C' | 'D'
  final DateTime scannedAt;

  const AnswerRecord({
    required this.studentId,
    required this.studentName,
    required this.answer,
    required this.scannedAt,
  });

  AnswerRecord copyWith({String? answer, DateTime? scannedAt}) {
    return AnswerRecord(
      studentId: studentId,
      studentName: studentName,
      answer: answer ?? this.answer,
      scannedAt: scannedAt ?? this.scannedAt,
    );
  }
}
