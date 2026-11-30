import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/student.dart';
import 'student_details_screen.dart';
import 'screens/student_list_screen.dart';
import 'screens/add_student_screen.dart';
import 'view_models/student_view_model.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => StudentViewModel(),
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
      initialRoute: '/student-list',
      routes: {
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
      },
    );
  }
}