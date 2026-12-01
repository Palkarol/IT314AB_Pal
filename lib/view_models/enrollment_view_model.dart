import 'package:flutter/foundation.dart';
import 'package:postgres/postgres.dart';
import '../models/enrollment.dart';
import '../repositories/enrollment_repository.dart';

class EnrollmentViewModel extends ChangeNotifier {
  final EnrollmentRepository _repository = EnrollmentRepository();

  List<Enrollment> enrollments = [];
  bool isLoading = false;
  String? errorMessage;

  Future<void> loadForStudent(int studentId) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      enrollments = await _repository.getForStudent(studentId);
    } catch (e) {
      debugPrint('loadForStudent error: $e');
      errorMessage = 'Could not load enrollments. Check your internet connection.';
    }
    isLoading = false;
    notifyListeners();
  }

  void clear() {
    enrollments = [];
    errorMessage = null;
    notifyListeners();
  }

  Future<String?> enroll(int studentId, int scheduleId) async {
    try {
      final existing = await _repository.findSameSubject(studentId, scheduleId);
      if (existing != null && existing.status == 'Enrolled') {
        return 'This student is already enrolled in this subject.';
      }

      final conflict = await _repository.hasConflict(studentId, scheduleId);
      if (conflict) {
        return 'Schedule conflict: this student already has a subject at that day and time.';
      }

      final taken = await _repository.countEnrolled(scheduleId);
      final capacity = await _repository.getCapacity(scheduleId);
      if (taken >= capacity) {
        return 'This schedule is full. There are no slots left.';
      }

      if (existing != null) {
        await _repository.reenroll(existing.enrollment_id, scheduleId);
      } else {
        await _repository.add(studentId, scheduleId);
      }
      await loadForStudent(studentId);
      return null;
    } catch (e) {
      debugPrint('enroll error: $e');
      if (e is ServerException && e.code == '23505') {
        return 'This student is already enrolled in this subject.';
      }
      if (e is ServerException && e.code == '23503') {
        return 'The student or schedule does not exist.';
      }
      return 'Could not enroll the student.';
    }
  }

  Future<String?> drop(int enrollmentId, int studentId) async {
    try {
      await _repository.drop(enrollmentId);
      await loadForStudent(studentId);
      return null;
    } catch (e) {
      debugPrint('drop error: $e');
      return 'Could not drop the subject.';
    }
  }
}