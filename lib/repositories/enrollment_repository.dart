import 'package:postgres/postgres.dart';
import '../db.dart';
import '../models/enrollment.dart';

class EnrollmentRepository {
  Future<List<Enrollment>> getForStudent(int studentId) async {
    final conn = await Db.connection;
    final result = await conn.execute(
      Sql.named('''
        SELECT enrollment_id, student_id, subject_id, schedule_id,
          COALESCE(to_char(enrolled_at, 'YYYY-MM-DD'), '') AS enrolled_at,
          status
        FROM enrollments
        WHERE student_id = @student_id
        ORDER BY enrollment_id
      '''),
      parameters: {'student_id': studentId},
    );
    return result.map((r) => Enrollment.fromMap(r.toColumnMap())).toList();
  }

  Future<Enrollment?> findSameSubject(int studentId, int scheduleId) async {
    final conn = await Db.connection;
    final result = await conn.execute(
      Sql.named('''
        SELECT enrollment_id, student_id, subject_id, schedule_id,
          COALESCE(to_char(enrolled_at, 'YYYY-MM-DD'), '') AS enrolled_at,
          status
        FROM enrollments
        WHERE student_id = @student_id
          AND subject_id = (SELECT subject_id FROM schedules
                            WHERE schedule_id = @schedule_id)
      '''),
      parameters: {'student_id': studentId, 'schedule_id': scheduleId},
    );
    if (result.isEmpty) return null;
    return Enrollment.fromMap(result.first.toColumnMap());
  }

  Future<bool> hasConflict(int studentId, int scheduleId) async {
    final conn = await Db.connection;
    final result = await conn.execute(
      Sql.named('''
        SELECT EXISTS (
          SELECT 1
          FROM enrollments e
          JOIN schedules old_s ON old_s.schedule_id = e.schedule_id
          JOIN schedules new_s ON new_s.schedule_id = @schedule_id
          WHERE e.student_id = @student_id
            AND e.status = 'Enrolled'
            AND old_s.day_of_week = new_s.day_of_week
            AND old_s.start_time < new_s.end_time
            AND new_s.start_time < old_s.end_time
        )
      '''),
      parameters: {'student_id': studentId, 'schedule_id': scheduleId},
    );
    return result.first.first as bool;
  }

  Future<int> countEnrolled(int scheduleId) async {
    final conn = await Db.connection;
    final result = await conn.execute(
      Sql.named('''
        SELECT COUNT(*) FROM enrollments
        WHERE schedule_id = @schedule_id AND status = 'Enrolled'
      '''),
      parameters: {'schedule_id': scheduleId},
    );
    return result.first.first as int;
  }

  Future<int> getCapacity(int scheduleId) async {
    final conn = await Db.connection;
    final result = await conn.execute(
      Sql.named(
        'SELECT slot_capacity FROM schedules WHERE schedule_id = @schedule_id',
      ),
      parameters: {'schedule_id': scheduleId},
    );
    return result.first.first as int;
  }

  Future<int> add(int studentId, int scheduleId) async {
    final conn = await Db.connection;
    final result = await conn.execute(
      Sql.named('''
        INSERT INTO enrollments (student_id, subject_id, schedule_id,
          status, enrolled_at)
        SELECT @student_id, subject_id, schedule_id, 'Enrolled', now()
        FROM schedules WHERE schedule_id = @schedule_id
        RETURNING enrollment_id
      '''),
      parameters: {'student_id': studentId, 'schedule_id': scheduleId},
    );
    return result.first.first as int;
  }

  Future<void> reenroll(int enrollmentId, int scheduleId) async {
    final conn = await Db.connection;
    await conn.execute(
      Sql.named('''
        UPDATE enrollments
        SET status = 'Enrolled', schedule_id = @schedule_id, enrolled_at = now()
        WHERE enrollment_id = @enrollment_id
      '''),
      parameters: {'enrollment_id': enrollmentId, 'schedule_id': scheduleId},
    );
  }

  Future<void> drop(int enrollmentId) async {
    final conn = await Db.connection;
    await conn.execute(
      Sql.named('''
        UPDATE enrollments SET status = 'Dropped'
        WHERE enrollment_id = @enrollment_id
      '''),
      parameters: {'enrollment_id': enrollmentId},
    );
  }
}