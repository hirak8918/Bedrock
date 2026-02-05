import 'package:flutter/material.dart';
import '../../../../config/config.dart';
import '../../tasks/data/repositories/tasks_repository.dart';

/// Stats data model
class StatsData {
  final int todayCompleted;
  final int weeklyCompleted;
  final int currentStreak;
  final String? bestDay;

  const StatsData({
    required this.todayCompleted,
    required this.weeklyCompleted,
    required this.currentStreak,
    this.bestDay,
  });

  factory StatsData.empty() => const StatsData(
    todayCompleted: 0,
    weeklyCompleted: 0,
    currentStreak: 0,
    bestDay: null,
  );
}

/// Provider for managing productivity statistics
///
/// Calculates and provides stats about task completion
/// including today's count, weekly count, streaks, and best day.
class StatsProvider extends ChangeNotifier {
  final TasksRepository _repository = TasksRepository();

  StatsData _stats = StatsData.empty();
  bool _isLoading = false;
  String? _error;

  /// Current statistics
  StatsData get stats => _stats;

  /// Whether stats are being loaded
  bool get isLoading => _isLoading;

  /// Any error that occurred
  String? get error => _error;

  /// Whether there are any stats to show
  bool get hasStats =>
      _stats.todayCompleted > 0 ||
      _stats.weeklyCompleted > 0 ||
      _stats.currentStreak > 0;

  /// Load all statistics
  Future<void> loadStats() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final today = DateTime.now();
      final todayDate = DateTime(today.year, today.month, today.day);

      // Get today's completed count
      final todayCompleted = await _repository.getCompletedCountForDate(
        todayDate,
      );

      // Get weekly completed count
      final weekStart = todayDate.subtract(
        Duration(days: AppConfig.weeklyStatsDays - 1),
      );
      final weeklyCompleted = await _repository.getCompletedCountForRange(
        weekStart,
        todayDate,
      );

      // Calculate current streak
      final currentStreak = await _calculateStreak();

      // Get best day of week
      final bestDay = await _calculateBestDay();

      _stats = StatsData(
        todayCompleted: todayCompleted,
        weeklyCompleted: weeklyCompleted,
        currentStreak: currentStreak,
        bestDay: bestDay,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Calculate current streak (consecutive days with completed tasks)
  Future<int> _calculateStreak() async {
    final datesWithAllCompleted = await _repository.getDatesWithAllCompleted();

    if (datesWithAllCompleted.isEmpty) return 0;

    int streak = 0;
    final today = DateTime.now();
    var checkDate = DateTime(today.year, today.month, today.day);

    // Check if today has all tasks completed
    final todayAll = await _repository.areAllTasksCompleted(checkDate);
    final todayTotal = await _repository.getTotalCountForDate(checkDate);

    // If today has no tasks, start checking from yesterday
    if (todayTotal == 0) {
      checkDate = checkDate.subtract(const Duration(days: 1));
    } else if (!todayAll) {
      // Today has tasks but not all completed, streak might be broken
      // Start from yesterday
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    // Count consecutive days with all tasks completed
    for (final date in datesWithAllCompleted) {
      final dateOnly = DateTime(date.year, date.month, date.day);

      if (dateOnly == checkDate) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else if (dateOnly.isBefore(checkDate)) {
        // Gap in dates, streak is broken
        break;
      }
    }

    // Add today if all tasks are completed
    if (todayTotal > 0 && todayAll) {
      final todayOnly = DateTime(today.year, today.month, today.day);
      if (!datesWithAllCompleted.any(
        (d) =>
            d.year == todayOnly.year &&
            d.month == todayOnly.month &&
            d.day == todayOnly.day,
      )) {
        streak++;
      }
    }

    return streak;
  }

  /// Calculate the best performing day of the week
  Future<String?> _calculateBestDay() async {
    final dayCompletions = await _repository.getCompletionByDayOfWeek();

    if (dayCompletions.isEmpty) return null;

    // Find the day with most completions
    int maxCount = 0;
    int bestDayNum = 1;

    dayCompletions.forEach((day, count) {
      if (count > maxCount) {
        maxCount = count;
        bestDayNum = day;
      }
    });

    if (maxCount == 0) return null;

    // Convert day number to name
    const dayNames = {
      1: 'Monday',
      2: 'Tuesday',
      3: 'Wednesday',
      4: 'Thursday',
      5: 'Friday',
      6: 'Saturday',
      7: 'Sunday',
    };

    return dayNames[bestDayNum];
  }
}
