import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/config.dart';
import 'core/theme/theme_provider.dart';
import 'core/database/database_provider.dart';
import 'features/notes/providers/notes_provider.dart';
import 'features/tasks/providers/tasks_provider.dart';
import 'features/stats/providers/stats_provider.dart';
import 'shared/widgets/bottom_nav_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BedrockApp());
}

class BedrockApp extends StatelessWidget {
  const BedrockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Theme provider - initializes lazily
        ChangeNotifierProvider(create: (_) => ThemeProvider()..initialize()),

        // Database provider - initializes lazily
        ChangeNotifierProvider(create: (_) => DatabaseProvider()..initialize()),

        // Feature providers
        ChangeNotifierProvider(create: (_) => NotesProvider()),
        ChangeNotifierProvider(create: (_) => TasksProvider()),
        ChangeNotifierProvider(create: (_) => StatsProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: AppConfig.appName,
            debugShowCheckedModeBanner: false,

            // Theme configuration from provider
            theme: themeProvider.lightTheme,
            darkTheme: themeProvider.darkTheme,
            themeMode: themeProvider.materialThemeMode,

            // Home screen
            home: const AppShell(),
          );
        },
      ),
    );
  }
}
