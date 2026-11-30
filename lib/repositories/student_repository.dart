import 'package:postgres/postgres.dart';
import '../db.dart';
import '../models/student.dart';

class StudentRepository {
  static const _columns =
      'student_id, student_name, program_id, student_number, first_name, '
      'last_name, email, course, year_level, contact_number, created_at';

  Future<List<Student>> getAll() async {
    final conn = await Db.connection;
    final result = await conn
        .execute('SELECT $_columns FROM students ORDER BY student_id');
    return result.map((r) => Student.fromMap(r.toColumnMap())).toList();
  }

  // student_id has no auto-number in Neon, so the next id is computed here.
  Future<int> add(Student s) async {
    final conn = await Db.connection;
    final result = await conn.execute(
      Sql.named('''
        INSERT INTO students (student_id, student_name, program_id,
          student_number, first_name, last_name, email, course,
          year_level, contact_number)
        VALUES ((SELECT COALESCE(MAX(student_id), 1000) + 1 FROM students),
          @student_name, @program_id, @student_number, @first_name,
          @last_name, @email, @course, @year_level, @contact_number)
        RETURNING student_id
      '''),
      parameters: {
        'student_name': s.student_name,
        'program_id': s.program_id,
        'student_number': s.student_number,
        'first_name': s.first_name,
        'last_name': s.last_name,
        'email': s.email,
        'course': s.course,
        'year_level': s.year_level,
        'contact_number': s.contact_number,
      },
    );
    return result.first.first as int;
  }

  Future<void> update(Student s) async {
    final conn = await Db.connection;
    await conn.execute(
      Sql.named('''
        UPDATE students SET student_name = @student_name,
          program_id = @program_id, student_number = @student_number,
          first_name = @first_name, last_name = @last_name, email = @email,
          course = @course, year_level = @year_level,
          contact_number = @contact_number
        WHERE student_id = @student_id
      '''),
      parameters: {
        'student_id': s.student_id,
        'student_name': s.student_name,
        'program_id': s.program_id,
        'student_number': s.student_number,
        'first_name': s.first_name,
        'last_name': s.last_name,
        'email': s.email,
        'course': s.course,
        'year_level': s.year_level,
        'contact_number': s.contact_number,
      },
    );
  }

  // Fails if the student still has grades or enrollments (foreign keys).
  Future<void> delete(int studentId) async {
    final conn = await Db.connection;
    await conn.execute(
      Sql.named('DELETE FROM students WHERE student_id = @student_id'),
      parameters: {'student_id': studentId},
    );
  }
}