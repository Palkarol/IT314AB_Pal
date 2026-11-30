import 'package:flutter/foundation.dart';
import 'package:postgres/postgres.dart';
import '../models/subject.dart';
import '../repositories/subject_repository.dart';

class SubjectViewModel extends ChangeNotifier {
  final SubjectRepository _repository = SubjectRepository();

  List<Subject> subjects = [];
  bool isLoading = false;
  String? errorMessage;

  Future<void> loadSubjects() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      subjects = await _repository.getAll();
    } catch (e) {
      debugPrint('loadSubjects error: $e');
      errorMessage = 'Could not load subjects. Check your internet connection.';
    }
    isLoading = false;
    notifyListeners();
  }

  // Each action returns null when it worked, or an error message to show.
  Future<String?> addSubject(Subject s) async {
    try {
      await _repository.add(s);
      await loadSubjects();
      return null;
    } catch (e) {
      debugPrint('addSubject error: $e');
      if (e is ServerException && e.code == '23505') {
        return 'That subject code is already used.';
      }
      return 'Could not add the subject.';
    }
  }

  Future<String?> updateSubject(Subject s) async {
    try {
      await _repository.update(s);
      await loadSubjects();
      return null;
    } catch (e) {
      debugPrint('updateSubject error: $e');
      if (e is ServerException && e.code == '23505') {
        return 'That subject code is already used.';
      }
      return 'Could not save the changes.';
    }
  }

  Future<String?> deleteSubject(int subjectId) async {
    try {
      await _repository.delete(subjectId);
      await loadSubjects();
      return null;
    } catch (e) {
      debugPrint('deleteSubject error: $e');
      if (e is ServerException && e.code == '23503') {
        return 'This subject still has schedules or enrollments, so it cannot be deleted.';
      }
      return 'Could not delete the subject.';
    }
  }
}