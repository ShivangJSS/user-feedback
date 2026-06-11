import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Low level SQLite database wrapper.
///
/// Responsible only for opening the database connection and defining the
/// schema. All higher-level CRUD operations live in
/// `lib/data/services/database_service.dart`, which depends on this class.
class AppDatabase {
  static const String _dbName = 'user_feedback_app.db';
  static const int _dbVersion = 1;

  static const String tableFeedback = 'feedback';

  Database? _database;

  /// Returns the open database, opening (and creating, if necessary) it
  /// on first access.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableFeedback (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        device_owner_name TEXT NOT NULL,
        device_owner_email TEXT NOT NULL,
        user_name TEXT NOT NULL,
        user_email TEXT NOT NULL,
        user_contact TEXT NOT NULL,
        bug_title TEXT NOT NULL,
        bug_description TEXT NOT NULL,
        media_paths TEXT NOT NULL,
        device_model TEXT NOT NULL,
        device_os TEXT NOT NULL,
        device_os_version TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  /// Closes the underlying database connection. Mainly useful for tests.
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
