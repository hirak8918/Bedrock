import '../../../../core/database/app_database.dart';
import '../../../../config/config.dart';
import '../models/note.dart';

/// Repository for Note CRUD operations
///
/// Handles all database operations for notes, ensuring
/// business logic is separated from UI layer.
class NotesRepository {
  final AppDatabase _database = AppDatabase.instance;

  /// Get all notes, sorted by pinned status and updated date
  Future<List<Note>> getAllNotes() async {
    final db = await _database.database;
    final maps = await db.query(
      AppConfig.notesTable,
      orderBy: '${NoteColumns.isPinned} DESC, ${NoteColumns.updatedAt} DESC',
    );
    return maps.map((map) => Note.fromMap(map)).toList();
  }

  /// Search notes by title and content
  Future<List<Note>> searchNotes(String query) async {
    if (query.trim().isEmpty) {
      return getAllNotes();
    }

    final db = await _database.database;
    final searchTerm = '%${query.trim()}%';
    final maps = await db.query(
      AppConfig.notesTable,
      where: '${NoteColumns.title} LIKE ? OR ${NoteColumns.content} LIKE ?',
      whereArgs: [searchTerm, searchTerm],
      orderBy: '${NoteColumns.isPinned} DESC, ${NoteColumns.updatedAt} DESC',
    );
    return maps.map((map) => Note.fromMap(map)).toList();
  }

  /// Get a single note by ID
  Future<Note?> getNoteById(String id) async {
    final db = await _database.database;
    final maps = await db.query(
      AppConfig.notesTable,
      where: '${NoteColumns.id} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Note.fromMap(maps.first);
  }

  /// Insert a new note
  Future<void> insertNote(Note note) async {
    // Don't save empty notes
    if (note.isEmpty) return;

    final db = await _database.database;
    await db.insert(AppConfig.notesTable, note.toMap());
  }

  /// Update an existing note
  Future<void> updateNote(Note note) async {
    final db = await _database.database;

    // Update the updatedAt timestamp
    final updatedNote = note.copyWith(updatedAt: DateTime.now());

    await db.update(
      AppConfig.notesTable,
      updatedNote.toMap(),
      where: '${NoteColumns.id} = ?',
      whereArgs: [note.id],
    );
  }

  /// Save a note (insert if new, update if exists)
  Future<void> saveNote(Note note) async {
    // Don't save empty notes
    if (note.isEmpty) {
      // If it exists, delete it (user cleared the content)
      await deleteNote(note.id);
      return;
    }

    final existingNote = await getNoteById(note.id);
    if (existingNote == null) {
      await insertNote(note);
    } else {
      await updateNote(note);
    }
  }

  /// Delete a note by ID
  Future<void> deleteNote(String id) async {
    final db = await _database.database;
    await db.delete(
      AppConfig.notesTable,
      where: '${NoteColumns.id} = ?',
      whereArgs: [id],
    );
  }

  /// Toggle the pinned status of a note
  Future<Note?> togglePin(String id) async {
    final note = await getNoteById(id);
    if (note == null) return null;

    final updatedNote = note.copyWith(
      isPinned: !note.isPinned,
      updatedAt: DateTime.now(),
    );

    await updateNote(updatedNote);
    return updatedNote;
  }

  /// Get count of all notes
  Future<int> getNotesCount() async {
    final db = await _database.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${AppConfig.notesTable}',
    );
    return result.first['count'] as int;
  }
}
