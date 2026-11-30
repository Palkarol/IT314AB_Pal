import 'package:flutter/foundation.dart';
import 'package:postgres/postgres.dart';
import '../models/student.dart';
import '../repositories/student_repository.dart';

class StudentViewModel extends ChangeNotifier {
  final StudentRepository _repository = StudentRepository();

  List<Student> students = [];
  bool isLoading = false;
  String? errorMessage;

  Future<void> loadStudents() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      students = await _repository.getAll();
    } catch (e) {
      debugPrint('loadStudents error: $e');
      errorMessage = 'Could not load students. Check your internet connection.';
    }
    isLoading = false;
    notifyListeners();
  }

  // Each action returns null when it worked, or an error message to show.
  Future<String?> addStudent(Student s) async {
    try {
      await _repository.add(s);
      await loadStudents();
      return null;
    } catch (e) {
      debugPrint('addStudent error: $e');
      if (e is ServerException && e.code == '23505') {
        return 'That student number or email is already used.';
      }
      return 'Could not add the student.';
    }
  }

  Future<String?> updateStudent(Student s) async {
    try {
      await _repository.update(s);
      await loadStudents();
      return null;
    } catch (e) {
      debugPrint('updateStudent error: $e');
      if (e is ServerException && e.code == '23505') {
        return 'That student number or email is already used.';
      }
      return 'Could not save the changes.';
    }
  }

  Future<String?> deleteStudent(int studentId) async {
    try {
      await _repository.delete(studentId);
      await loadStudents();
      return null;
    } catch (e) {
      debugPrint('deleteStudent error: $e');
      if (e is ServerException && e.code == '23503') {
        return 'This student still has grades or enrollments, so it cannot be deleted.';
      }
      return 'Could not delete the student.';
    }
  }
}