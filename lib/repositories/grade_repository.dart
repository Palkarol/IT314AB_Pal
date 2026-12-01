import 'package:postgres/postgres.dart';
import '../db.dart';
import '../models/grade.dart';

class GradeRepository {
  Future<List<Grade>> getForStudent(int studentId) async {
    final conn = await Db.connection;
    final result = await conn.execute(
      Sql.named('''
        SELECT g.grade_id, g.enrollment_id,
          CAST(g.grade_value AS double precision) AS grade_value,
          g.remarks,
          COALESCE(to_char(g.date_recorded, 'YYYY-MM-DD'), '') AS date_recorded
        FROM enrollment_grades g
        JOIN enrollments e ON e.enrollment_id = g.enrollment_id
        WHERE e.student_id = @student_id
        ORDER BY g.grade_id
      '''),
      parameters: {'student_id': studentId},
    );
    return result.map((r) => Grade.fromMap(r.toColumnMap())).toList();
  }

  Future<int> add(Grade g) async {
    final conn = await Db.connection;
    final result = await conn.execute(
      Sql.named('''
        INSERT INTO enrollment_grades (enrollment_id, grade_value, remarks)
        VALUES (@enrollment_id,
          CAST(CAST(@grade_value AS text) AS numeric),
          @remarks)
        RETURNING grade_id
      '''),
      parameters: {
        'enrollment_id': g.enrollment_id,
        'grade_value': g.grade_value.toString(),
        'remarks': g.remarks,
      },
    );
    return result.first.first as int;
  }

  Future<void> update(Grade g) async {
    final conn = await Db.connection;
    await conn.execute(
      Sql.named('''
        UPDATE enrollment_grades
        SET grade_value = CAST(CAST(@grade_value AS text) AS numeric),
          remarks = @remarks,
          date_recorded = CURRENT_TIMESTAMP
        WHERE grade_id = @grade_id
      '''),
      parameters: {
        'grade_id': g.grade_id,
        'grade_value': g.grade_value.toString(),
        'remarks': g.remarks,
      },
    );
  }

  Future<void> delete(int gradeId) async {
    final conn = await Db.connection;
    await conn.execute(
      Sql.named('DELETE FROM enrollment_grades WHERE grade_id = @grade_id'),
      parameters: {'grade_id': gradeId},
    );
  }
}