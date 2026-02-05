import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../config/config.dart';
import '../data/models/task.dart';
import '../data/repositories/tasks_repository.dart';

/// Provider for managing tasks state
///
/// Handles loading, creating, and completing tasks with
/// day-wise navigation, selection mode, and celebration state.
class TasksProvider extends ChangeNotifier {
  final TasksRepository _repository = TasksRepository();

  List<Task> _tasks = [];
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  String? _error;
  bool _showCelebration = false;
  Set<String> _selectedTaskIds = {};
  bool _isSelectionMode = false;

  /// Tasks for the selected date (sorted by time)
  List<Task> get tasks {
    final sorted = List<Task>.from(_tasks);
    sorted.sort((a, b) => a.timeInMinutes.compareTo(b.timeInMinutes));
    return sorted;
  }

  /// Pending tasks (sorted by time)
  List<Task> get pendingTasks => tasks.where((t) => !t.isCompleted).toList();

  /// Done tasks (sorted by time)
  List<Task> get doneTasks => tasks.where((t) => t.isCompleted).toList();

  /// Currently selected date
  DateTime get selectedDate => _selectedDate;

  /// Whether tasks are being loaded
  bool get isLoading => _isLoading;

  /// Any error that occurred
  String? get error => _error;

  /// Whether to show celebration animation
  bool get showCelebration => _showCelebration;

  /// Whether there are any tasks for selected date
  bool get hasTasks => _tasks.isNotEmpty;

  /// Whether all tasks are completed
  bool get allTasksCompleted =>
      _tasks.isNotEmpty && _tasks.every((t) => t.isCompleted);

  /// Selection mode state
  bool get isSelectionMode => _isSelectionMode;

  /// Selected task IDs
  Set<String> get selectedTaskIds => _selectedTaskIds;

  /// Number of selected tasks
  int get selectedCount => _selectedTaskIds.length;

  /// Toggle selection mode
  void toggleSelectionMode() {
    _isSelectionMode = !_isSelectionMode;
    if (!_isSelectionMode) {
      _selectedTaskIds.clear();
    }
    notifyListeners();
  }

  /// Exit selection mode
  void exitSelectionMode() {
    _isSelectionMode = false;
    _selectedTaskIds.clear();
    notifyListeners();
  }

  /// Toggle task selection
  void toggleTaskSelection(String taskId) {
    if (_selectedTaskIds.contains(taskId)) {
      _selectedTaskIds.remove(taskId);
    } else {
      _selectedTaskIds.add(taskId);
    }

    if (_selectedTaskIds.isEmpty) {
      _isSelectionMode = false;
    }
    notifyListeners();
  }

  /// Select all tasks
  void selectAllTasks() {
    _selectedTaskIds = _tasks.map((t) => t.id).toSet();
    notifyListeners();
  }

  /// Delete selected tasks
  Future<bool> deleteSelectedTasks() async {
    try {
      for (final id in _selectedTaskIds) {
        await _repository.deleteTask(id);
      }
      _tasks.removeWhere((t) => _selectedTaskIds.contains(t.id));
      _selectedTaskIds.clear();
      _isSelectionMode = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Load tasks for the selected date
  Future<void> loadTasks() async {
    _isLoading = true;
    _error = null;
    _showCelebration = false;
    _selectedTaskIds.clear();
    _isSelectionMode = false;
    notifyListeners();

    try {
      _tasks = await _repository.getTasksForDate(_selectedDate);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Select a different date
  Future<void> selectDate(DateTime date) async {
    _selectedDate = DateTime(date.year, date.month, date.day);
    await loadTasks();
  }

  /// Go to previous day
  Future<void> previousDay() async {
    await selectDate(_selectedDate.subtract(const Duration(days: 1)));
  }

  /// Go to next day
  Future<void> nextDay() async {
    await selectDate(_selectedDate.add(const Duration(days: 1)));
  }

  /// Go to today
  Future<void> goToToday() async {
    await selectDate(DateTime.now());
  }

  /// Add a new task
  Future<bool> addTask(String title, {TimeOfDay? scheduledTime}) async {
    if (title.trim().isEmpty) return false;

    try {
      final task = Task.create(
        title: title.trim(),
        assignedDate: _selectedDate,
        scheduledTime: scheduledTime,
      );
      await _repository.insertTask(task);
      await loadTasks();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Toggle task completion
  Future<bool> toggleTask(String id) async {
    try {
      final updatedTask = await _repository.toggleCompletion(id);
      if (updatedTask == null) return false;

      // Update local state
      final index = _tasks.indexWhere((t) => t.id == id);
      if (index != -1) {
        _tasks[index] = updatedTask;
        notifyListeners();

        // Check if all tasks are now completed
        if (updatedTask.isCompleted && allTasksCompleted) {
          _triggerCelebration();
        }

        // Haptic feedback
        if (AppConfig.enableHapticFeedback) {
          HapticFeedback.mediumImpact();
        }
      }

      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Delete a task
  Future<bool> deleteTask(String id) async {
    try {
      await _repository.deleteTask(id);
      _tasks.removeWhere((t) => t.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Trigger celebration state
  void _triggerCelebration() {
    if (!AppConfig.enableCompletionCelebration) return;

    _showCelebration = true;
    notifyListeners();

    // Auto-dismiss celebration after a delay
    Future.delayed(const Duration(seconds: 3), () {
      _showCelebration = false;
      notifyListeners();
    });
  }

  /// Dismiss celebration manually
  void dismissCelebration() {
    _showCelebration = false;
    notifyListeners();
  }

  /// Check if date is today
  bool get isToday {
    final now = DateTime.now();
    return _selectedDate.year == now.year &&
        _selectedDate.month == now.month &&
        _selectedDate.day == now.day;
  }

  /// Check if date is in the past
  bool get isPast {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    return _selectedDate.isBefore(todayDate);
  }

  /// Check if date is in the future
  bool get isFuture {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    return _selectedDate.isAfter(todayDate);
  }
}
