# student_registration_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Brief Report

This project implements a local Student Management System using SQLite.

- **Purpose:** Manage students, courses, and enrollments in a Flutter app.
- **DB manager:** `DatabaseHelper` handles DB init, schema creation, CRUD, auth, and enrollments.
- **Schema:** `students` (id, name, email unique, password hashed, phone, address), `courses` (id, code unique, title, credits), `enrollments` (student_id, course_id, unique pair, foreign keys with cascade), `admins` (seeded admin user).
- **Security:** Passwords are hashed with SHA-256 (consider upgrading to salted bcrypt/Argon2).
- **Features:** Student & course CRUD, enrollment management, student/admin login, seeded sample data.

## Working Project Explanation

- **Entry point:** `lib/main.dart` boots the app, applies theme from `ThemeController`, and shows `LoginScreen`.
- **Login flow:** `LoginScreen` lets user select Student or Admin; calls `DatabaseHelper.loginStudent()` or `loginAdmin()` and navigates to `StudentDashboard` or `AdminDashboard` on success.
- **Database location:** On desktop the DB file is stored in the application documents directory as `student_management.db`; on mobile it uses the default `getDatabasesPath()`.
- **How UI talks to DB:** UI screens call `DatabaseHelper.instance` methods directly to perform queries and updates (create student, list courses, enrollments, etc.).
- **Notes & next steps:** Add stronger password hashing (bcrypt/Argon2), implement `onUpgrade` migrations, add input validation and unit tests for DB operations.

---

If you want, I can implement stronger password hashing, add migration scaffolding, or add tests—tell me which.
