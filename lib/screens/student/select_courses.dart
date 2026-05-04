import 'package:flutter/material.dart';

import '../../db/database_helper.dart';
import '../../models/course.dart';

class SelectCoursesScreen extends StatefulWidget {
  final int studentId;
  const SelectCoursesScreen({super.key, required this.studentId});

  @override
  State<SelectCoursesScreen> createState() => _SelectCoursesScreenState();
}

class _SelectCoursesScreenState extends State<SelectCoursesScreen> {
  List<Course> _all = [];
  Set<int> _selected = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = DatabaseHelper.instance;
    final all = await db.getAllCourses();
    final mine = await db.getStudentCourses(widget.studentId);
    setState(() {
      _all = all;
      _selected = mine.map((e) => e.id!).toSet();
      _loading = false;
    });
  }

  Future<void> _save() async {
    await DatabaseHelper.instance.setEnrollments(widget.studentId, _selected);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Enrollments saved')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Courses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loading ? null : _save,
        icon: const Icon(Icons.save),
        label: const Text('Save'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _all.isEmpty
              ? const Center(child: Text('No courses available.'))
              : ListView(
                  children: _all.map((c) {
                    final checked = _selected.contains(c.id);
                    return CheckboxListTile(
                      value: checked,
                      title: Text('${c.code} — ${c.title}'),
                      subtitle: Text('${c.credits} credits'),
                      onChanged: (v) {
                        setState(() {
                          if (v == true) {
                            _selected.add(c.id!);
                          } else {
                            _selected.remove(c.id!);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
    );
  }
}
