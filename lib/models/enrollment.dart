// ignore_for_file: non_constant_identifier_names

class Enrollment {
  final int enrollment_id;
  final int student_id;
  final int subject_id;
  final int schedule_id;
  final String enrolled_at;
  final String status;

  Enrollment({
    required this.enrollment_id,
    required this.student_id,
    required this.subject_id,
    required this.schedule_id,
    required this.enrolled_at,
    required this.status,
  });

  factory Enrollment.fromMap(Map<String, dynamic> m) {
    return Enrollment(
      enrollment_id: m['enrollment_id'] as int,
      student_id: m['student_id'] as int,
      subject_id: m['subject_id'] as int,
      schedule_id: m['schedule_id'] as int,
      enrolled_at: m['enrolled_at'] as String,
      status: m['status'] as String,
    );
  }
}