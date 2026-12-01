import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget menuButton(
    BuildContext context,
    IconData icon,
    String label,
    String route,
  ) {
    const dark = Color.fromARGB(255, 10, 70, 119);
    return SizedBox(
      width: 280,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color.fromARGB(255, 129, 190, 240),
          padding: const EdgeInsets.symmetric(vertical: 18),
        ),
        onPressed: () => Navigator.pushNamed(context, route),
        icon: Icon(icon, color: dark),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            color: dark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 9, 46, 109),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Enrollment Management System',
              style: TextStyle(
                fontSize: 26,
                color: Color.fromARGB(255, 186, 220, 247),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),
            menuButton(context, Icons.people, 'Students', '/student-list'),
            const SizedBox(height: 12),
            menuButton(context, Icons.menu_book, 'Subjects', '/subject-list'),
            const SizedBox(height: 12),
            menuButton(context, Icons.schedule, 'Schedules', '/schedule-list'),
            const SizedBox(height: 12),
            menuButton(context, Icons.how_to_reg, 'Enrollment', '/enrollment'),
            const SizedBox(height: 12),
            menuButton(context, Icons.grade, 'Grades', '/grades'),
          ],
        ),
      ),
    );
  }
}