import '../../../../core/database/app_database.dart';
import '../../../../config/config.dart';
import '../models/task.dart';

/// Repository for Task CRUD operations
///
/// Handles all database operations for tasks, supporting
/// day-wise task management and statistics queries.
class TasksRepository {
  final AppDatabase _database = AppDatabase.instance;

  /// Get tasks for a specific date
  Future<List<Task>> getTasksForDate(DateTime date) async {
    final db = await _database.database;
    final dateStr = _dateToString(date);

    final maps = await db.query(
      AppConfig.tasksTable,
      where: '${TaskColumns.assignedDate} = ?',
      whereArgs: [dateStr],
    );

    return maps.map((map) => Task.fromMap(map)).toList();
  }

  /// Get all tasks
  Future<List<Task>> getAllTasks() async {
    final db = await _database.database;
    final maps = await db.query(
      AppConfig.tasksTable,
      orderBy: '${TaskColumns.assignedDate} DESC',
    );
    return maps.map((map) => Task.fromMap(map)).toList();
  }

  /// Get a single task by ID
  Future<Task?> getTaskById(String id) async {
    final db = await _database.database;
    final maps = await db.query(
      AppConfig.tasksTable,
      where: '${TaskColumns.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Task.fromMap(maps.first);
  }

  /// Insert a new task
  Future<void> insertTask(Task task) async {
    final db = await _database.database;
    await db.insert(AppConfig.tasksTable, task.toMap());
  }

  /// Update an existing task
  Future<void> updateTask(Task task) async {
    final db = await _database.database;
    await db.update(
      AppConfig.tasksTable,
      task.toMap(),
      where: '${TaskColumns.id} = ?',
      whereArgs: [task.id],
    );
  }

  /// Delete a task by ID
  Future<void> deleteTask(String id) async {
    final db = await _database.database;
    await db.delete(
      AppConfig.tasksTable,
      where: '${TaskColumns.id} = ?',
      whereArgs: [id],
    );
  }

  /// Toggle task completion status
  Future<Task?> toggleCompletion(String id) async {
    final task = await getTaskById(id);
    if (task == null) return null;

    final updatedTask = task.toggleCompletion();
    await updateTask(updatedTask);
    return updatedTask;
  }

  /// Get count of completed tasks for a date
  Future<int> getCompletedCountForDate(DateTime date) async {
    final db = await _database.database;
    final dateStr = _dateToString(date);

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) as count 
      FROM ${AppConfig.tasksTable} 
      WHERE ${TaskColumns.assignedDate} = ? 
        AND ${TaskColumns.isCompleted} = 1
    ''',
      [dateStr],
    );

    return result.first['count'] as int;
  }

  /// Get total task count for a date
  Future<int> getTotalCountForDate(DateTime date) async {
    final db = await _database.database;
    final dateStr = _dateToString(date);

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) as count 
      FROM ${AppConfig.tasksTable} 
      WHERE ${TaskColumns.assignedDate} = ?
    ''',
      [dateStr],
    );

    return result.first['count'] as int;
  }

  /// Check if all tasks for a date are completed
  Future<bool> areAllTasksCompleted(DateTime date) async {
    final total = await getTotalCountForDate(date);
    if (total == 0) return false;

    final completed = await getCompletedCountForDate(date);
    return completed == total;
  }

  /// Get completed tasks count for date range (for stats)
  Future<int> getCompletedCountForRange(DateTime start, DateTime end) async {
    final db = await _database.database;
    final startStr = _dateToString(start);
    final endStr = _dateToString(end);

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) as count 
      FROM ${AppConfig.tasksTable} 
      WHERE ${TaskColumns.assignedDate} >= ? 
        AND ${TaskColumns.assignedDate} <= ?
        AND ${TaskColumns.isCompleted} = 1
    ''',
      [startStr, endStr],
    );

    return result.first['count'] as int;
  }

  /// Get dates with all tasks completed (for streak calculation)
  Future<List<DateTime>> getDatesWithAllCompleted() async {
    final db = await _database.database;

    // Get dates where all tasks are completed
    final result = await db.rawQuery('''
      SELECT ${TaskColumns.assignedDate}, 
             COUNT(*) as total,
             SUM(${TaskColumns.isCompleted}) as completed
      FROM ${AppConfig.tasksTable}
      GROUP BY ${TaskColumns.assignedDate}
      HAVING total > 0 AND total = completed
      ORDER BY ${TaskColumns.assignedDate} DESC
    ''');

    return result.map((row) {
      final dateStr = row[TaskColumns.assignedDate] as String;
      return _stringToDate(dateStr);
    }).toList();
  }

  /// Get task completion by day of week (for best day stats)
  Future<Map<int, int>> getCompletionByDayOfWeek() async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT ${TaskColumns.assignedDate}, COUNT(*) as count
      FROM ${AppConfig.tasksTable}
      WHERE ${TaskColumns.isCompleted} = 1
      GROUP BY ${TaskColumns.assignedDate}
    ''');

    final dayCount = <int, int>{};
    for (final row in result) {
      final dateStr = row[TaskColumns.assignedDate] as String;
      final date = _stringToDate(dateStr);
      final dayOfWeek = date.weekday; // 1 = Monday, 7 = Sunday
      dayCount[dayOfWeek] = (dayCount[dayOfWeek] ?? 0) + (row['count'] as int);
    }

    return dayCount;
  }

  /// Helper: Convert date to string
  String _dateToString(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  /// Helper: Convert string to date
  DateTime _stringToDate(String dateStr) {
    final parts = dateStr.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }
}
