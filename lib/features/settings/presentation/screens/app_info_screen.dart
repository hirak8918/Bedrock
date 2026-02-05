import 'package:flutter/material.dart';
import '../../../../config/config.dart';
import '../../../../core/constants/strings.dart';

/// App Information screen displaying technical details
class AppInfoScreen extends StatelessWidget {
  const AppInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.appInfoTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // App icon and name
          Center(
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.foundation,
                    size: 40,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  AppConfig.appName,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'v${AppConfig.appVersion}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Info cards
          _buildInfoCard(
            context,
            icon: Icons.tag,
            title: AppStrings.version,
            value: AppConfig.appVersion,
          ),
          _buildInfoCard(
            context,
            icon: Icons.phone_android,
            title: AppStrings.platform,
            value: AppConfig.platform,
          ),
          _buildInfoCard(
            context,
            icon: Icons.storage,
            title: AppStrings.storageType,
            value: AppConfig.storageType,
          ),
          _buildInfoCard(
            context,
            icon: Icons.person,
            title: AppStrings.developer,
            value: AppConfig.developerName,
          ),

          const SizedBox(height: 24),

          // Footer
          Center(
            child: Text(
              '© ${AppConfig.copyrightYear} ${AppConfig.developerName}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: colorScheme.primary, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
