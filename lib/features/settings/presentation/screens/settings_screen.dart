import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/theme/theme_provider.dart';
import 'about_screen.dart';
import 'terms_screen.dart';
import 'app_info_screen.dart';

/// Settings screen with theme selection, color scheme selection, and info links
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settingsTitle)),
      body: ListView(
        children: [
          // Appearance section
          _buildSectionHeader(context, AppStrings.appearance),

          Consumer<ThemeProvider>(
            builder: (context, themeProvider, _) => Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.palette_outlined,
                    color: colorScheme.primary,
                  ),
                  title: const Text(AppStrings.theme),
                  subtitle: Text(themeProvider.themeModeName),
                  onTap: () => _showThemeSelector(context, themeProvider),
                  trailing: const Icon(Icons.chevron_right),
                ),
                ListTile(
                  leading: Icon(
                    Icons.color_lens_outlined,
                    color: colorScheme.primary,
                  ),
                  title: const Text(AppStrings.colorScheme),
                  subtitle: Text(themeProvider.colorScheme.displayName),
                  onTap: () => _showColorSchemeSelector(context, themeProvider),
                  trailing: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),

          const Divider(indent: 16, endIndent: 16),

          // Information section
          _buildSectionHeader(context, AppStrings.information),

          ListTile(
            leading: Icon(Icons.info_outline, color: colorScheme.primary),
            title: const Text(AppStrings.about),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AboutScreen()),
            ),
          ),

          ListTile(
            leading: Icon(
              Icons.description_outlined,
              color: colorScheme.primary,
            ),
            title: const Text(AppStrings.termsAndConditions),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TermsScreen()),
            ),
          ),

          ListTile(
            leading: Icon(Icons.phone_android, color: colorScheme.primary),
            title: const Text(AppStrings.appInfo),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AppInfoScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: theme.textTheme.labelLarge?.copyWith(
          color: colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _showThemeSelector(BuildContext context, ThemeProvider provider) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                AppStrings.theme,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            RadioGroup<AppThemeMode>(
              groupValue: provider.themeMode,
              onChanged: (value) {
                if (value != null) {
                  provider.setThemeMode(value);
                  Navigator.pop(context);
                }
              },
              child: Column(
                children: AppThemeMode.values
                    .map(
                      (mode) => RadioListTile<AppThemeMode>(
                        title: Text(_getThemeModeName(mode)),
                        value: mode,
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showColorSchemeSelector(BuildContext context, ThemeProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                AppStrings.colorScheme,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Expanded(
              child: RadioGroup<ColorSchemePreset>(
                groupValue: provider.colorScheme,
                onChanged: (value) {
                  if (value != null) {
                    provider.setColorScheme(value);
                    Navigator.pop(context);
                  }
                },
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: ColorSchemePreset.values.length,
                  itemBuilder: (context, index) {
                    final preset = ColorSchemePreset.values[index];
                    return RadioListTile<ColorSchemePreset>(
                      title: Text(preset.displayName),
                      secondary: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: preset.primaryColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      value: preset,
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getThemeModeName(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.system:
        return AppStrings.systemTheme;
      case AppThemeMode.light:
        return AppStrings.lightTheme;
      case AppThemeMode.dark:
        return AppStrings.darkTheme;
    }
  }
}
