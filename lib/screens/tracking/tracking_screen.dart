import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/craving_provider.dart';
import '../../providers/user_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/quick_action_button.dart';
import 'log_craving_screen.dart';
import 'craving_history_screen.dart';

class TrackingScreen extends ConsumerWidget {
  const TrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cravingStats = ref.watch(cravingStatsProvider);
    final todaysCravings = ref.watch(todaysCravingsProvider);
    final topTriggers = ref.watch(topTriggersProvider);
    final topCopingStrategies = ref.watch(topCopingStrategiesProvider);
    final cravingInsights = ref.watch(cravingInsightsProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(cravingStatsProvider);
            ref.invalidate(todaysCravingsProvider);
          },
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                expandedHeight: 100,
                floating: true,
                pinned: true,
                backgroundColor: theme.colorScheme.surface,
                foregroundColor: theme.colorScheme.onSurface,
                flexibleSpace: FlexibleSpaceBar(
                  title: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Craving Tracker',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Monitor and overcome your cravings',
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const CravingHistoryScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.history),
                  ),
                ],
              ),

              // Main Content
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Quick Stats
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            title: 'Today\'s Cravings',
                            value: '${todaysCravings.length}',
                            icon: Icons.psychology,
                            color: theme.colorScheme.warningOrange,
                          )
                              .animate()
                              .fadeIn(duration: 600.ms)
                              .slideX(begin: -0.2, end: 0),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            title: 'Success Rate',
                            value: '${cravingStats['successRate'].toStringAsFixed(0)}%',
                            icon: Icons.trending_up,
                            color: theme.colorScheme.successGreen,
                          )
                              .animate(delay: 200.ms)
                              .fadeIn(duration: 600.ms)
                              .slideX(begin: 0.2, end: 0),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            title: 'Current Streak',
                            value: '${cravingStats['currentStreak']}',
                            icon: Icons.local_fire_department,
                            color: theme.colorScheme.primary,
                          )
                              .animate(delay: 400.ms)
                              .fadeIn(duration: 600.ms)
                              .slideX(begin: -0.2, end: 0),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            title: 'Total Overcome',
                            value: '${cravingStats['overcome']}',
                            icon: Icons.check_circle,
                            color: theme.colorScheme.successGreen,
                          )
                              .animate(delay: 600.ms)
                              .fadeIn(duration: 600.ms)
                              .slideX(begin: 0.2, end: 0),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Quick Actions
                    Text(
                      'Quick Actions',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: LargeQuickActionButton(
                            title: 'Log Craving',
                            subtitle: 'Track a new craving',
                            icon: Icons.add_circle_outline,
                            color: theme.colorScheme.warningOrange,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const LogCravingScreen(),
                                ),
                              );
                            },
                          )
                              .animate(delay: 800.ms)
                              .fadeIn(duration: 600.ms)
                              .slideY(begin: 0.2, end: 0),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Today's Cravings
                    if (todaysCravings.isNotEmpty) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Today\'s Cravings',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const CravingHistoryScreen(),
                                ),
                              );
                            },
                            child: const Text('View All'),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      ...todaysCravings.take(3).map((craving) {
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: _getIntensityColor(
                                  theme, craving.intensity),
                              child: Text(
                                '${craving.intensity}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              craving.triggers.join(', '),
                              style: theme.textTheme.titleMedium,
                            ),
                            subtitle: Text(
                              '${craving.formattedTimestamp} • ${craving.emotionalState}',
                              style: theme.textTheme.bodySmall,
                            ),
                            trailing: craving.wasOvercome
                                ? Icon(
                                    Icons.check_circle,
                                    color: theme.colorScheme.successGreen,
                                  )
                                : Icon(
                                    Icons.radio_button_unchecked,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                            onTap: () {
                              _showCravingDetails(context, craving, ref);
                            },
                          ),
                        )
                            .animate(delay: (1000 + todaysCravings.indexOf(craving) * 200).ms)
                            .fadeIn(duration: 600.ms)
                            .slideX(begin: 0.2, end: 0);
                      }).toList(),

                      const SizedBox(height: 24),
                    ],

                    // Insights
                    if (cravingInsights.isNotEmpty) ...[
                      Text(
                        'Insights',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 16),

                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.lightbulb,
                                    color: theme.colorScheme.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Your Patterns',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ...cravingInsights.map((insight) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.circle,
                                        size: 8,
                                        color: theme.colorScheme.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          insight,
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ],
                          ),
                        ),
                      )
                          .animate(delay: 1400.ms)
                          .fadeIn(duration: 600.ms)
                          .slideY(begin: 0.2, end: 0),

                      const SizedBox(height: 24),
                    ],

                    // Top Triggers
                    if (topTriggers.isNotEmpty) ...[
                      Text(
                        'Top Triggers',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 16),

                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: topTriggers.take(5).map((trigger) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        trigger.key,
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primaryContainer,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '${trigger.value}',
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      )
                          .animate(delay: 1600.ms)
                          .fadeIn(duration: 600.ms)
                          .slideY(begin: 0.2, end: 0),

                      const SizedBox(height: 24),
                    ],

                    // Top Coping Strategies
                    if (topCopingStrategies.isNotEmpty) ...[
                      Text(
                        'Most Effective Strategies',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 16),

                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: topCopingStrategies.take(5).map((strategy) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      color: theme.colorScheme.successGreen,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        strategy.key,
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.successGreen.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '${strategy.value} times',
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: theme.colorScheme.successGreen,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      )
                          .animate(delay: 1800.ms)
                          .fadeIn(duration: 600.ms)
                          .slideY(begin: 0.2, end: 0),
                    ],

                    const SizedBox(height: 100), // Bottom padding for FAB
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const LogCravingScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Log Craving'),
        backgroundColor: theme.colorScheme.warningOrange,
      )
          .animate(delay: 2000.ms)
          .fadeIn(duration: 600.ms)
          .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1)),
    );
  }

  Color _getIntensityColor(ThemeData theme, int intensity) {
    if (intensity <= 3) return theme.colorScheme.successGreen;
    if (intensity <= 6) return theme.colorScheme.warningOrange;
    return theme.colorScheme.dangerRed;
  }

  void _showCravingDetails(BuildContext context, craving, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        builder: (context, scrollController) {
          return Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Title
                Text(
                  'Craving Details',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Details
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    children: [
                      _buildDetailRow('Time', craving.formattedTimestamp),
                      _buildDetailRow('Intensity', '${craving.intensity}/10'),
                      _buildDetailRow('Triggers', craving.triggers.join(', ')),
                      _buildDetailRow('Emotional State', craving.emotionalState),
                      _buildDetailRow('Location', craving.location),
                      if (craving.notes.isNotEmpty)
                        _buildDetailRow('Notes', craving.notes),
                      if (craving.wasOvercome) ...[
                        _buildDetailRow('Status', 'Overcome ✅'),
                        if (craving.copingStrategiesUsed.isNotEmpty)
                          _buildDetailRow('Strategies Used', 
                              craving.copingStrategiesUsed.join(', ')),
                      ] else
                        _buildDetailRow('Status', 'Active'),
                    ],
                  ),
                ),
                
                // Actions
                if (!craving.wasOvercome)
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      // Navigate to overcome craving screen
                    },
                    child: const Text('Mark as Overcome'),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}
