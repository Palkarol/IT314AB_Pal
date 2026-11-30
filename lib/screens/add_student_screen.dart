import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/student.dart';
import '../view_models/student_view_model.dart';

class AddStudentScreen extends StatefulWidget {
  const AddStudentScreen({super.key});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final studentNumberController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final courseController = TextEditingController();
  final yearLevelController = TextEditingController();
  final emailController = TextEditingController();
  final contactController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool saving = false;

  @override
  void dispose() {
    studentNumberController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    courseController.dispose();
    yearLevelController.dispose();
    emailController.dispose();
    contactController.dispose();
    super.dispose();
  }

  InputDecoration decoration(String label) {
    const light = Color.fromARGB(255, 186, 220, 247);
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: light),
      errorStyle: const TextStyle(color: Colors.yellowAccent),
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: light),
      ),
      errorBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.yellowAccent),
      ),
      focusedErrorBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.yellowAccent, width: 2),
      ),
    );
  }

  Widget field(
    TextEditingController controller,
    String label, {
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        style: const TextStyle(color: Color.fromARGB(255, 186, 220, 247)),
        decoration: decoration(label),
      ),
    );
  }

  String? required(String? value, String message) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;

    final viewModel = context.read<StudentViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final first = firstNameController.text.trim();
    final last = lastNameController.text.trim();
    final contact = contactController.text.trim();

    // student_id is assigned by the repository (next number after the highest).
    final newStudent = Student(
      student_id: 0,
      student_name: '$first $last',
      student_number: studentNumberController.text.trim(),
      first_name: first,
      last_name: last,
      email: emailController.text.trim(),
      course: courseController.text.trim(),
      year_level: int.parse(yearLevelController.text.trim()),
      contact_number: contact.isEmpty ? null : contact,
    );

    setState(() {
      saving = true;
    });
    final error = await viewModel.addStudent(newStudent);
    if (!mounted) return;
    setState(() {
      saving = false;
    });

    if (error == null) {
      messenger.showSnackBar(const SnackBar(content: Text('Student added')));
      navigator.pop();
    } else {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    const light = Color.fromARGB(255, 186, 220, 247);
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 9, 46, 109),
      appBar: AppBar(
        title: const Text('Add Student'),
        backgroundColor: const Color.fromARGB(255, 180, 217, 247),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'New Student',
                  style: TextStyle(
                    fontSize: 24,
                    color: light,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                field(
                  studentNumberController,
                  'Student Number',
                  validator: (value) {
                    final text = (value ?? '').trim();
                    if (text.isEmpty) return 'Student Number is required';
                    final exists = context
                        .read<StudentViewModel>()
                        .students
                        .any((s) => s.student_number == text);
                    if (exists) return 'Student Number already exists';
                    return null;
                  },
                ),
                field(
                  firstNameController,
                  'First Name',
                  validator: (v) => required(v, 'First Name is required'),
                ),
                field(
                  lastNameController,
                  'Last Name',
                  validator: (v) => required(v, 'Last Name is required'),
                ),
                field(
                  courseController,
                  'Course',
                  validator: (v) => required(v, 'Course is required'),
                ),
                field(
                  yearLevelController,
                  'Year Level',
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Year Level is required';
                    }
                    final year = int.tryParse(value.trim());
                    if (year == null) return 'Year Level must be a number';
                    if (year < 1 || year > 4) {
                      return 'Year Level must be from 1 to 4';
                    }
                    return null;
                  },
                ),
                field(
                  emailController,
                  'Email Address',
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    final text = (value ?? '').trim();
                    if (text.isEmpty) return 'Email Address is required';
                    if (!text.contains('@') ||
                        !text.contains('.') ||
                        text.contains(' ')) {
                      return 'Enter a valid email address';
                    }
                    final exists = context
                        .read<StudentViewModel>()
                        .students
                        .any((s) => s.email?.toLowerCase() == text.toLowerCase());
                    if (exists) return 'Email Address already exists';
                    return null;
                  },
                ),
                field(
                  contactController,
                  'Contact Number (optional)',
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 129, 190, 240),
                  ),
                  onPressed: saving ? null : submit,
                  child: Text(
                    saving ? 'Saving...' : 'Submit',
                    style: const TextStyle(
                      color: Color.fromARGB(255, 10, 70, 119),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}