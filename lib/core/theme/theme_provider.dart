import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/config.dart';

/// Color scheme presets for the app
enum ColorSchemePreset {
  indigo('Indigo', Color(0xFF5C6BC0), Color(0xFF26A69A)),
  ocean('Ocean', Color(0xFF0277BD), Color(0xFF00ACC1)),
  forest('Forest', Color(0xFF2E7D32), Color(0xFF66BB6A)),
  sunset('Sunset', Color(0xFFE65100), Color(0xFFFF7043)),
  lavender('Lavender', Color(0xFF7B1FA2), Color(0xFFBA68C8)),
  midnight('Midnight', Color(0xFF1A237E), Color(0xFF3949AB)),
  rose('Rose', Color(0xFFC2185B), Color(0xFFF06292)),
  teal('Teal', Color(0xFF00695C), Color(0xFF4DB6AC));

  final String displayName;
  final Color primaryColor;
  final Color secondaryColor;

  const ColorSchemePreset(
    this.displayName,
    this.primaryColor,
    this.secondaryColor,
  );
}

/// Theme mode options
enum AppThemeMode { system, light, dark }

/// Theme Provider for managing app theme state
///
/// Persists theme preference using SharedPreferences and
/// provides reactive theme updates throughout the app.
class ThemeProvider extends ChangeNotifier {
  static const String _colorSchemeKey = 'color_scheme_preset';

  AppThemeMode _themeMode = AppThemeMode.system;
  ColorSchemePreset _colorScheme = ColorSchemePreset.indigo;
  SharedPreferences? _prefs;
  bool _isInitialized = false;

  /// Current theme mode
  AppThemeMode get themeMode => _themeMode;

  /// Current color scheme
  ColorSchemePreset get colorScheme => _colorScheme;

  /// Whether the provider has been initialized
  bool get isInitialized => _isInitialized;

  /// Get the ThemeMode for MaterialApp
  ThemeMode get materialThemeMode {
    switch (_themeMode) {
      case AppThemeMode.system:
        return ThemeMode.system;
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
    }
  }

  /// Initialize the provider and load saved preference
  Future<void> initialize() async {
    if (_isInitialized) return;

    _prefs = await SharedPreferences.getInstance();

    // Load theme mode
    final savedMode =
        _prefs?.getInt(AppConfig.themePreferenceKey) ??
        AppConfig.defaultThemeMode;
    _themeMode = AppThemeMode.values[savedMode];

    // Load color scheme
    final colorSchemeIndex = _prefs?.getInt(_colorSchemeKey) ?? 0;
    if (colorSchemeIndex < ColorSchemePreset.values.length) {
      _colorScheme = ColorSchemePreset.values[colorSchemeIndex];
    }

    _isInitialized = true;
    notifyListeners();
  }

  /// Set theme mode and persist the preference
  Future<void> setThemeMode(AppThemeMode mode) async {
    if (_themeMode == mode) return;

    _themeMode = mode;
    await _prefs?.setInt(AppConfig.themePreferenceKey, mode.index);
    notifyListeners();
  }

  /// Set color scheme and persist the preference
  Future<void> setColorScheme(ColorSchemePreset scheme) async {
    if (_colorScheme == scheme) return;

    _colorScheme = scheme;
    await _prefs?.setInt(_colorSchemeKey, scheme.index);
    notifyListeners();
  }

  /// Get display name for current theme mode
  String get themeModeName {
    switch (_themeMode) {
      case AppThemeMode.system:
        return 'System';
      case AppThemeMode.light:
        return 'Light';
      case AppThemeMode.dark:
        return 'Dark';
    }
  }

  /// Get light theme with current color scheme
  ThemeData get lightTheme => _buildTheme(Brightness.light);

  /// Get dark theme with current color scheme
  ThemeData get darkTheme => _buildTheme(Brightness.dark);

  ThemeData _buildTheme(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _colorScheme.primaryColor,
      secondary: _colorScheme.secondaryColor,
      brightness: brightness,
    );

    // Adjust colors for better contrast in light mode
    final adjustedColorScheme = brightness == Brightness.light
        ? colorScheme.copyWith(
            onSurface: const Color(0xFF1A1A1A),
            onSurfaceVariant: const Color(0xFF444444),
          )
        : colorScheme;

    // Text theme using default system fonts (Roboto on Android)
    final textTheme = TextTheme(
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: adjustedColorScheme.onSurface,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: adjustedColorScheme.onSurface,
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: adjustedColorScheme.onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: adjustedColorScheme.onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: adjustedColorScheme.onSurface,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: adjustedColorScheme.onSurface,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: adjustedColorScheme.onSurface,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: adjustedColorScheme.onSurface,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: adjustedColorScheme.onSurfaceVariant,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: adjustedColorScheme.onSurface,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: adjustedColorScheme.onSurfaceVariant,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: adjustedColorScheme.onSurfaceVariant,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: adjustedColorScheme,
      textTheme: textTheme,

      // App Bar with premium styling
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 2,
        backgroundColor: adjustedColorScheme.surface,
        foregroundColor: adjustedColorScheme.onSurface,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: adjustedColorScheme.onSurface,
        ),
        surfaceTintColor: adjustedColorScheme.primary.withValues(alpha: 0.05),
      ),

      // Bottom Navigation with animation
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        height: 70,
        backgroundColor: adjustedColorScheme.surface,
        indicatorColor: adjustedColorScheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: adjustedColorScheme.primary,
            );
          }
          return TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: adjustedColorScheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(
              size: 24,
              color: adjustedColorScheme.onPrimaryContainer,
            );
          }
          return IconThemeData(
            size: 24,
            color: adjustedColorScheme.onSurfaceVariant,
          );
        }),
      ),

      // Cards with premium shadows
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: adjustedColorScheme.surfaceContainerHighest,
        surfaceTintColor: adjustedColorScheme.primary.withValues(alpha: 0.02),
      ),

      // Floating Action Button with animation
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 4,
        highlightElevation: 8,
        backgroundColor: adjustedColorScheme.primaryContainer,
        foregroundColor: adjustedColorScheme.onPrimaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        extendedTextStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),

      // Input Decoration
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: adjustedColorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: adjustedColorScheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        hintStyle: TextStyle(
          color: adjustedColorScheme.onSurfaceVariant.withValues(alpha: 0.6),
        ),
      ),

      // List Tiles
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),

      // Filled Buttons
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      // Outlined Buttons
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          side: BorderSide(color: adjustedColorScheme.outline),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      // Dialogs
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        surfaceTintColor: adjustedColorScheme.primary.withValues(alpha: 0.03),
      ),

      // Bottom Sheet
      bottomSheetTheme: BottomSheetThemeData(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        surfaceTintColor: adjustedColorScheme.primary.withValues(alpha: 0.03),
      ),

      // Snackbar
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentTextStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),

      // Date Picker
      datePickerTheme: DatePickerThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        headerBackgroundColor: adjustedColorScheme.primaryContainer,
        headerForegroundColor: adjustedColorScheme.onPrimaryContainer,
        surfaceTintColor: adjustedColorScheme.primary.withValues(alpha: 0.03),
      ),

      // Time Picker
      timePickerTheme: TimePickerThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        hourMinuteTextStyle: const TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.w500,
        ),
        dayPeriodTextStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),

      // Divider
      dividerTheme: DividerThemeData(
        color: adjustedColorScheme.outlineVariant,
        thickness: 1,
      ),

      // Checkboxes
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return adjustedColorScheme.primary;
          }
          return Colors.transparent;
        }),
      ),

      // Page transitions
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}
