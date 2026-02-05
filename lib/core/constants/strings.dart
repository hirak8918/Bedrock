// Externalized strings for the Bedrock application
//
// All user-facing text is centralized here to maintain consistency
// and facilitate future localization if needed.

class AppStrings {
  AppStrings._();

  // ============================================================
  // NAVIGATION
  // ============================================================

  static const String notesTab = 'Notes';
  static const String tasksTab = 'Tasks';
  static const String statsTab = 'Stats';

  // ============================================================
  // NOTES
  // ============================================================

  static const String notesTitle = 'Notes';
  static const String newNote = 'New Note';
  static const String editNote = 'Edit Note';
  static const String noteTitle = 'Title';
  static const String noteTitleHint = 'Note title';
  static const String noteContent = 'Content';
  static const String noteContentHint = 'Start writing...';
  static const String searchNotes = 'Search notes';
  static const String noNotes = 'No notes yet';
  static const String noNotesSubtitle = 'Tap + to create your first note';
  static const String pinNote = 'Pin';
  static const String unpinNote = 'Unpin';
  static const String deleteNote = 'Delete';
  static const String noteDeleted = 'Note deleted';
  static const String notePinned = 'Note pinned';
  static const String noteUnpinned = 'Note unpinned';
  static const String emptyNoteDiscarded = 'Empty note discarded';
  static const String pinnedNotes = 'Pinned';
  static const String otherNotes = 'Other';
  static const String noteSaved = 'Note saved';
  static const String copyText = 'Copy Text';
  static const String textCopied = 'Text copied to clipboard';

  // ============================================================
  // TASKS
  // ============================================================

  static const String tasksTitle = 'Tasks';
  static const String newTask = 'New Task';
  static const String taskTitleHint = 'What needs to be done?';
  static const String noTasks = 'No tasks for this day';
  static const String noTasksSubtitle = 'Tap + to add a task';
  static const String today = 'Today';
  static const String yesterday = 'Yesterday';
  static const String tomorrow = 'Tomorrow';
  static const String deleteTask = 'Delete';
  static const String taskDeleted = 'Task deleted';
  static const String taskCompleted = 'Task completed';
  static const String allTasksCompleted = 'All done!';
  static const String allTasksCompletedMessage =
      'Great work completing all your tasks for today!';
  static const String addTask = 'Add Task';
  static const String scheduledTime = 'Time';
  static const String setTime = 'Set Time';
  static const String noTimeSet = 'No time set';
  static const String markDone = 'Done';

  // ============================================================
  // STATS
  // ============================================================

  static const String statsTitle = 'Stats';
  static const String todayStats = 'Today';
  static const String weeklyStats = 'This Week';
  static const String currentStreak = 'Current Streak';
  static const String bestDay = 'Best Day';
  static const String tasksCompleted = 'tasks completed';
  static const String taskCompleted2 = 'task completed';
  static const String days = 'days';
  static const String day = 'day';
  static const String noStatsYet = 'No stats yet';
  static const String noStatsSubtitle =
      'Complete some tasks to see your progress';

  // ============================================================
  // SETTINGS
  // ============================================================

  static const String settingsTitle = 'Settings';
  static const String appearance = 'Appearance';
  static const String theme = 'Theme';
  static const String colorScheme = 'Color Scheme';
  static const String systemTheme = 'System';
  static const String lightTheme = 'Light';
  static const String darkTheme = 'Dark';
  static const String information = 'Information';
  static const String about = 'About';
  static const String termsAndConditions = 'Terms & Conditions';
  static const String appInfo = 'App Information';

  // ============================================================
  // ABOUT
  // ============================================================

  static const String aboutTitle = 'About Bedrock';
  static const String aboutContent = '''
Bedrock is a calm, reliable, offline-first productivity application that combines note-taking and day-wise task management in a clean, minimal interface.

Built with simplicity in mind, Bedrock helps you focus on what matters without the distractions of cloud syncing, accounts, or notifications.

Core Principles:
• Offline-first by design
• Minimalism over feature quantity
• Privacy by default
• Stability and performance over experimentation

Your data stays on your device, always.
''';

  // ============================================================
  // TERMS & CONDITIONS
  // ============================================================

  static const String termsTitle = 'Terms & Conditions';
  static const String termsContent = '''
By using Bedrock, you agree to the following terms:

1. Service Provided "As Is"
Bedrock is provided without warranties of any kind. We strive for stability and reliability, but cannot guarantee uninterrupted or error-free operation.

2. Local Data Storage
All your notes and tasks are stored locally on your device. No data is transmitted to external servers, and no cloud backup is provided.

3. Data Responsibility
You are responsible for backing up your device if you wish to preserve your data. The developer is not responsible for any data loss that may occur due to device failure, app uninstallation, or other circumstances.

4. No Data Collection
Bedrock does not collect, store, or transmit any personal information or usage data. There are no analytics, tracking, or advertising of any kind.

5. No Internet Usage
This application operates entirely offline and does not require or request internet permissions.

6. Updates
Future updates may modify these terms. Continued use of the application constitutes acceptance of any updated terms.

Last updated: 2026
''';

  // ============================================================
  // APP INFO
  // ============================================================

  static const String appInfoTitle = 'App Information';
  static const String version = 'Version';
  static const String platform = 'Platform';
  static const String storageType = 'Storage';
  static const String internetUsage = 'Internet Usage';
  static const String developer = 'Developer';

  // ============================================================
  // COMMON
  // ============================================================

  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';
  static const String delete = 'Delete';
  static const String save = 'Save';
  static const String undo = 'Undo';
  static const String ok = 'OK';
  static const String error = 'Error';
  static const String success = 'Success';
}
