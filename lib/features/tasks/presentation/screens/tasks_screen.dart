import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/strings.dart';
import '../../providers/tasks_provider.dart';
import '../../data/models/task.dart';

/// Tasks screen with day-wise task management
///
/// Displays tasks for selected date with date navigation,
/// task creation, time-based sorting, and selection mode for deletion.
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _taskController = TextEditingController();
  TimeOfDay? _selectedTime;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TasksProvider>().loadTasks();
    });
  }

  @override
  void dispose() {
    _taskController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _showAddTaskDialog() {
    _selectedTime = null;
    _taskController.clear();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                AppStrings.addTask,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _taskController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: AppStrings.taskTitleHint,
                  filled: true,
                  fillColor: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  prefixIcon: const Icon(Icons.task_alt),
                ),
                textCapitalization: TextCapitalization.sentences,
                onSubmitted: (_) => _addTask(),
              ),
              const SizedBox(height: 16),
              // Time picker
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: _selectedTime ?? TimeOfDay.now(),
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            timePickerTheme: TimePickerThemeData(
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.surface,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (time != null) {
                      setModalState(() => _selectedTime = time);
                    }
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(16),
                      border: _selectedTime != null
                          ? Border.all(
                              color: Theme.of(context).colorScheme.primary,
                              width: 2,
                            )
                          : Border.all(
                              color: Theme.of(
                                context,
                              ).colorScheme.outline.withValues(alpha: 0.5),
                              width: 1,
                            ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.schedule,
                          color: _selectedTime != null
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.scheduledTime,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _selectedTime != null
                                    ? _selectedTime!.format(context)
                                    : AppStrings.setTime,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(
                                      color: _selectedTime != null
                                          ? Theme.of(
                                              context,
                                            ).colorScheme.primary
                                          : Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant,
                                      fontWeight: _selectedTime != null
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        if (_selectedTime != null)
                          IconButton(
                            icon: const Icon(Icons.close, size: 20),
                            onPressed: () =>
                                setModalState(() => _selectedTime = null),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        _taskController.clear();
                        _selectedTime = null;
                        Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(AppStrings.cancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: _addTask,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(AppStrings.addTask),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void _addTask() async {
    final title = _taskController.text;
    if (title.isEmpty) return;

    final provider = context.read<TasksProvider>();
    final success = await provider.addTask(title, scheduledTime: _selectedTime);

    if (success && mounted) {
      _taskController.clear();
      _selectedTime = null;
      Navigator.pop(context);
    }
  }

  void _deleteSelectedTasks() async {
    final provider = context.read<TasksProvider>();
    final count = provider.selectedCount;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Tasks'),
        content: Text('Are you sure you want to delete $count task(s)?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final success = await provider.deleteSelectedTasks();
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$count task(s) deleted'),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 5), // User requested 5 seconds
          ),
        );
      }
    }
  }

  String _getDateLabel(DateTime date, bool isToday) {
    if (isToday) return AppStrings.today;

    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == yesterday) return AppStrings.yesterday;
    if (dateOnly == tomorrow) return AppStrings.tomorrow;

    return DateFormat('EEEE, MMM d').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Consumer<TasksProvider>(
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
                : const Text(AppStrings.tasksTitle),
            actions: [
              if (provider.isSelectionMode) ...[
                IconButton(
                  icon: const Icon(Icons.select_all),
                  onPressed: provider.selectAllTasks,
                  tooltip: 'Select All',
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: provider.selectedCount > 0
                      ? _deleteSelectedTasks
                      : null,
                  tooltip: AppStrings.delete,
                ),
              ] else ...[
                if (provider.hasTasks)
                  IconButton(
                    icon: const Icon(Icons.checklist),
                    onPressed: provider.toggleSelectionMode,
                    tooltip: 'Select',
                  ),
                IconButton(
                  icon: Icon(
                    Icons.today,
                    color: provider.isToday ? colorScheme.primary : null,
                  ),
                  onPressed: provider.isToday ? null : provider.goToToday,
                  tooltip: AppStrings.today,
                ),
              ],
            ],
          ),
          body: Column(
            children: [
              // Date selector
              _buildDateSelector(provider, colorScheme, theme),

              // Task list
              Expanded(
                child: Stack(
                  children: [
                    _buildTaskList(provider, colorScheme, theme),

                    // Celebration overlay
                    if (provider.showCelebration)
                      _buildCelebration(provider, colorScheme, theme),
                  ],
                ),
              ),
            ],
          ),
          floatingActionButton: provider.isSelectionMode
              ? null
              : FloatingActionButton.extended(
                  onPressed: _showAddTaskDialog,
                  icon: const Icon(Icons.add),
                  label: const Text(AppStrings.addTask),
                ),
        );
      },
    );
  }

  Widget _buildDateSelector(
    TasksProvider provider,
    ColorScheme colorScheme,
    ThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: provider.previousDay,
          ),

          GestureDetector(
            onTap: () => _showDatePicker(provider),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: provider.isToday
                    ? colorScheme.primaryContainer
                    : colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(24),
                boxShadow: provider.isToday
                    ? [
                        BoxShadow(
                          color: colorScheme.primary.withValues(alpha: 0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                _getDateLabel(provider.selectedDate, provider.isToday),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: provider.isToday
                      ? colorScheme.onPrimaryContainer
                      : colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: provider.nextDay,
          ),
        ],
      ),
    );
  }

  void _showDatePicker(TasksProvider provider) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: provider.selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(
            context,
          ).copyWith(colorScheme: Theme.of(context).colorScheme),
          child: child!,
        );
      },
    );

    if (picked != null) {
      provider.selectDate(picked);
    }
  }

  Widget _buildTaskList(
    TasksProvider provider,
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
          ],
        ),
      );
    }

    if (!provider.hasTasks) {
      return _buildEmptyState(colorScheme, theme);
    }

    final pendingTasks = provider.pendingTasks;
    final doneTasks = provider.doneTasks;

    return ListView(
      padding: const EdgeInsets.only(top: 12, bottom: 100),
      children: [
        // Pending tasks section
        if (pendingTasks.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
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
                  child: Text(
                    'Pending (${pendingTasks.length})',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ...List.generate(pendingTasks.length, (index) {
            final task = pendingTasks[index];
            return _buildTaskCard(
              context,
              task: task,
              index: index + 1,
              isSelected: provider.selectedTaskIds.contains(task.id),
              isSelectionMode: provider.isSelectionMode,
              provider: provider,
              colorScheme: colorScheme,
              theme: theme,
            );
          }),
        ],

        // Done tasks section
        if (doneTasks.isNotEmpty) ...[
          if (pendingTasks.isNotEmpty) const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 14,
                        color: colorScheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Done (${doneTasks.length})',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          ...List.generate(doneTasks.length, (index) {
            final task = doneTasks[index];
            return _buildTaskCard(
              context,
              task: task,
              index: pendingTasks.length + index + 1,
              isSelected: provider.selectedTaskIds.contains(task.id),
              isSelectionMode: provider.isSelectionMode,
              provider: provider,
              colorScheme: colorScheme,
              theme: theme,
              isDone: true,
            );
          }),
        ],
      ],
    );
  }

  Widget _buildTaskCard(
    BuildContext context, {
    required Task task,
    required int index,
    required bool isSelected,
    required bool isSelectionMode,
    required TasksProvider provider,
    required ColorScheme colorScheme,
    required ThemeData theme,
    bool isDone = false,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isSelectionMode
              ? () => provider.toggleTaskSelection(task.id)
              : null,
          onLongPress: !isSelectionMode
              ? () {
                  provider.toggleSelectionMode();
                  provider.toggleTaskSelection(task.id);
                }
              : null,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected
                  ? colorScheme.primaryContainer.withValues(alpha: 0.5)
                  : isDone
                  ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.5)
                  : colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? colorScheme.primary
                    : colorScheme.outlineVariant.withValues(alpha: 0.3),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                // Number badge
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isDone
                        ? colorScheme.secondaryContainer
                        : colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$index',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: isDone
                            ? colorScheme.onSecondaryContainer
                            : colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Task content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          // No line through as requested
                          color: isDone
                              ? colorScheme.onSurfaceVariant.withValues(
                                  alpha: 0.6,
                                )
                              : colorScheme.onSurface,
                          fontWeight: isDone
                              ? FontWeight.normal
                              : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          // Time badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isDone
                                  ? colorScheme.surfaceContainerHigh
                                  : colorScheme.primaryContainer.withValues(
                                      alpha: 0.5,
                                    ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.schedule,
                                  size: 12,
                                  color: isDone
                                      ? colorScheme.onSurfaceVariant.withValues(
                                          alpha: 0.5,
                                        )
                                      : colorScheme.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  task.formattedTime,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: isDone
                                        ? colorScheme.onSurfaceVariant
                                              .withValues(alpha: 0.5)
                                        : colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Status badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isDone
                                  ? colorScheme.secondaryContainer.withValues(
                                      alpha: 0.5,
                                    )
                                  : colorScheme.tertiaryContainer.withValues(
                                      alpha: 0.5,
                                    ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              task.status,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isDone
                                    ? colorScheme.onSecondaryContainer
                                    : colorScheme.tertiary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Selection checkbox or Done button
                if (isSelectionMode)
                  Checkbox(
                    value: isSelected,
                    onChanged: (_) => provider.toggleTaskSelection(task.id),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  )
                else if (!isDone)
                  FilledButton.tonal(
                    onPressed: () => provider.toggleTask(task.id),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(AppStrings.markDone),
                  )
                else
                  IconButton(
                    onPressed: () => provider.toggleTask(task.id),
                    icon: Icon(Icons.refresh, color: colorScheme.primary),
                    tooltip: 'Mark as Pending',
                  ),
              ],
            ),
          ),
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
            Icons.task_alt,
            size: 72,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 20),
          Text(
            AppStrings.noTasks,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.noTasksSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCelebration(
    TasksProvider provider,
    ColorScheme colorScheme,
    ThemeData theme,
  ) {
    return GestureDetector(
      onTap: provider.dismissCelebration,
      child: Container(
        color: colorScheme.surface.withValues(alpha: 0.95),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.celebration, size: 80, color: colorScheme.primary),
              const SizedBox(height: 24),
              Text(
                AppStrings.allTasksCompleted,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  AppStrings.allTasksCompletedMessage,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 32),
              FilledButton.tonal(
                onPressed: provider.dismissCelebration,
                child: const Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
