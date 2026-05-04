import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/course.dart';
import '../models/student.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'student_management.db';
  static const _dbVersion = 2;

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    String path;
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      final dir = await getApplicationDocumentsDirectory();
      path = p.join(dir.path, _dbName);
    } else {
      path = p.join(await getDatabasesPath(), _dbName);
    }
    return databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _dbVersion,
        onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _onCreate,
      ),
    );
  }

  Future<void> _onCreate(Database db, int v) async {
    await db.execute('''
      CREATE TABLE students (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        phone TEXT,
        address TEXT
      );
    ''');
    await db.execute('''
      CREATE TABLE courses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT NOT NULL UNIQUE,
        title TEXT NOT NULL,
        credits INTEGER NOT NULL DEFAULT 3
      );
    ''');
    await db.execute('''
      CREATE TABLE enrollments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        course_id INTEGER NOT NULL,
        UNIQUE(student_id, course_id),
        FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
        FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
      );
    ''');
    await db.execute('''
      CREATE TABLE admins (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      );
    ''');

    await db.insert('admins', {
      'username': 'admin',
      'password': hashPassword('admin123'),
    });

    final seedCourses = [
      {'code': 'CS101', 'title': 'Intro to Computer Science', 'credits': 3},
      {'code': 'CS201', 'title': 'Data Structures', 'credits': 4},
      {'code': 'MA101', 'title': 'Calculus I', 'credits': 3},
      {'code': 'EN101', 'title': 'English Composition', 'credits': 2},
    ];
    for (final c in seedCourses) {
      await db.insert('courses', c);
    }
  }

  static String hashPassword(String raw) =>
      sha256.convert(utf8.encode(raw)).toString();

  // -------- Auth --------
  Future<Student?> loginStudent(String email, String password) async {
    final db = await database;
    final rows = await db.query(
      'students',
      where: 'email = ? AND password = ?',
      whereArgs: [email.trim().toLowerCase(), hashPassword(password)],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Student.fromMap(rows.first);
  }

  Future<bool> loginAdmin(String username, String password) async {
    final db = await database;
    final rows = await db.query(
      'admins',
      where: 'username = ? AND password = ?',
      whereArgs: [username.trim(), hashPassword(password)],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  // -------- Students CRUD --------
  Future<int> createStudent(Student s) async {
    final db = await database;
    return db.insert('students', {
      'name': s.name,
      'email': s.email.trim().toLowerCase(),
      'password': hashPassword(s.password),
      'phone': s.phone,
      'address': s.address,
    });
  }

  Future<List<Student>> getAllStudents() async {
    final db = await database;
    final rows = await db.query('students', orderBy: 'name ASC');
    return rows.map(Student.fromMap).toList();
  }

  Future<Student?> getStudent(int id) async {
    final db = await database;
    final rows = await db.query('students', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : Student.fromMap(rows.first);
  }

  Future<int> updateStudentContact(int id, String phone, String address) async {
    final db = await database;
    return db.update(
      'students',
      {'phone': phone, 'address': address},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteStudent(int id) async {
    final db = await database;
    return db.delete('students', where: 'id = ?', whereArgs: [id]);
  }

  // -------- Courses CRUD --------
  Future<int> createCourse(Course c) async {
    final db = await database;
    return db.insert('courses', c.toMap());
  }

  Future<List<Course>> getAllCourses() async {
    final db = await database;
    final rows = await db.query('courses', orderBy: 'code ASC');
    return rows.map(Course.fromMap).toList();
  }

  Future<int> updateCourse(Course c) async {
    final db = await database;
    return db.update('courses', c.toMap(), where: 'id = ?', whereArgs: [c.id]);
  }

  Future<int> deleteCourse(int id) async {
    final db = await database;
    return db.delete('courses', where: 'id = ?', whereArgs: [id]);
  }

  // -------- Enrollments --------
  Future<List<Course>> getStudentCourses(int studentId) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT c.* FROM courses c
      INNER JOIN enrollments e ON e.course_id = c.id
      WHERE e.student_id = ?
      ORDER BY c.code ASC
    ''', [studentId]);
    return rows.map(Course.fromMap).toList();
  }

  Future<void> enrollStudent(int studentId, int courseId) async {
    final db = await database;
    await db.insert(
      'enrollments',
      {'student_id': studentId, 'course_id': courseId},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> unenrollStudent(int studentId, int courseId) async {
    final db = await database;
    await db.delete(
      'enrollments',
      where: 'student_id = ? AND course_id = ?',
      whereArgs: [studentId, courseId],
    );
  }

  Future<void> setEnrollments(int studentId, Set<int> courseIds) async {
    final db = await database;
    await db.transaction((tx) async {
      await tx.delete('enrollments', where: 'student_id = ?', whereArgs: [studentId]);
      for (final cid in courseIds) {
        await tx.insert('enrollments', {'student_id': studentId, 'course_id': cid});
      }
    });
  }
}
