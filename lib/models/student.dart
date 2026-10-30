/// A single row of the uploaded class roster.
class Student {
  final String studentId; // must be unique within a class — maps 1:1 to an ArUco marker ID
  final String name;

  const Student({required this.studentId, required this.name});

  /// `markerId` is the integer encoded on the student's physical card.
  /// We keep roster order stable and derive the marker ID from the
  /// roster index unless the CSV/XLSX explicitly provides one.
  factory Student.fromRow(Map<String, dynamic> row) {
    return Student(
      studentId: row['Student ID']?.toString().trim() ?? '',
      name: row['Name']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toRow() => {'Student ID': studentId, 'Name': name};
}
