import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/student.dart';
import 'view_models/student_view_model.dart';

class StudentDetailsScreen extends StatefulWidget {
  final Student student;

  const StudentDetailsScreen({super.key, required this.student});

  @override
  State<StudentDetailsScreen> createState() => _StudentDetailsScreenState();
}

class _StudentDetailsScreenState extends State<StudentDetailsScreen> {
  late Student student;

  @override
  void initState() {
    super.initState();
    student = widget.student;
  }

  Widget line(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 20,
          color: Color.fromARGB(255, 186, 220, 247),
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }

  Widget field(
    TextEditingController controller,
    String label, {
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    const dark = Color.fromARGB(255, 10, 70, 119);
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: dark),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: dark),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: dark),
        ),
      ),
    );
  }

  void editStudent() {
    final firstCtrl = TextEditingController(text: student.first_name ?? '');
    final lastCtrl = TextEditingController(text: student.last_name ?? '');
    final courseCtrl = TextEditingController(text: student.course ?? '');
    final yearCtrl =
        TextEditingController(text: student.year_level?.toString() ?? '');
    final emailCtrl = TextEditingController(text: student.email ?? '');
    final contactCtrl =
        TextEditingController(text: student.contact_number ?? '');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color.fromARGB(255, 164, 211, 250),
          title: const Text(
            'Edit Student',
            style: TextStyle(color: Color.fromARGB(255, 10, 70, 119)),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  field(firstCtrl, 'First Name'),
                  field(lastCtrl, 'Last Name'),
                  field(courseCtrl, 'Course'),
                  field(
                    yearCtrl,
                    'Year Level (1 to 4)',
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final text = (value ?? '').trim();
                      if (text.isEmpty) return null;
                      final year = int.tryParse(text);
                      if (year == null || year < 1 || year > 4) {
                        return 'Year Level must be from 1 to 4';
                      }
                      return null;
                    },
                  ),
                  field(
                    emailCtrl,
                    'Email Address',
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      final text = (value ?? '').trim();
                      if (text.isEmpty) return null;
                      if (!text.contains('@') ||
                          !text.contains('.') ||
                          text.contains(' ')) {
                        return 'Enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  field(contactCtrl, 'Contact Number'),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                String? emptyToNull(String value) {
                  final text = value.trim();
                  return text.isEmpty ? null : text;
                }

                final first = firstCtrl.text.trim();
                final last = lastCtrl.text.trim();
                final fullName = '$first $last'.trim();

                final updated = Student(
                  student_id: student.student_id,
                  student_name: fullName.isEmpty ? student.student_name : fullName,
                  program_id: student.program_id,
                  student_number: student.student_number,
                  first_name: emptyToNull(first),
                  last_name: emptyToNull(last),
                  email: emptyToNull(emailCtrl.text),
                  course: emptyToNull(courseCtrl.text),
                  year_level: int.tryParse(yearCtrl.text.trim()),
                  contact_number: emptyToNull(contactCtrl.text),
                  created_at: student.created_at,
                );

                final viewModel = context.read<StudentViewModel>();
                final messenger = ScaffoldMessenger.of(context);
                final dialogNavigator = Navigator.of(dialogContext);

                final error = await viewModel.updateStudent(updated);
                if (!mounted) return;
                dialogNavigator.pop();

                if (error == null) {
                  setState(() {
                    student = updated;
                  });
                  messenger.showSnackBar(
                    const SnackBar(content: Text('Student updated')),
                  );
                } else {
                  messenger.showSnackBar(SnackBar(content: Text(error)));
                }
              },
              child: const Text(
                'Save',
                style: TextStyle(color: Color.fromARGB(255, 10, 70, 119)),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Close',
                style: TextStyle(color: Color.fromARGB(255, 10, 70, 119)),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 9, 46, 109),
      appBar: AppBar(
        title: const Text('Student Details'),
        backgroundColor: const Color.fromARGB(255, 180, 217, 247),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const CircleAvatar(
                radius: 50,
                backgroundColor: Color.fromARGB(255, 164, 211, 250),
                child: Icon(
                  Icons.person,
                  size: 50,
                  color: Color.fromARGB(255, 10, 70, 119),
                ),
              ),
              const SizedBox(height: 20),
              line('Name: ${student.student_name}'),
              line('Student ID: ${student.student_id}'),
              line('Student Number: ${student.student_number ?? "Not set"}'),
              line('Course: ${student.course ?? "Not set"}'),
              line('Year Level: ${student.year_level?.toString() ?? "Not set"}'),
              line('Email: ${student.email ?? "Not set"}'),
              line('Contact Number: ${student.contact_number ?? "Not set"}'),
              line('Program ID: ${student.program_id?.toString() ?? "Not set"}'),
              const SizedBox(height: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 186, 220, 247),
                ),
                onPressed: editStudent,
                child: const Text(
                  'Edit',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color.fromARGB(255, 10, 70, 119),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}