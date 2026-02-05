import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../../config/config.dart';

/// Database helper class for Bedrock
///
/// Manages SQLite database initialization and provides
/// access to the database instance for CRUD operations.
class AppDatabase {
  static Database? _database;
  static final AppDatabase instance = AppDatabase._init();

  AppDatabase._init();

  /// Get database instance, initializing if necessary
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  /// Initialize the database
  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConfig.databaseName);

    return await openDatabase(
      path,
      version: AppConfig.databaseVersion,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  /// Create database tables
  Future<void> _createDB(Database db, int version) async {
    // Create notes table
    await db.execute('''
      CREATE TABLE ${AppConfig.notesTable} (
        ${NoteColumns.id} TEXT PRIMARY KEY,
        ${NoteColumns.title} TEXT NOT NULL,
        ${NoteColumns.content} TEXT NOT NULL,
        ${NoteColumns.isPinned} INTEGER NOT NULL DEFAULT 0,
        ${NoteColumns.createdAt} TEXT NOT NULL,
        ${NoteColumns.updatedAt} TEXT NOT NULL
      )
    ''');

    // Create tasks table
    await db.execute('''
      CREATE TABLE ${AppConfig.tasksTable} (
        ${TaskColumns.id} TEXT PRIMARY KEY,
        ${TaskColumns.title} TEXT NOT NULL,
        ${TaskColumns.assignedDate} TEXT NOT NULL,
        ${TaskColumns.scheduledTime} TEXT,
        ${TaskColumns.isCompleted} INTEGER NOT NULL DEFAULT 0,
        ${TaskColumns.completedAt} TEXT
      )
    ''');

    // Create indexes for better query performance
    await db.execute('''
      CREATE INDEX idx_notes_pinned ON ${AppConfig.notesTable} (${NoteColumns.isPinned})
    ''');

    await db.execute('''
      CREATE INDEX idx_notes_updated ON ${AppConfig.notesTable} (${NoteColumns.updatedAt})
    ''');

    await db.execute('''
      CREATE INDEX idx_tasks_date ON ${AppConfig.tasksTable} (${TaskColumns.assignedDate})
    ''');
  }

  /// Handle database upgrades
  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    // Migration: version 1 -> 2: Add scheduled_time column
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE ${AppConfig.tasksTable} ADD COLUMN ${TaskColumns.scheduledTime} TEXT',
      );
    }
  }

  /// Close the database connection
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
