import 'package:postgres/postgres.dart';
import '../db.dart';
import '../models/subject.dart';

class SubjectRepository {
  Future<List<Subject>> getAll() async {
    final conn = await Db.connection;
    final result = await conn.execute(
      'SELECT subject_id, subject_code, subject_name, units, description '
      'FROM subjects ORDER BY subject_code',
    );
    return result.map((r) => Subject.fromMap(r.toColumnMap())).toList();
  }

  // subject_id is SERIAL, so Neon assigns it.
  Future<int> add(Subject s) async {
    final conn = await Db.connection;
    final result = await conn.execute(
      Sql.named('''
        INSERT INTO subjects (subject_code, subject_name, units, description)
        VALUES (@subject_code, @subject_name, @units, @description)
        RETURNING subject_id
      '''),
      parameters: {
        'subject_code': s.subject_code,
        'subject_name': s.subject_name,
        'units': s.units,
        'description': s.description,
      },
    );
    return result.first.first as int;
  }

  Future<void> update(Subject s) async {
    final conn = await Db.connection;
    await conn.execute(
      Sql.named('''
        UPDATE subjects SET subject_code = @subject_code,
          subject_name = @subject_name, units = @units,
          description = @description
        WHERE subject_id = @subject_id
      '''),
      parameters: {
        'subject_id': s.subject_id,
        'subject_code': s.subject_code,
        'subject_name': s.subject_name,
        'units': s.units,
        'description': s.description,
      },
    );
  }

  // Fails if a schedule or enrollment still uses the subject (foreign keys).
  Future<void> delete(int subjectId) async {
    final conn = await Db.connection;
    await conn.execute(
      Sql.named('DELETE FROM subjects WHERE subject_id = @subject_id'),
      parameters: {'subject_id': subjectId},
    );
  }
}