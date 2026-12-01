import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/schedule.dart';
import '../view_models/schedule_view_model.dart';
import '../view_models/subject_view_model.dart';

class ScheduleListScreen extends StatefulWidget {
  const ScheduleListScreen({super.key});

  @override
  State<ScheduleListScreen> createState() => _ScheduleListScreenState();
}

class _ScheduleListScreenState extends State<ScheduleListScreen> {
  final darkBlue = const Color.fromARGB(255, 10, 70, 119);
  final lightBlue = const Color.fromARGB(255, 164, 211, 250);

  final days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<SubjectViewModel>().loadSubjects();
      context.read<ScheduleViewModel>().loadSchedules();
    });
  }

  String subjectName(int subjectId) {
    final subjects = context.read<SubjectViewModel>().subjects;
    for (var s in subjects) {
      if (s.subject_id == subjectId) {
        return s.subject_code + ' - ' + s.subject_name;
      }
    }
    return 'Subject ' + subjectId.toString();
  }

  String? checkTime(String? value) {
    final pattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');
    if (value == null || !pattern.hasMatch(value.trim())) {
      return 'Use 24-hour time like 08:30';
    }
    return null;
  }

  void showForm([Schedule? existing]) {
    final subjects = context.read<SubjectViewModel>().subjects;
    if (subjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a subject first.')),
      );
      return;
    }

    int? subjectId = existing?.subject_id;
    String day = existing?.day_of_week ?? 'Monday';
    final startController = TextEditingController(text: existing?.start_time);
    final endController = TextEditingController(text: existing?.end_time);
    final roomController = TextEditingController(text: existing?.room);
    final capacityController = TextEditingController(
      text: existing == null ? '' : existing.slot_capacity.toString(),
    );
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: lightBlue,
          title: Text(existing == null ? 'Add Schedule' : 'Edit Schedule'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 340,
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      initialValue: subjectId,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Subject'),
                      items: [
                        for (var s in subjects)
                          DropdownMenuItem(
                            value: s.subject_id,
                            child: Text(s.subject_code + ' - ' + s.subject_name),
                          ),
                      ],
                      onChanged: (value) => subjectId = value,
                      validator: (value) =>
                          value == null ? 'Choose a subject' : null,
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: day,
                      decoration: const InputDecoration(labelText: 'Day'),
                      items: [
                        for (var d in days)
                          DropdownMenuItem(value: d, child: Text(d)),
                      ],
                      onChanged: (value) => day = value!,
                    ),
                    TextFormField(
                      controller: startController,
                      decoration: const InputDecoration(
                        labelText: 'Start Time (like 08:30)',
                      ),
                      validator: checkTime,
                    ),
                    TextFormField(
                      controller: endController,
                      decoration: const InputDecoration(
                        labelText: 'End Time (like 10:00)',
                      ),
                      validator: (value) {
                        final error = checkTime(value);
                        if (error != null) return error;
                        if (value!.trim().compareTo(startController.text.trim()) <= 0) {
                          return 'End time must be later than start time';
                        }
                        return null;
                      },
                    ),
                    TextFormField(
                      controller: roomController,
                      decoration: const InputDecoration(labelText: 'Room'),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Room is required';
                        }
                        return null;
                      },
                    ),
                    TextFormField(
                      controller: capacityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Slot Capacity',
                      ),
                      validator: (value) {
                        final number = int.tryParse((value ?? '').trim());
                        if (number == null || number < 1) {
                          return 'Slot Capacity must be a number above 0';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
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

                final schedule = Schedule(
                  schedule_id: existing?.schedule_id ?? 0,
                  subject_id: subjectId!,
                  day_of_week: day,
                  start_time: startController.text.trim(),
                  end_time: endController.text.trim(),
                  room: roomController.text.trim(),
                  slot_capacity: int.parse(capacityController.text.trim()),
                );

                final viewModel = context.read<ScheduleViewModel>();
                String? error;
                if (existing == null) {
                  error = await viewModel.addSchedule(schedule);
                } else {
                  error = await viewModel.updateSchedule(schedule);
                }

                if (!mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(error ?? 'Schedule saved')),
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void confirmDelete(Schedule schedule) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: lightBlue,
          title: const Text('Delete Schedule'),
          content: Text(
            'Delete ' + schedule.day_of_week + ' schedule of ' +
                subjectName(schedule.subject_id) + '?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final viewModel = context.read<ScheduleViewModel>();
                final error = await viewModel.deleteSchedule(schedule.schedule_id);
                if (!mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(error ?? 'Schedule deleted')),
                );
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ScheduleViewModel>();
    context.watch<SubjectViewModel>();

    Widget body;
    if (viewModel.isLoading && viewModel.schedules.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (viewModel.errorMessage != null && viewModel.schedules.isEmpty) {
      body = Center(
        child: Card(
          color: lightBlue,
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  viewModel.errorMessage!,
                  style: TextStyle(color: darkBlue),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => viewModel.loadSchedules(),
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
      );
    } else if (viewModel.schedules.isEmpty) {
      body = Center(
        child: Card(
          color: lightBlue,
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Text(
              'No schedule found.',
              style: TextStyle(fontSize: 18, color: darkBlue),
            ),
          ),
        ),
      );
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.only(top: 10, bottom: 90),
        itemCount: viewModel.schedules.length,
        itemBuilder: (context, index) {
          final schedule = viewModel.schedules[index];
          return Card(
            color: lightBlue,
            margin: const EdgeInsets.symmetric(horizontal: 70, vertical: 4),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subjectName(schedule.subject_id),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: darkBlue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('Day: ' + schedule.day_of_week),
                  Text('Time: ' + schedule.start_time + ' - ' + schedule.end_time),
                  Text('Room: ' + schedule.room),
                  Text('Slot Capacity: ' + schedule.slot_capacity.toString()),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () => showForm(schedule),
                        child: const Text('Edit'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => confirmDelete(schedule),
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
        title: const Text('Schedules'),
        backgroundColor: const Color.fromARGB(255, 180, 217, 247),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Schedule'),
      ),
      body: body,
    );
  }
}