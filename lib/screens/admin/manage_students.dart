import 'package:flutter/material.dart';

import '../../db/database_helper.dart';
import '../../models/student.dart';
import 'assign_courses.dart';
import 'register_student.dart';

class ManageStudentsScreen extends StatefulWidget {
  final bool assignMode;
  const ManageStudentsScreen({super.key, this.assignMode = false});

  @override
  State<ManageStudentsScreen> createState() => _ManageStudentsScreenState();
}

class _ManageStudentsScreenState extends State<ManageStudentsScreen> {
  late Future<List<Student>> _future;

  @override
  void initState() {
    super.initState();
    _future = DatabaseHelper.instance.getAllStudents();
  }

  void _reload() {
    setState(() => _future = DatabaseHelper.instance.getAllStudents());
  }

  Future<void> _confirmDelete(Student s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete student?'),
        content: Text('This will permanently remove ${s.name} and their enrollments.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await DatabaseHelper.instance.deleteStudent(s.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${s.name} deleted')));
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.assignMode ? 'Assign Courses' : 'Manage Students'),
        actions: [
          if (!widget.assignMode)
            IconButton(
              tooltip: 'Add student',
              icon: const Icon(Icons.person_add),
              onPressed: () async {
                final added = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterStudentScreen()),
                );
                if (added == true) _reload();
              },
            ),
        ],
      ),
      body: FutureBuilder<List<Student>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data ?? [];
          if (list.isEmpty) {
            return const Center(child: Text('No students yet.'));
          }
          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView.separated(
              itemCount: list.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final s = list[i];
                return ListTile(
                  leading: CircleAvatar(child: Text(s.name.isEmpty ? '?' : s.name[0].toUpperCase())),
                  title: Text(s.name),
                  subtitle: Text('${s.email}\n${s.phone}'),
                  isThreeLine: true,
                  trailing: widget.assignMode
                      ? const Icon(Icons.chevron_right)
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Assign courses',
                              icon: const Icon(Icons.assignment),
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AssignCoursesScreen(student: s),
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Delete',
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _confirmDelete(s),
                            ),
                          ],
                        ),
                  onTap: widget.assignMode
                      ? () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AssignCoursesScreen(student: s),
                            ),
                          )
                      : null,
                );
              },
            ),
          );
        },
      ),
    );
  }
}
