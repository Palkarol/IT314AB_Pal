import 'package:postgres/postgres.dart';
import '../db.dart';
import '../models/schedule.dart';


class ScheduleRepository {
    Future<List<Schedule>> getAll() async {
    final conn = await Db.connection;
    final result = await conn.execute(
      "SELECT schedule_id, subject_id, day_of_week, "
      "to_char(start_time, 'HH24:MI') AS start_time, "
      "to_char(end_time, 'HH24:MI') AS end_time, "
      "room, slot_capacity FROM schedules ORDER BY schedule_id",
    );
    return result.map((r) => Schedule.fromMap(r.toColumnMap())).toList();
  }

    Future<int> add(Schedule s) async {
    final conn = await Db.connection;
    final result = await conn.execute(
      Sql.named('''
        INSERT INTO schedules (subject_id, day_of_week, start_time,
          end_time, room, slot_capacity)
        VALUES (@subject_id, @day_of_week,
          CAST(CAST(@start_time AS text) AS time),
          CAST(CAST(@end_time AS text) AS time),
          @room, @slot_capacity)
        RETURNING schedule_id
      '''),
      parameters: {
        'subject_id': s.subject_id,
        'day_of_week': s.day_of_week,
        'start_time': s.start_time,
        'end_time': s.end_time,
        'room': s.room,
        'slot_capacity': s.slot_capacity,
      },
    );
    return result.first.first as int;
  }

  
  Future<void> update(Schedule s) async {
    final conn = await Db.connection;
    await conn.execute(
      Sql.named('''
        UPDATE schedules SET subject_id = @subject_id,
          day_of_week = @day_of_week,
          start_time = CAST(CAST(@start_time AS text) AS time),
          end_time = CAST(CAST(@end_time AS text) AS time),
          room = @room, slot_capacity = @slot_capacity
        WHERE schedule_id = @schedule_id
      '''),
      parameters: {
        'schedule_id': s.schedule_id,
        'subject_id': s.subject_id,
        'day_of_week': s.day_of_week,
        'start_time': s.start_time,
        'end_time': s.end_time,
        'room': s.room,
        'slot_capacity': s.slot_capacity,
      },
    );
  }

   Future<void> delete(int scheduleId) async {
    final conn = await Db.connection;
    await conn.execute(
      Sql.named('DELETE FROM schedules WHERE schedule_id = @schedule_id'),
      parameters: {'schedule_id': scheduleId},
    );
  }
}