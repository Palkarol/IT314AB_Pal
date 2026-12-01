import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/enrollment.dart';
import '../models/grade.dart';
import '../models/schedule.dart';
import '../view_models/enrollment_view_model.dart';
import '../view_models/grade_view_model.dart';
import '../view_models/schedule_view_model.dart';
import '../view_models/student_view_model.dart';
import '../view_models/subject_view_model.dart';

class GradeScreen extends StatefulWidget {
  const GradeScreen({super.key});

  @override
  State<GradeScreen> createState() => _GradeScreenState();
}

class _GradeScreenState extends State<GradeScreen> {
  final darkBlue = const Color.fromARGB(255, 10, 70, 119);
  final lightBlue = const Color.fromARGB(255, 164, 211, 250);

  int? selectedStudentId;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<StudentViewModel>().loadStudents();
      context.read<SubjectViewModel>().loadSubjects();
      context.read<ScheduleViewModel>().loadSchedules();
      context.read<EnrollmentViewModel>().clear();
      context.read<GradeViewModel>().clear();
    });
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  String subjectName(int subjectId) {
    final subjects = context.read<SubjectViewModel>().subjects;
    for (var s in subjects) {
      if (s.subject_id == subjectId) {
        return '${s.subject_code} - ${s.subject_name}';
      }
    }
    return 'Subject $subjectId';
  }

  String scheduleLabel(Schedule s) {
    return '${subjectName(s.subject_id)} | ${s.day_of_week} '
        '${s.start_time}-${s.end_time} | ${s.room}';
  }

  String scheduleLabelById(int scheduleId) {
    final schedules = context.read<ScheduleViewModel>().schedules;
    for (var s in schedules) {
      if (s.schedule_id == scheduleId) {
        return scheduleLabel(s);
      }
    }
    return 'Schedule $scheduleId';
  }

  Grade? findGrade(List<Grade> grades, int enrollmentId) {
    for (var g in grades) {
      if (g.enrollment_id == enrollmentId) {
        return g;
      }
    }
    return null;
  }

  void showGradeForm(Enrollment enrollment, Grade? existing) {
    final valueController = TextEditingController(
      text: existing == null ? '' : existing.grade_value.toString(),
    );
    final remarksController = TextEditingController(
      text: existing?.remarks ?? '',
    );
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: lightBlue,
          title: Text(existing == null ? 'Add Grade' : 'Edit Grade'),
          content: SizedBox(
            width: 340,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: valueController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Grade (0 to 100)',
                    ),
                    validator: (value) {
                      final number = double.tryParse((value ?? '').trim());
                      if (number == null) {
                        return 'Grade must be a number';
                      }
                      if (number < 0 || number > 100) {
                        return 'Grade must be from 0 to 100';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: remarksController,
                    decoration: const InputDecoration(
                      labelText: 'Remarks (optional)',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final remarks = remarksController.text.trim();
                final grade = Grade(
                  grade_id: existing?.grade_id ?? 0,
                  enrollment_id: enrollment.enrollment_id,
                  grade_value: double.parse(valueController.text.trim()),
                  remarks: remarks.isEmpty ? null : remarks,
                  date_recorded: '',
                );

                final viewModel = context.read<GradeViewModel>();
                String? error;
                if (existing == null) {
                  error = await viewModel.addGrade(grade);
                } else {
                  error = await viewModel.updateGrade(grade);
                }

                if (!mounted) return;
                Navigator.pop(dialogContext);
                showMessage(error ?? 'Grade saved');
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void confirmDelete(Grade grade, String label) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: lightBlue,
          title: const Text('Delete Grade'),
          content: Text('Delete the grade for $label?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final viewModel = context.read<GradeViewModel>();
                final error = await viewModel.deleteGrade(grade.grade_id);
                if (!mounted) return;
                Navigator.pop(dialogContext);
                showMessage(error ?? 'Grade deleted');
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  Widget messageCard(String text) {
    return Center(
      child: Card(
        color: lightBlue,
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Text(text, style: TextStyle(fontSize: 16, color: darkBlue)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final students = context.watch<StudentViewModel>().students;
    final enrollmentViewModel = context.watch<EnrollmentViewModel>();
    final gradeViewModel = context.watch<GradeViewModel>();
    context.watch<ScheduleViewModel>();
    context.watch<SubjectViewModel>();

    final enrolled = enrollmentViewModel.enrollments
        .where((e) => e.status == 'Enrolled')
        .toList();

    Widget list;
    if (selectedStudentId == null) {
      list = messageCard('Choose a student to see the grades.');
    } else if (enrollmentViewModel.isLoading || gradeViewModel.isLoading) {
      list = const Center(child: CircularProgressIndicator());
    } else if (enrollmentViewModel.errorMessage != null) {
      list = messageCard(enrollmentViewModel.errorMessage!);
    } else if (gradeViewModel.errorMessage != null) {
      list = messageCard(gradeViewModel.errorMessage!);
    } else if (enrolled.isEmpty) {
      list = messageCard('This student has no enrolled subjects.');
    } else {
      list = ListView.builder(
        padding: const EdgeInsets.only(bottom: 30),
        itemCount: enrolled.length,
        itemBuilder: (context, index) {
          final enrollment = enrolled[index];
          final label = scheduleLabelById(enrollment.schedule_id);
          final grade = findGrade(gradeViewModel.grades, enrollment.enrollment_id);
          return Card(
            color: lightBlue,
            margin: const EdgeInsets.symmetric(horizontal: 70, vertical: 4),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: darkBlue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (grade == null) const Text('No grade yet'),
                  if (grade != null)
                    Text('Grade: ${grade.grade_value.toStringAsFixed(2)}'),
                  if (grade != null && grade.remarks != null)
                    Text('Remarks: ${grade.remarks}'),
                  if (grade != null) Text('Recorded on: ${grade.date_recorded}'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (grade == null)
                        ElevatedButton(
                          onPressed: () => showGradeForm(enrollment, null),
                          child: const Text('Add Grade'),
                        ),
                      if (grade != null)
                        ElevatedButton(
                          onPressed: () => showGradeForm(enrollment, grade),
                          child: const Text('Edit'),
                        ),
                      if (grade != null) const SizedBox(width: 8),
                      if (grade != null)
                        ElevatedButton(
                          onPressed: () => confirmDelete(grade, label),
                          child: const Text('Delete'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 9, 46, 109),
      appBar: AppBar(
        title: const Text('Grades'),
        backgroundColor: const Color.fromARGB(255, 180, 217, 247),
      ),
      body: Column(
        children: [
          Card(
            color: lightBlue,
            margin: const EdgeInsets.fromLTRB(70, 10, 70, 6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: DropdownButton<int>(
                value: selectedStudentId,
                isExpanded: true,
                hint: const Text('Choose a student'),
                items: [
                  for (var s in students)
                    DropdownMenuItem(
                      value: s.student_id,
                      child: Text('${s.student_id} - ${s.student_name}'),
                    ),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedStudentId = value;
                  });
                  if (value != null) {
                    context.read<EnrollmentViewModel>().loadForStudent(value);
                    context.read<GradeViewModel>().loadForStudent(value);
                  }
                },
              ),
            ),
          ),
          Expanded(child: list),
        ],
      ),
    );
  }
}