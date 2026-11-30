import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/student.dart';
import '../view_models/student_view_model.dart';

String name = "Karol Raphael S. Pal";
String course = "BSIT-3";
int age = 21;
String birthdate = "April 28, 2005";
String hobby = "Sleeping";
double height = 5.1;
bool studentsStatus = true;
String variableName = "assets/images/image.png";

class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  static const dark = Color.fromARGB(255, 10, 70, 119);
  static const lightCard = Color.fromARGB(255, 164, 211, 250);
  static const button = Color.fromARGB(255, 129, 190, 240);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentViewModel>().loadStudents();
    });
  }

  Widget bigText(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 20,
        color: dark,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget smallText(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 10,
        color: dark,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget actionButton(String label, VoidCallback onPressed) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(backgroundColor: button),
      onPressed: onPressed,
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          color: dark,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Future<void> confirmDelete(Student student) async {
    final viewModel = context.read<StudentViewModel>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: lightCard,
          title: const Text('Delete Student', style: TextStyle(color: dark)),
          content: Text(
            'Delete ${student.student_name}? This cannot be undone.',
            style: const TextStyle(color: dark),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel', style: TextStyle(color: dark)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete', style: TextStyle(color: dark)),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    final error = await viewModel.deleteStudent(student.student_id);
    messenger.showSnackBar(SnackBar(content: Text(error ?? 'Student deleted')));
  }

  Widget loadingView() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Color.fromARGB(255, 164, 211, 250)),
          SizedBox(height: 16),
          Text(
            "Loading Student Directory...",
            style: TextStyle(
              fontSize: 18,
              color: Color.fromARGB(255, 186, 220, 247),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget messageCard(
    IconData icon,
    String title,
    String subtitle,
    String buttonLabel,
    VoidCallback onPressed,
  ) {
    return Center(
      child: Card(
        color: lightCard,
        elevation: 12,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 70, vertical: 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 60, color: dark),
              const SizedBox(height: 10),
              bigText(title),
              const SizedBox(height: 5),
              Text(subtitle, style: const TextStyle(fontSize: 14, color: dark)),
              const SizedBox(height: 15),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: button),
                onPressed: onPressed,
                child: Text(
                  buttonLabel,
                  style: const TextStyle(fontSize: 12, color: dark),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget profileCard() {
    return Center(
      child: SizedBox(
        width: 500,
        height: 400,
        child: Card(
          color: lightCard,
          elevation: 12,
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(variableName, width: 100, height: 100),
                bigText(name),
                const SizedBox(height: 10),
                bigText(course),
                const SizedBox(height: 10),
                bigText("August 31,2026"),
                const SizedBox(height: 10),
                bigText("Hobby: $hobby"),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    bigText("Age: $age"),
                    const SizedBox(width: 10),
                    bigText("Birthdate: $birthdate"),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget favoritesCard() {
    return Center(
      child: SizedBox(
        width: 500,
        height: 400,
        child: Card(
          color: lightCard,
          elevation: 12,
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset("assets/images/image.png", width: 100, height: 100),
                bigText("My Favorites"),
                const Divider(
                  color: dark,
                  thickness: 2,
                  indent: 90,
                  endIndent: 90,
                ),
                const SizedBox(height: 10),
                bigText("Game: Gossip Harbor"),
                const SizedBox(height: 10),
                bigText("Food: Chicken"),
                const SizedBox(height: 10),
                bigText("Movie: Infinity War"),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget studentCard(Student student) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 70, vertical: 1),
      child: GestureDetector(
        onTap: () {
          Navigator.pushNamed(context, '/student-details', arguments: student);
        },
        child: Card(
          color: lightCard,
          elevation: 12,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Color.fromARGB(255, 186, 220, 247),
                  child: Icon(Icons.person, size: 30, color: dark),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      smallText("Name: ${student.student_name}"),
                      smallText("Course: ${student.course ?? "Not set"}"),
                      smallText(
                        "Year Level: ${student.year_level?.toString() ?? "Not set"}",
                      ),
                      smallText("Student ID: ${student.student_id}"),
                      smallText(
                        "Student Number: ${student.student_number ?? "Not set"}",
                      ),
                      smallText("Email: ${student.email ?? "Not set"}"),
                      smallText(
                        "Contact Number: ${student.contact_number ?? "Not set"}",
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [
                          actionButton("Edit", () {
                            Navigator.pushNamed(
                              context,
                              '/student-details',
                              arguments: student,
                            );
                          }),
                          actionButton("Delete", () => confirmDelete(student)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<StudentViewModel>();
    final students = [...viewModel.students]
      ..sort(
        (a, b) => a.student_name
            .toLowerCase()
            .compareTo(b.student_name.toLowerCase()),
      );

    Widget body;
    if (viewModel.isLoading && students.isEmpty) {
      body = loadingView();
    } else if (viewModel.errorMessage != null && students.isEmpty) {
      body = messageCard(
        Icons.cloud_off,
        "Connection problem",
        viewModel.errorMessage!,
        "Try Again",
        () => viewModel.loadStudents(),
      );
    } else if (students.isEmpty) {
      body = messageCard(
        Icons.people_outline,
        "No student found.",
        "Student list is empty.",
        "Reload",
        () => viewModel.loadStudents(),
      );
    } else {
      body = ListView.builder(
        itemCount: students.length + 2,
        itemBuilder: (context, index) {
          if (index == 0) return profileCard();
          if (index == 1) return favoritesCard();
          return studentCard(students[index - 2]);
        },
      );
    }

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 9, 46, 109),
	appBar: AppBar(
        title: const Text('Students'),
        backgroundColor: const Color.fromARGB(255, 180, 217, 247),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color.fromARGB(255, 129, 190, 240),
        onPressed: () {
          Navigator.pushNamed(context, '/add-student');
        },
        icon: const Icon(Icons.add, color: dark),
        label: const Text(
          'Add Student',
          style: TextStyle(color: dark, fontWeight: FontWeight.bold),
        ),
      ),
      body: body,
    );
  }
}