import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

/// Task model for the Bedrock application
///
/// Represents a day-wise task with title, date, scheduled time, and completion status.
class Task {
  final String id;
  final String title;
  final DateTime assignedDate;
  final TimeOfDay? scheduledTime;
  final bool isCompleted;
  final DateTime? completedAt;

  const Task({
    required this.id,
    required this.title,
    required this.assignedDate,
    this.scheduledTime,
    this.isCompleted = false,
    this.completedAt,
  });

  /// Create a new task with generated UUID
  factory Task.create({
    required String title,
    required DateTime assignedDate,
    TimeOfDay? scheduledTime,
  }) {
    return Task(
      id: const Uuid().v4(),
      title: title,
      assignedDate: DateTime(
        assignedDate.year,
        assignedDate.month,
        assignedDate.day,
      ),
      scheduledTime: scheduledTime,
      isCompleted: false,
    );
  }

  /// Create a task for today
  factory Task.forToday({required String title, TimeOfDay? scheduledTime}) {
    final today = DateTime.now();
    return Task.create(
      title: title,
      assignedDate: DateTime(today.year, today.month, today.day),
      scheduledTime: scheduledTime,
    );
  }

  /// Create a copy with updated fields
  Task copyWith({
    String? id,
    String? title,
    DateTime? assignedDate,
    TimeOfDay? scheduledTime,
    bool clearScheduledTime = false,
    bool? isCompleted,
    DateTime? completedAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      assignedDate: assignedDate ?? this.assignedDate,
      scheduledTime: clearScheduledTime
          ? null
          : (scheduledTime ?? this.scheduledTime),
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  /// Toggle completion status
  Task toggleCompletion() {
    if (isCompleted) {
      return copyWith(isCompleted: false, completedAt: null);
    } else {
      return copyWith(isCompleted: true, completedAt: DateTime.now());
    }
  }

  /// Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'assigned_date': _dateToString(assignedDate),
      'scheduled_time': scheduledTime != null
          ? '${scheduledTime!.hour.toString().padLeft(2, '0')}:${scheduledTime!.minute.toString().padLeft(2, '0')}'
          : null,
      'is_completed': isCompleted ? 1 : 0,
      'completed_at': completedAt?.toIso8601String(),
    };
  }

  /// Create from database map
  factory Task.fromMap(Map<String, dynamic> map) {
    TimeOfDay? time;
    if (map['scheduled_time'] != null) {
      final parts = (map['scheduled_time'] as String).split(':');
      time = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    }
    return Task(
      id: map['id'] as String,
      title: map['title'] as String,
      assignedDate: _stringToDate(map['assigned_date'] as String),
      scheduledTime: time,
      isCompleted: (map['is_completed'] as int) == 1,
      completedAt: map['completed_at'] != null
          ? DateTime.parse(map['completed_at'] as String)
          : null,
    );
  }

  /// Convert date to string for storage (YYYY-MM-DD format)
  static String _dateToString(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  /// Convert string to date
  static DateTime _stringToDate(String dateStr) {
    final parts = dateStr.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// Get date string for storage/comparison
  String get dateString => _dateToString(assignedDate);

  /// Get status string (Pending or Done)
  String get status => isCompleted ? 'Done' : 'Pending';

  /// Get scheduled time in minutes from midnight for sorting
  int get timeInMinutes {
    if (scheduledTime == null) return 9999; // Put tasks without time at end
    return scheduledTime!.hour * 60 + scheduledTime!.minute;
  }

  /// Format time for display
  String get formattedTime {
    if (scheduledTime == null) return '--:--';
    final hour = scheduledTime!.hourOfPeriod == 0
        ? 12
        : scheduledTime!.hourOfPeriod;
    final minute = scheduledTime!.minute.toString().padLeft(2, '0');
    final period = scheduledTime!.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Task &&
        other.id == id &&
        other.title == title &&
        other.assignedDate == assignedDate &&
        other.isCompleted == isCompleted;
  }

  @override
  int get hashCode => Object.hash(id, title, assignedDate, isCompleted);

  @override
  String toString() {
    return 'Task(id: $id, title: $title, date: $dateString, status: $status)';
  }
}
