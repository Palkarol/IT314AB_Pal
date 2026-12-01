import 'package:flutter/foundation.dart';
import 'package:postgres/postgres.dart';
import '../models/grade.dart';
import '../repositories/grade_repository.dart';

class GradeViewModel extends ChangeNotifier {
  final GradeRepository _repository = GradeRepository();

  List<Grade> grades = [];
  bool isLoading = false;
  String? errorMessage;
  int? _studentId;

  Future<void> loadForStudent(int studentId) async {
    _studentId = studentId;
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      grades = await _repository.getForStudent(studentId);
    } catch (e) {
      debugPrint('loadForStudent error: $e');
      errorMessage = 'Could not load grades. Check your internet connection.';
    }
    isLoading = false;
    notifyListeners();
  }

  void clear() {
    grades = [];
    errorMessage = null;
    _studentId = null;
    notifyListeners();
  }

  Future<String?> addGrade(Grade g) async {
    try {
      await _repository.add(g);
      await _reload();
      return null;
    } catch (e) {
      debugPrint('addGrade error: $e');
      return _friendlyError(e, 'Could not add the grade.');
    }
  }

  Future<String?> updateGrade(Grade g) async {
    try {
      await _repository.update(g);
      await _reload();
      return null;
    } catch (e) {
      debugPrint('updateGrade error: $e');
      return _friendlyError(e, 'Could not save the changes.');
    }
  }

  Future<String?> deleteGrade(int gradeId) async {
    try {
      await _repository.delete(gradeId);
      await _reload();
      return null;
    } catch (e) {
      debugPrint('deleteGrade error: $e');
      return 'Could not delete the grade.';
    }
  }

  Future<void> _reload() async {
    if (_studentId != null) {
      await loadForStudent(_studentId!);
    }
  }

  String _friendlyError(Object e, String fallback) {
    if (e is ServerException) {
      if (e.code == '23505') {
        return 'This enrollment already has a grade. Use Edit to change it.';
      }
      if (e.code == '23514') {
        return 'Grade must be a number from 0 to 100.';
      }
      if (e.code == '23503') {
        return 'The enrollment does not exist.';
      }
    }
    return fallback;
  }
}