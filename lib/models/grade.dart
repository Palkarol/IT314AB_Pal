// ignore_for_file: non_constant_identifier_names

class Grade {
  final int grade_id;
  final int enrollment_id;
  final double grade_value;
  final String? remarks;
  final String date_recorded;

  Grade({
    required this.grade_id,
    required this.enrollment_id,
    required this.grade_value,
    this.remarks,
    required this.date_recorded,
  });

  factory Grade.fromMap(Map<String, dynamic> m) {
    return Grade(
      grade_id: m['grade_id'] as int,
      enrollment_id: m['enrollment_id'] as int,
      grade_value: m['grade_value'] as double,
      remarks: m['remarks'] as String?,
      date_recorded: m['date_recorded'] as String,
    );
  }
}