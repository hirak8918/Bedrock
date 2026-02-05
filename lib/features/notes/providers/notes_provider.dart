import 'package:flutter/material.dart';
import '../data/models/note.dart';
import '../data/repositories/notes_repository.dart';

/// Provider for managing notes state
///
/// Handles loading, searching, selection mode, and CRUD operations for notes,
/// providing reactive updates to the UI.
class NotesProvider extends ChangeNotifier {
  final NotesRepository _repository = NotesRepository();

  List<Note> _notes = [];
  List<Note> _filteredNotes = [];
  String _searchQuery = '';
  bool _isLoading = false;
  String? _error;
  Set<String> _selectedNoteIds = {};
  bool _isSelectionMode = false;

  /// All notes (filtered if search is active)
  List<Note> get notes => _searchQuery.isEmpty ? _notes : _filteredNotes;

  /// Pinned notes
  List<Note> get pinnedNotes => notes.where((note) => note.isPinned).toList();

  /// Unpinned notes
  List<Note> get unpinnedNotes =>
      notes.where((note) => !note.isPinned).toList();

  /// Current search query
  String get searchQuery => _searchQuery;

  /// Whether notes are being loaded
  bool get isLoading => _isLoading;

  /// Any error that occurred
  String? get error => _error;

  /// Whether there are any notes
  bool get hasNotes => _notes.isNotEmpty;

  /// Selection mode state
  bool get isSelectionMode => _isSelectionMode;

  /// Selected note IDs
  Set<String> get selectedNoteIds => _selectedNoteIds;

  /// Number of selected notes
  int get selectedCount => _selectedNoteIds.length;

  /// Toggle selection mode
  void toggleSelectionMode() {
    _isSelectionMode = !_isSelectionMode;
    if (!_isSelectionMode) {
      _selectedNoteIds.clear();
    }
    notifyListeners();
  }

  /// Exit selection mode
  void exitSelectionMode() {
    _isSelectionMode = false;
    _selectedNoteIds.clear();
    notifyListeners();
  }

  /// Toggle note selection
  void toggleNoteSelection(String noteId) {
    if (_selectedNoteIds.contains(noteId)) {
      _selectedNoteIds.remove(noteId);
    } else {
      _selectedNoteIds.add(noteId);
    }

    if (_selectedNoteIds.isEmpty) {
      _isSelectionMode = false;
    }
    notifyListeners();
  }

  /// Select all notes
  void selectAllNotes() {
    _selectedNoteIds = notes.map((n) => n.id).toSet();
    notifyListeners();
  }

  /// Delete selected notes
  Future<bool> deleteSelectedNotes() async {
    try {
      for (final id in _selectedNoteIds) {
        await _repository.deleteNote(id);
      }
      _notes.removeWhere((n) => _selectedNoteIds.contains(n.id));
      _filteredNotes.removeWhere((n) => _selectedNoteIds.contains(n.id));
      _selectedNoteIds.clear();
      _isSelectionMode = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Load all notes from database
  Future<void> loadNotes() async {
    _isLoading = true;
    _error = null;
    _selectedNoteIds.clear();
    _isSelectionMode = false;
    notifyListeners();

    try {
      _notes = await _repository.getAllNotes();
      if (_searchQuery.isNotEmpty) {
        _filteredNotes = await _repository.searchNotes(_searchQuery);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search notes by query
  Future<void> searchNotes(String query) async {
    _searchQuery = query;

    if (query.isEmpty) {
      _filteredNotes = [];
      notifyListeners();
      return;
    }

    try {
      _filteredNotes = await _repository.searchNotes(query);
    } catch (e) {
      _error = e.toString();
    }
    notifyListeners();
  }

  /// Clear search
  void clearSearch() {
    _searchQuery = '';
    _filteredNotes = [];
    notifyListeners();
  }

  /// Save a note (auto-save functionality)
  Future<bool> saveNote(Note note) async {
    try {
      await _repository.saveNote(note);
      await loadNotes(); // Refresh the list
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Delete a note
  Future<bool> deleteNote(String id) async {
    try {
      await _repository.deleteNote(id);
      _notes.removeWhere((note) => note.id == id);
      _filteredNotes.removeWhere((note) => note.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Toggle pin status
  Future<bool> togglePin(String id) async {
    try {
      final updatedNote = await _repository.togglePin(id);
      if (updatedNote != null) {
        await loadNotes(); // Refresh to re-sort
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Get a specific note by ID
  Note? getNoteById(String id) {
    try {
      return _notes.firstWhere((note) => note.id == id);
    } catch (e) {
      return null;
    }
  }
}
