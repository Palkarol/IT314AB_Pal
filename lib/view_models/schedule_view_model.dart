import 'package:flutter/foundation.dart';
import 'package:postgres/postgres.dart';
import '../models/schedule.dart';
import '../repositories/schedule_repository.dart';

class ScheduleViewModel extends ChangeNotifier {
  final ScheduleRepository _repository = ScheduleRepository();

  List<Schedule> schedules = [];
  bool isLoading = false;
  String? errorMessage;

    Future<void> loadSchedules() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      schedules = await _repository.getAll();
    } catch (e) {
      debugPrint('loadSchedules error: $e');
      errorMessage = 'Could not load schedules. Check your internet connection.';
    }
    isLoading = false;
    notifyListeners();
  }

    Future<String?> addSchedule(Schedule s) async {
    try {
      await _repository.add(s);
      await loadSchedules();
      return null;
    } catch (e) {
      debugPrint('addSchedule error: $e');
      return _friendlyError(e, 'Could not add the schedule.');
    }
  }

  Future<String?> updateSchedule(Schedule s) async {
    try {
      await _repository.update(s);
      await loadSchedules();
      return null;
    } catch (e) {
      debugPrint('updateSchedule error: $e');
      return _friendlyError(e, 'Could not save the changes.');
    }
  }

  Future<String?> deleteSchedule(int scheduleId) async {
    try {
      await _repository.delete(scheduleId);
      await loadSchedules();
      return null;
    } catch (e) {
      debugPrint('deleteSchedule error: $e');
      if (e is ServerException && e.code == '23503') {
        return 'This schedule is used by an enrollment, so it cannot be deleted.';
      }
      return 'Could not delete the schedule.';
    }
  }

    String _friendlyError(Object e, String fallback) {
    if (e is ServerException) {
      if (e.code == '23514') {
        return 'End time must be later than start time, and capacity must be above 0.';
      }
      if (e.code == '23503') {
        return 'Please choose a subject that exists.';
      }
    }
    return fallback;
  }
}