import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/student.dart';
import 'student_details_screen.dart';
import 'screens/home_screen.dart';
import 'screens/student_list_screen.dart';
import 'screens/add_student_screen.dart';
import 'screens/subject_list_screen.dart';
import 'screens/schedule_list_screen.dart';
import 'screens/enrollment_screen.dart';
import 'screens/grade_screen.dart';
import 'view_models/student_view_model.dart';
import 'view_models/subject_view_model.dart';
import 'view_models/schedule_view_model.dart';
import 'view_models/enrollment_view_model.dart';
import 'view_models/grade_view_model.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StudentViewModel()),
        ChangeNotifierProvider(create: (_) => SubjectViewModel()),
        ChangeNotifierProvider(create: (_) => ScheduleViewModel()),
        ChangeNotifierProvider(create: (_) => EnrollmentViewModel()),
        ChangeNotifierProvider(create: (_) => GradeViewModel()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My First Flutter Application',
      initialRoute: '/home',
      routes: {
        '/home': (context) {
          return const HomeScreen();
        },
        '/student-list': (context) {
          return const StudentListScreen();
        },
        '/student-details': (context) {
          Student student =
              ModalRoute.of(context)!.settings.arguments as Student;
          return StudentDetailsScreen(student: student);
        },
        '/add-student': (context) {
          return const AddStudentScreen();
        },
        '/subject-list': (context) {
          return const SubjectListScreen();
        },
        '/schedule-list': (context) {
          return const ScheduleListScreen();
        },
        '/enrollment': (context) {
          return const EnrollmentScreen();
        },
        '/grades': (context) {
          return const GradeScreen();
        },
      },
    );
  }
}