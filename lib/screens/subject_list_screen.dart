import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/subject.dart';
import '../view_models/subject_view_model.dart';

class SubjectListScreen extends StatefulWidget {
  const SubjectListScreen({super.key});

  @override
  State<SubjectListScreen> createState() => _SubjectListScreenState();
}

class _SubjectListScreenState extends State<SubjectListScreen> {
  static const dark = Color.fromARGB(255, 10, 70, 119);
  static const lightCard = Color.fromARGB(255, 164, 211, 250);
  static const button = Color.fromARGB(255, 129, 190, 240);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SubjectViewModel>().loadSubjects();
    });
  }

  Widget field(
    TextEditingController controller,
    String label, {
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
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

  void showSubjectForm([Subject? existing]) {
    final codeCtrl = TextEditingController(text: existing?.subject_code ?? '');
    final nameCtrl = TextEditingController(text: existing?.subject_name ?? '');
    final unitsCtrl =
        TextEditingController(text: existing?.units.toString() ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: lightCard,
          title: Text(
            existing == null ? 'Add Subject' : 'Edit Subject',
            style: const TextStyle(color: dark),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  field(
                    codeCtrl,
                    'Subject Code',
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Subject Code is required'
                        : null,
                  ),
                  field(
                    nameCtrl,
                    'Subject Name',
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Subject Name is required'
                        : null,
                  ),
                  field(
                    unitsCtrl,
                    'Units (1 to 6)',
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final units = int.tryParse((value ?? '').trim());
                      if (units == null) return 'Units must be a number';
                      if (units < 1 || units > 6) {
                        return 'Units must be from 1 to 6';
                      }
                      return null;
                    },
                  ),
                  field(descCtrl, 'Description (optional)'),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final viewModel = context.read<SubjectViewModel>();
                final messenger = ScaffoldMessenger.of(context);
                final dialogNavigator = Navigator.of(dialogContext);

                final description = descCtrl.text.trim();
                final subject = Subject(
                  subject_id: existing?.subject_id ?? 0,
                  subject_code: codeCtrl.text.trim(),
                  subject_name: nameCtrl.text.trim(),
                  units: int.parse(unitsCtrl.text.trim()),
                  description: description.isEmpty ? null : description,
                );

                final error = existing == null
                    ? await viewModel.addSubject(subject)
                    : await viewModel.updateSubject(subject);
                if (!mounted) return;
                dialogNavigator.pop();
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      error ??
                          (existing == null
                              ? 'Subject added'
                              : 'Subject updated'),
                    ),
                  ),
                );
              },
              child: const Text('Save', style: TextStyle(color: dark)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel', style: TextStyle(color: dark)),
            ),
          ],
        );
      },
    );
  }

  Future<void> confirmDelete(Subject subject) async {
    final viewModel = context.read<SubjectViewModel>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: lightCard,
          title: const Text('Delete Subject', style: TextStyle(color: dark)),
          content: Text(
            'Delete ${subject.subject_code} - ${subject.subject_name}? '
            'This cannot be undone.',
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

    final error = await viewModel.deleteSubject(subject.subject_id);
    messenger.showSnackBar(SnackBar(content: Text(error ?? 'Subject deleted')));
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
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  color: dark,
                  fontWeight: FontWeight.bold,
                ),
              ),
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

  Widget subjectCard(Subject subject) {
    const text = TextStyle(
      fontSize: 12,
      color: dark,
      fontWeight: FontWeight.bold,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 70, vertical: 1),
      child: Card(
        color: lightCard,
        elevation: 12,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${subject.subject_code} - ${subject.subject_name}',
                style: const TextStyle(
                  fontSize: 16,
                  color: dark,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text('Units: ${subject.units}', style: text),
              Text(
                'Description: ${subject.description ?? "Not set"}',
                style: text,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  actionButton('Edit', () => showSubjectForm(subject)),
                  actionButton('Delete', () => confirmDelete(subject)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SubjectViewModel>();
    final subjects = viewModel.subjects;

    Widget body;
    if (viewModel.isLoading && subjects.isEmpty) {
      body = const Center(
        child: CircularProgressIndicator(
          color: Color.fromARGB(255, 164, 211, 250),
        ),
      );
    } else if (viewModel.errorMessage != null && subjects.isEmpty) {
      body = messageCard(
        Icons.cloud_off,
        'Connection problem',
        viewModel.errorMessage!,
        'Try Again',
        () => viewModel.loadSubjects(),
      );
    } else if (subjects.isEmpty) {
      body = messageCard(
        Icons.menu_book_outlined,
        'No subject found.',
        'Subject list is empty.',
        'Reload',
        () => viewModel.loadSubjects(),
      );
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.only(top: 10, bottom: 90),
        itemCount: subjects.length,
        itemBuilder: (context, index) => subjectCard(subjects[index]),
      );
    }

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 9, 46, 109),
      appBar: AppBar(
        title: const Text('Subjects'),
        backgroundColor: const Color.fromARGB(255, 180, 217, 247),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: button,
        onPressed: () => showSubjectForm(),
        icon: const Icon(Icons.add, color: dark),
        label: const Text(
          'Add Subject',
          style: TextStyle(color: dark, fontWeight: FontWeight.bold),
        ),
      ),
      body: body,
    );
  }
}