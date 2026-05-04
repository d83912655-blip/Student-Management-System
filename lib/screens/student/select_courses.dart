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
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _all.length,
                  itemBuilder: (context, i) {
                    final c = _all[i];
                    final checked = _selected.contains(c.id);
                    return Card(
                      elevation: checked ? 4 : 0,
                      margin: const EdgeInsets.only(bottom: 12),
                      color: checked
                          ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3)
                          : Theme.of(context).colorScheme.surface,
                      child: CheckboxListTile(
                        value: checked,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        title: Text('${c.code} — ${c.title}',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${c.credits} Credits'),
                        onChanged: (v) {
                          setState(() {
                            if (v == true) {
                              _selected.add(c.id!);
                            } else {
                              _selected.remove(c.id!);
                            }
                          });
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
