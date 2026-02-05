import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/strings.dart';
import '../../data/models/note.dart';
import '../../providers/notes_provider.dart';
import '../widgets/note_card.dart';
import 'note_editor_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';

/// Notes list screen with multi-select deletion
///
/// Displays all notes with search functionality, FAB for new notes,
/// selection mode for batch deletion, and long-press actions.
class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    // Load notes when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotesProvider>().loadNotes();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        context.read<NotesProvider>().clearSearch();
      }
    });
  }

  void _onSearchChanged(String query) {
    context.read<NotesProvider>().searchNotes(query);
  }

  void _navigateToEditor({Note? note}) async {
    await Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            NoteEditorScreen(note: note),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, 0.05);
          const end = Offset.zero;
          const curve = Curves.easeOutCubic;

          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));

          var fadeTween = Tween<double>(
            begin: 0.0,
            end: 1.0,
          ).chain(CurveTween(curve: curve));

          return SlideTransition(
            position: animation.drive(tween),
            child: FadeTransition(
              opacity: animation.drive(fadeTween),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 250),
      ),
    );
    // Refresh notes when returning from editor
    if (mounted) {
      context.read<NotesProvider>().loadNotes();
    }
  }

  void _showNoteActions(Note note) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Icon(
                  note.isPinned ? Icons.push_pin_outlined : Icons.push_pin,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(
                  note.isPinned ? AppStrings.unpinNote : AppStrings.pinNote,
                ),
                onTap: () {
                  Navigator.pop(context);
                  _togglePin(note);
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.delete_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: Text(
                  AppStrings.deleteNote,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _deleteNote(note);
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _togglePin(Note note) async {
    final provider = context.read<NotesProvider>();
    final success = await provider.togglePin(note.id);
    if (mounted && success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            note.isPinned ? AppStrings.noteUnpinned : AppStrings.notePinned,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onInverseSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
          backgroundColor: Theme.of(context).colorScheme.inverseSurface,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _deleteNote(Note note) async {
    final provider = context.read<NotesProvider>();
    final success = await provider.deleteNote(note.id);
    if (mounted && success) {
      // Clear any existing snackbars first
      ScaffoldMessenger.of(context).clearSnackBars();

      // Show snackbar with guaranteed auto-dismiss
      final theme = Theme.of(context);
      final controller = ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: theme.colorScheme.inverseSurface,
          content: Text(
            'Note deleted',
            style: TextStyle(
              color: theme.colorScheme.onInverseSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          action: SnackBarAction(
            label: 'Undo',
            textColor: theme.colorScheme.inversePrimary,
            onPressed: () {
              provider.saveNote(note);
            },
          ),
        ),
      );

      // Force dismiss after 3 seconds as backup
      Future.delayed(const Duration(seconds: 3), () {
        controller.close();
      });
    }
  }

  void _deleteSelectedNotes() async {
    final provider = context.read<NotesProvider>();
    final count = provider.selectedCount;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Notes'),
        content: Text('Are you sure you want to delete $count note(s)?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final success = await provider.deleteSelectedNotes();
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Theme.of(context).colorScheme.inverseSurface,
            content: Text(
              '$count note(s) deleted',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onInverseSurface,
                fontWeight: FontWeight.w500,
              ),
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
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Consumer<NotesProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          appBar: AppBar(
            leading: provider.isSelectionMode
                ? IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: provider.exitSelectionMode,
                  )
                : null,
            title: provider.isSelectionMode
                ? Text('${provider.selectedCount} selected')
                : _isSearching
                ? TextField(
                    controller: _searchController,
                    autofocus: true,
                    decoration: const InputDecoration(
                      hintText: AppStrings.searchNotes,
                      border: InputBorder.none,
                      filled: false,
                    ),
                    style: theme.textTheme.titleMedium,
                    onChanged: _onSearchChanged,
                  )
                : const Text(AppStrings.notesTitle),
            actions: [
              if (provider.isSelectionMode) ...[
                IconButton(
                  icon: const Icon(Icons.select_all),
                  onPressed: provider.selectAllNotes,
                  tooltip: 'Select All',
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: provider.selectedCount > 0
                      ? _deleteSelectedNotes
                      : null,
                  tooltip: AppStrings.delete,
                ),
              ] else ...[
                if (!_isSearching && provider.hasNotes)
                  IconButton(
                    icon: const Icon(Icons.checklist),
                    onPressed: provider.toggleSelectionMode,
                    tooltip: 'Select',
                  ),
                IconButton(
                  icon: Icon(_isSearching ? Icons.close : Icons.search),
                  onPressed: _toggleSearch,
                ),
                if (!_isSearching)
                  IconButton(
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
              ],
            ],
          ),
          body: _buildBody(provider, colorScheme, theme),
          floatingActionButton: provider.isSelectionMode || _isSearching
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => _navigateToEditor(),
                  icon: const Icon(Icons.add),
                  label: const Text(AppStrings.newNote),
                ),
        );
      },
    );
  }

  Widget _buildBody(
    NotesProvider provider,
    ColorScheme colorScheme,
    ThemeData theme,
  ) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: colorScheme.error),
            const SizedBox(height: 16),
            Text(AppStrings.error, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              provider.error!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    if (!provider.hasNotes) {
      return _buildEmptyState(colorScheme, theme);
    }

    final pinnedNotes = provider.pinnedNotes;
    final unpinnedNotes = provider.unpinnedNotes;

    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 100),
      children: [
        // Pinned notes section
        if (pinnedNotes.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.push_pin,
                        size: 14,
                        color: colorScheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        AppStrings.pinnedNotes,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          ...pinnedNotes.map(
            (note) => _buildNoteCard(note, provider, colorScheme),
          ),
        ],

        // Other notes section
        if (unpinnedNotes.isNotEmpty) ...[
          if (pinnedNotes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      AppStrings.otherNotes,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ...unpinnedNotes.map(
            (note) => _buildNoteCard(note, provider, colorScheme),
          ),
        ],
      ],
    );
  }

  Widget _buildNoteCard(
    Note note,
    NotesProvider provider,
    ColorScheme colorScheme,
  ) {
    final isSelected = provider.selectedNoteIds.contains(note.id);

    return GestureDetector(
      onTap: provider.isSelectionMode
          ? () => provider.toggleNoteSelection(note.id)
          : () => _navigateToEditor(note: note),
      onLongPress: !provider.isSelectionMode
          ? () {
              provider.toggleSelectionMode();
              provider.toggleNoteSelection(note.id);
            }
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: isSelected
              ? Border.all(color: colorScheme.primary, width: 2)
              : null,
        ),
        child: Stack(
          children: [
            NoteCard(
              note: note,
              onTap: provider.isSelectionMode
                  ? () => provider.toggleNoteSelection(note.id)
                  : () => _navigateToEditor(note: note),
              onLongPress: !provider.isSelectionMode
                  ? () => _showNoteActions(note)
                  : () {},
            ),
            if (provider.isSelectionMode)
              Positioned(
                top: 12,
                right: 12,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? colorScheme.primary
                        : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? colorScheme.primary
                          : colorScheme.outline,
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? Icon(
                          Icons.check,
                          size: 16,
                          color: colorScheme.onPrimary,
                        )
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ColorScheme colorScheme, ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.note_outlined,
            size: 72,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 20),
          Text(
            AppStrings.noNotes,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.noNotesSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}
