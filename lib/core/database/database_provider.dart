import 'package:flutter/material.dart';
import 'app_database.dart';

/// Database Provider for dependency injection
///
/// Provides access to the database instance throughout the app
/// using Provider pattern.
class DatabaseProvider extends ChangeNotifier {
  bool _isInitialized = false;
  String? _error;

  /// Whether the database has been initialized
  bool get isInitialized => _isInitialized;

  /// Any initialization error that occurred
  String? get error => _error;

  /// Initialize the database
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Access the database to trigger initialization
      await AppDatabase.instance.database;
      _isInitialized = true;
      _error = null;
    } catch (e) {
      _error = e.toString();
      _isInitialized = false;
    }
    notifyListeners();
  }
}
