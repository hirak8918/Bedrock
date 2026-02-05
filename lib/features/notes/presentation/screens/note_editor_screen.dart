import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../config/config.dart';
import '../../../../core/constants/strings.dart';
import '../../data/models/note.dart';
import '../../providers/notes_provider.dart';

/// Note editor screen with auto-save functionality
///
/// Supports creating new notes and editing existing ones.
/// Auto-saves on back navigation, app backgrounding, and debounced text changes.
class NoteEditorScreen extends StatefulWidget {
  final Note? note;

  const NoteEditorScreen({super.key, this.note});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen>
    with WidgetsBindingObserver {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late Note _currentNote;
  Timer? _debounceTimer;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Initialize with existing note or create new one
    _currentNote = widget.note ?? Note.empty();
    _titleController = TextEditingController(text: _currentNote.title);
    _contentController = TextEditingController(text: _currentNote.content);

    // Listen for changes
    _titleController.addListener(_onTextChanged);
    _contentController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounceTimer?.cancel();
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Auto-save when app goes to background
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _saveNote();
    }
  }

  void _onTextChanged() {
    if (_titleController.text != _currentNote.title ||
        _contentController.text != _currentNote.content) {
      setState(() {
        _hasChanges = true;
      });

      // Debounce auto-save
      _debounceTimer?.cancel();
      _debounceTimer = Timer(
        const Duration(milliseconds: AppConfig.autoSaveDebounceMs),
        _autoSave,
      );
    }
  }

  Future<void> _autoSave() async {
    if (!_hasChanges) return;
    await _saveNote();
  }

  Future<void> _saveNote() async {
    _debounceTimer?.cancel();

    _currentNote = _currentNote.copyWith(
      title: _titleController.text,
      content: _contentController.text,
      updatedAt: DateTime.now(),
    );

    final provider = context.read<NotesProvider>();

    if (_currentNote.isEmpty && widget.note != null) {
      // Don't save empty notes
    } else if (_currentNote.isNotEmpty) {
      await provider.saveNote(_currentNote);
      if (mounted) {
        setState(() {
          _hasChanges = false;
        });
      }
    }
  }

  Future<void> _manualSave() async {
    await _saveNote();
    if (mounted) {
      final theme = Theme.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: theme.colorScheme.inverseSurface,
          content: Row(
            children: [
              Icon(
                Icons.check_circle,
                color: theme.colorScheme.onInverseSurface,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                AppStrings.noteSaved,
                style: TextStyle(
                  color: theme.colorScheme.onInverseSurface,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isNewNote = widget.note == null;

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          await _saveNote();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isNewNote ? AppStrings.newNote : AppStrings.editNote),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              await _saveNote();
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
          actions: [
            // Pin toggle
            IconButton(
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Icon(
                  _currentNote.isPinned
                      ? Icons.push_pin
                      : Icons.push_pin_outlined,
                  key: ValueKey(_currentNote.isPinned),
                  color: _currentNote.isPinned ? colorScheme.primary : null,
                ),
              ),
              onPressed: () {
                setState(() {
                  _currentNote = _currentNote.copyWith(
                    isPinned: !_currentNote.isPinned,
                  );
                  _hasChanges = true;
                });
              },
            ),
            const SizedBox(width: 8),
            // Save button
            FilledButton.tonal(
              onPressed: _manualSave,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.save, size: 18),
                  const SizedBox(width: 6),
                  const Text(AppStrings.save),
                ],
              ),
            ),
            const SizedBox(width: 16),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Title field
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: AppStrings.noteTitleHint,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                maxLength: AppConfig.maxNoteTitleLength,
                buildCounter:
                    (
                      context, {
                      required currentLength,
                      required isFocused,
                      required maxLength,
                    }) => null,
              ),

              const Divider(height: 1),
              const SizedBox(height: 16),

              // Content field
              Expanded(
                child: TextField(
                  controller: _contentController,
                  decoration: InputDecoration(
                    hintText: AppStrings.noteContentHint,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                  style: theme.textTheme.bodyLarge,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  textCapitalization: TextCapitalization.sentences,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
