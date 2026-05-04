import 'package:flutter/material.dart';

import '../../db/database_helper.dart';
import '../../models/course.dart';
import '../../models/student.dart';
import '../../theme/theme_controller.dart';
import '../login_screen.dart';
import 'profile_screen.dart';
import 'select_courses.dart';

class StudentDashboard extends StatefulWidget {
  final int studentId;
  const StudentDashboard({super.key, required this.studentId});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  Student? _student;
  List<Course> _courses = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final db = DatabaseHelper.instance;
    final s = await db.getStudent(widget.studentId);
    final c = await db.getStudentCourses(widget.studentId);
    setState(() {
      _student = s;
      _courses = c;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = _student;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Dashboard'),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            ),
          ),
        ],
      ),
      body: _loading || s == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                child: Text(
                                  s.name.isEmpty ? '?' : s.name[0].toUpperCase(),
                                  style: const TextStyle(fontSize: 22),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(s.name,
                                        style: Theme.of(context).textTheme.titleLarge),
                                    Text(s.email,
                                        style: Theme.of(context).textTheme.bodyMedium),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          _row(Icons.phone, s.phone),
                          const SizedBox(height: 6),
                          _row(Icons.home, s.address),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          icon: const Icon(Icons.edit),
                          label: const Text('Edit Profile'),
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProfileScreen(student: s),
                              ),
                            );
                            _load();
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.tonalIcon(
                          icon: const Icon(Icons.book),
                          label: const Text('Select Courses'),
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SelectCoursesScreen(studentId: s.id!),
                              ),
                            );
                            _load();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('My Courses',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (_courses.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Not enrolled in any courses yet.'),
                      ),
                    )
                  else
                    ..._courses.map((c) => Card(
                          child: ListTile(
                            leading: const Icon(Icons.menu_book),
                            title: Text('${c.code} — ${c.title}'),
                            subtitle: Text('${c.credits} credits'),
                          ),
                        )),
                ],
              ),
            ),
    );
  }

  Widget _row(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.black54),
        const SizedBox(width: 8),
        Expanded(child: Text(text.isEmpty ? '—' : text)),
      ],
    );
  }
}
