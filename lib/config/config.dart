// Bedrock Application Configuration
//
// This file contains all application-level configuration constants.
// Centralizing configuration here makes the app easier to manage and maintain.

class AppConfig {
  // Prevent instantiation
  AppConfig._();

  // ============================================================
  // APP INFORMATION
  // ============================================================

  /// Application name displayed throughout the app
  static const String appName = 'Bedrock';

  /// Current application version (semantic versioning)
  static const String appVersion = '1.0.0';

  /// Build number for internal tracking
  static const int buildNumber = 1;

  /// Short description of the application
  static const String appDescription =
      'A calm, reliable, offline-first productivity application';

  /// Detailed tagline for about screens
  static const String appTagline = 'Simple notes and tasks, without the noise.';

  // ============================================================
  // DEVELOPER INFORMATION
  // ============================================================

  /// Developer or organization name
  static const String developerName = 'Hirak Barman';

  /// Copyright year
  static const String copyrightYear = '2026';

  // ============================================================
  // PLATFORM & TECHNICAL INFO
  // ============================================================

  /// Target platform
  static const String platform = 'Android';

  /// Minimum supported Android API level
  static const int minSdkVersion = 28; // Android 9

  /// Storage mechanism description
  static const String storageType = 'Local SQLite Database';

  /// Internet usage status
  static const String internetUsage = 'None';

  /// Data collection policy
  static const String dataCollection = 'No data is collected or transmitted';

  // ============================================================
  // DATABASE CONFIGURATION
  // ============================================================

  /// SQLite database file name
  static const String databaseName = 'bedrock.db';

  /// Current database schema version
  static const int databaseVersion = 2;

  // Table names
  static const String notesTable = 'notes';
  static const String tasksTable = 'tasks';

  // ============================================================
  // THEME CONFIGURATION
  // ============================================================

  /// Available theme modes
  static const List<String> themeModes = ['System', 'Light', 'Dark'];

  /// Default theme mode index (0 = System)
  static const int defaultThemeMode = 0;

  /// SharedPreferences key for theme
  static const String themePreferenceKey = 'theme_mode';

  // ============================================================
  // UI CONFIGURATION
  // ============================================================

  /// Default padding for screens
  static const double screenPadding = 16.0;

  /// Default card border radius
  static const double cardBorderRadius = 12.0;

  /// FAB elevation
  static const double fabElevation = 6.0;

  /// Animation duration in milliseconds
  static const int animationDurationMs = 300;

  /// Debounce duration for auto-save (milliseconds)
  static const int autoSaveDebounceMs = 1000;

  // ============================================================
  // NOTES CONFIGURATION
  // ============================================================

  /// Maximum title length for notes
  static const int maxNoteTitleLength = 100;

  /// Preview length for note content in list
  static const int notePreviewLength = 150;

  // ============================================================
  // TASKS CONFIGURATION
  // ============================================================

  /// Maximum task title length
  static const int maxTaskTitleLength = 200;

  // ============================================================
  // STATS CONFIGURATION
  // ============================================================

  /// Number of days to consider for weekly stats
  static const int weeklyStatsDays = 7;

  // ============================================================
  // FEATURE FLAGS
  // ============================================================

  /// Enable haptic feedback on task completion
  static const bool enableHapticFeedback = false;

  /// Enable celebration animation on all tasks completed
  static const bool enableCompletionCelebration = true;

  /// Enable smooth animations throughout the app
  static const bool enableAnimations = true;
}

/// Database column names for Notes table
class NoteColumns {
  NoteColumns._();

  static const String id = 'id';
  static const String title = 'title';
  static const String content = 'content';
  static const String isPinned = 'is_pinned';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
}

/// Database column names for Tasks table
class TaskColumns {
  TaskColumns._();

  static const String id = 'id';
  static const String title = 'title';
  static const String assignedDate = 'assigned_date';
  static const String scheduledTime = 'scheduled_time';
  static const String isCompleted = 'is_completed';
  static const String completedAt = 'completed_at';
}
