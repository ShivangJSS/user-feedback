import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../models/feedback_entry.dart';

/// Dedicated service layer that handles all database operations related
/// to feedback entries.
///
/// All BLoCs interact with the database exclusively through this service —
/// they never touch [AppDatabase] or `sqflite` directly. This keeps
/// persistence concerns isolated and easy to swap out (e.g. for tests).
class DatabaseService {
  final AppDatabase _appDatabase;

  DatabaseService(this._appDatabase);

  /// Inserts a new feedback entry and returns its generated id.
  Future<int> insertFeedback(FeedbackEntry entry) async {
    final db = await _appDatabase.database;
    return db.insert(AppDatabase.tableFeedback, entry.toMap()
      ..remove('id'));
  }

  /// Returns every feedback entry stored on the device, most recent first.
  Future<List<FeedbackEntry>> getAllFeedback() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.tableFeedback,
      orderBy: 'created_at DESC',
    );
    return rows.map(FeedbackEntry.fromMap).toList();
  }

  /// Deletes a feedback entry by its id.
  Future<int> deleteFeedback(int id) async {
    final db = await _appDatabase.database;
    return db.delete(
      AppDatabase.tableFeedback,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Returns the total number of stored feedback entries.
  Future<int> count() async {
    final db = await _appDatabase.database;
    final result =
        await db.rawQuery('SELECT COUNT(*) AS c FROM ${AppDatabase.tableFeedback}');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
