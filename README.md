# Student Management System

A comprehensive cross-platform Flutter application designed to manage student registrations, courses, and enrollments using a local SQLite database. This project supports Android, iOS, Windows, macOS, and Linux.

## 🚀 Key Features

- **Multi-Role Authentication**: Dedicated login systems for both Students and Administrators.
- **Student Management**: Full CRUD (Create, Read, Update, Delete) operations for student profiles.
- **Course Catalog**: Administrators can manage a list of available courses with credit systems.
- **Enrollment System**: Flexible enrollment management allowing students to register for or drop courses.
- **Secure Storage**: Passwords are securely hashed using SHA-256 before being stored in the database.
- **Cross-Platform Support**: Optimized for both Mobile (SQLite) and Desktop (SQLite FFI) environments.
- **Modern UI**: Built with Material 3, custom theming, and the Plus Jakarta Sans font.

## 🛠️ Tech Stack

- **Framework**: [Flutter](https://flutter.dev)
- **Database**: [sqflite](https://pub.dev/packages/sqflite) (Mobile) & [sqflite_common_ffi](https://pub.dev/packages/sqflite_common_ffi) (Desktop)
- **Icons & Fonts**: [Google Fonts](https://pub.dev/packages/google_fonts)
- **Security**: [crypto](https://pub.dev/packages/crypto) (SHA-256 hashing)

## 📁 Project Structure

```text
lib/
├── db/              # Database helper and schema management
├── models/          # Data models (Student, Course)
├── screens/         # UI screens (Login, Dashboards, CRUD)
├── theme/           # App theme and styling
└── main.dart        # Entry point
```

## ⚙️ Setup & Installation

1.  **Clone the repository**:
    ```bash
    git clone <repository-url>
    ```

2.  **Install dependencies**:
    ```bash
    flutter pub get
    ```

3.  **Run the application**:
    ```bash
    flutter run
    ```

### Desktop Requirements (Windows/Linux/macOS)
The app uses `sqlite3` via FFI. Ensure that the SQLite library is available on your system if you are running on Desktop.

## 🔐 Default Admin Credentials

For testing purposes, a default administrator account is pre-seeded in the database:
- **Username**: `admin`
- **Password**: `admin123`

## 📝 Implementation Details

- **Database Helper**: The `DatabaseHelper` class implements the Singleton pattern and handles database initialization, schema versioning, and all SQL operations.
- **Foreign Keys**: Data integrity is maintained using SQL foreign key constraints with `ON DELETE CASCADE` for enrollments.
- **Responsive Theme**: The application uses a custom `AppTheme` with a slate/navy seed color and Material 3 components.

