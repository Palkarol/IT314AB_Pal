// ignore_for_file: non_constant_identifier_names

class Subject {
  final int subject_id;
  final String subject_code;
  final String subject_name;
  final int units;
  final String? description;

  Subject({
    required this.subject_id,
    required this.subject_code,
    required this.subject_name,
    required this.units,
    this.description,
  });

  factory Subject.fromMap(Map<String, dynamic> m) {
    return Subject(
      subject_id: m['subject_id'] as int,
      subject_code: m['subject_code'] as String,
      subject_name: m['subject_name'] as String,
      units: m['units'] as int,
      description: m['description'] as String?,
    );
  }
}