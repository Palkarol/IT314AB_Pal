// ignore_for_file: non_constant_identifier_names

class Schedule {
  final int schedule_id;
  final int subject_id;
  final String day_of_week;
  final String start_time; // text like 08:30
  final String end_time; // text like 10:00
  final String room;
  final int slot_capacity;

  Schedule({
    required this.schedule_id,
    required this.subject_id,
    required this.day_of_week,
    required this.start_time,
    required this.end_time,
    required this.room,
    required this.slot_capacity,
  });

  factory Schedule.fromMap(Map<String, dynamic> m) {
    return Schedule(
      schedule_id: m['schedule_id'] as int,
      subject_id: m['subject_id'] as int,
      day_of_week: m['day_of_week'] as String,
      start_time: m['start_time'] as String,
      end_time: m['end_time'] as String,
      room: m['room'] as String,
      slot_capacity: m['slot_capacity'] as int,
    );
  }
}