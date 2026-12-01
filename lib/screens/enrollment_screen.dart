import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/schedule.dart';
import '../view_models/enrollment_view_model.dart';
import '../view_models/schedule_view_model.dart';
import '../view_models/student_view_model.dart';
import '../view_models/subject_view_model.dart';

class EnrollmentScreen extends StatefulWidget {
  const EnrollmentScreen({super.key});

  @override
  State<EnrollmentScreen> createState() => _EnrollmentScreenState();
}

class _EnrollmentScreenState extends State<EnrollmentScreen> {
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

  void showEnrollDialog() {
    if (selectedStudentId == null) {
      showMessage('Choose a student first.');
      return;
    }
    final schedules = context.read<ScheduleViewModel>().schedules;
    if (schedules.isEmpty) {
      showMessage('Add a schedule first.');
      return;
    }

    int? scheduleId;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: lightBlue,
          title: const Text('Enroll Student'),
          content: SizedBox(
            width: 420,
            child: DropdownButtonFormField<int>(
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Schedule'),
              items: [
                for (var s in schedules)
                  DropdownMenuItem(
                    value: s.schedule_id,
                    child: Text(scheduleLabel(s)),
                  ),
              ],
              onChanged: (value) => scheduleId = value,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (scheduleId == null) {
                  showMessage('Choose a schedule.');
                  return;
                }
                final viewModel = context.read<EnrollmentViewModel>();
                final error = await viewModel.enroll(
                  selectedStudentId!,
                  scheduleId!,
                );
                if (!mounted) return;
                Navigator.pop(dialogContext);
                showMessage(error ?? 'Student enrolled');
              },
              child: const Text('Enroll'),
            ),
          ],
        );
      },
    );
  }

  void confirmDrop(int enrollmentId, String label) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: lightBlue,
          title: const Text('Drop Subject'),
          content: Text('Drop $label?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final viewModel = context.read<EnrollmentViewModel>();
                final error = await viewModel.drop(
                  enrollmentId,
                  selectedStudentId!,
                );
                if (!mounted) return;
                Navigator.pop(dialogContext);
                showMessage(error ?? 'Subject dropped');
              },
              child: const Text('Drop'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final students = context.watch<StudentViewModel>().students;
    final viewModel = context.watch<EnrollmentViewModel>();
    context.watch<ScheduleViewModel>();
    context.watch<SubjectViewModel>();

    Widget list;
    if (selectedStudentId == null) {
      list = Center(
        child: Card(
          color: lightBlue,
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Text(
              'Choose a student to see the enrolled subjects.',
              style: TextStyle(fontSize: 16, color: darkBlue),
            ),
          ),
        ),
      );
    } else if (viewModel.isLoading && viewModel.enrollments.isEmpty) {
      list = const Center(child: CircularProgressIndicator());
    } else if (viewModel.errorMessage != null && viewModel.enrollments.isEmpty) {
      list = Center(
        child: Card(
          color: lightBlue,
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Text(
              viewModel.errorMessage!,
              style: TextStyle(color: darkBlue),
            ),
          ),
        ),
      );
    } else if (viewModel.enrollments.isEmpty) {
      list = Center(
        child: Card(
          color: lightBlue,
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Text(
              'This student has no enrollments yet.',
              style: TextStyle(fontSize: 16, color: darkBlue),
            ),
          ),
        ),
      );
    } else {
      list = ListView.builder(
        padding: const EdgeInsets.only(bottom: 90),
        itemCount: viewModel.enrollments.length,
        itemBuilder: (context, index) {
          final enrollment = viewModel.enrollments[index];
          final label = scheduleLabelById(enrollment.schedule_id);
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
                  Text('Status: ${enrollment.status}'),
                  Text('Enrolled on: ${enrollment.enrolled_at}'),
                  const SizedBox(height: 10),
                  if (enrollment.status == 'Enrolled')
                    ElevatedButton(
                      onPressed: () =>
                          confirmDrop(enrollment.enrollment_id, label),
                      child: const Text('Drop'),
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
        title: const Text('Enrollment'),
        backgroundColor: const Color.fromARGB(255, 180, 217, 247),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: showEnrollDialog,
        icon: const Icon(Icons.add),
        label: const Text('Enroll Student'),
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