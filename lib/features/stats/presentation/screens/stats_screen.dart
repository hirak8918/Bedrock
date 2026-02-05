import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/strings.dart';
import '../../providers/stats_provider.dart';

/// Stats screen displaying productivity metrics
///
/// Shows today's completed tasks, weekly count,
/// current streak, and best performing day.
class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StatsProvider>().loadStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.statsTitle)),
      body: Consumer<StatsProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: colorScheme.error),
                  const SizedBox(height: 16),
                  Text(AppStrings.error, style: theme.textTheme.titleMedium),
                ],
              ),
            );
          }

          if (!provider.hasStats) {
            return _buildEmptyState(colorScheme, theme);
          }

          return RefreshIndicator(
            onRefresh: provider.loadStats,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Header
                Text(
                  'Your Progress',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Keep up the great work!',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),

                // Stats grid
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.2,
                  children: [
                    _buildStatCard(
                      context,
                      icon: Icons.today,
                      label: AppStrings.todayStats,
                      value: provider.stats.todayCompleted.toString(),
                      subtitle: provider.stats.todayCompleted == 1
                          ? AppStrings.taskCompleted2
                          : AppStrings.tasksCompleted,
                      color: colorScheme.primary,
                    ),
                    _buildStatCard(
                      context,
                      icon: Icons.calendar_view_week,
                      label: AppStrings.weeklyStats,
                      value: provider.stats.weeklyCompleted.toString(),
                      subtitle: provider.stats.weeklyCompleted == 1
                          ? AppStrings.taskCompleted2
                          : AppStrings.tasksCompleted,
                      color: colorScheme.secondary,
                    ),
                    _buildStatCard(
                      context,
                      icon: Icons.local_fire_department,
                      label: AppStrings.currentStreak,
                      value: provider.stats.currentStreak.toString(),
                      subtitle: provider.stats.currentStreak == 1
                          ? AppStrings.day
                          : AppStrings.days,
                      color: colorScheme.tertiary,
                    ),
                    _buildStatCard(
                      context,
                      icon: Icons.emoji_events,
                      label: AppStrings.bestDay,
                      value: provider.stats.bestDay ?? '-',
                      subtitle: 'most productive',
                      color: colorScheme.primary,
                      isSmallValue: provider.stats.bestDay != null,
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // Encouragement message
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.psychology,
                        size: 40,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Focus on progress, not perfection.',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Every task you complete moves you forward.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required String subtitle,
    required Color color,
    bool isSmallValue = false,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: isSmallValue
                    ? theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      )
                    : theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
              ),
              Text(
                subtitle,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ColorScheme colorScheme, ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bar_chart,
            size: 64,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            AppStrings.noStatsYet,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.noStatsSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}
