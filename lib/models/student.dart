class Student {
  final int student_id;
  final String student_name;
  final int? program_id;
  final String? student_number;
  final String? first_name;
  final String? last_name;
  final String? email;
  final String? course;
  final int? year_level;
  final String? contact_number;
  final DateTime? created_at;

  Student({
    required this.student_id,
    required this.student_name,
    this.program_id,
    this.student_number,
    this.first_name,
    this.last_name,
    this.email,
    this.course,
    this.year_level,
    this.contact_number,
    this.created_at,
  });

  factory Student.fromMap(Map<String, dynamic> m) {
    return Student(
      student_id: m['student_id'] as int,
      student_name: m['student_name'] as String,
      program_id: m['program_id'] as int?,
      student_number: m['student_number'] as String?,
      first_name: m['first_name'] as String?,
      last_name: m['last_name'] as String?,
      email: m['email'] as String?,
      course: m['course'] as String?,
      year_level: m['year_level'] as int?,
      contact_number: m['contact_number'] as String?,
      created_at: m['created_at'] as DateTime?,
    );
  }
}