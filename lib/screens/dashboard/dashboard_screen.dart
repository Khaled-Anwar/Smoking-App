import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/user_provider.dart';
import '../../providers/craving_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/milestone_card.dart';
import '../../widgets/quick_action_button.dart';
import '../tracking/log_craving_screen.dart';
import '../chat/ai_chat_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(userProvider);
    final smokeFreeStats = ref.watch(smokeFreeStatsProvider);
    final cravingStats = ref.watch(cravingStatsProvider);
    final nextMilestone = ref.watch(nextMilestoneProvider);
    final currentHealthBenefit = ref.watch(currentHealthBenefitProvider);

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            // Refresh data
            ref.invalidate(smokeFreeStatsProvider);
            ref.invalidate(cravingStatsProvider);
          },
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                expandedHeight: 120,
                floating: true,
                pinned: true,
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                flexibleSpace: FlexibleSpaceBar(
                  title: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Hello, ${user.name}!',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Keep up the great work! 💪',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  IconButton(
                    onPressed: () {
                      // Show notifications or settings
                    },
                    icon: const Icon(Icons.notifications_outlined),
                  ),
                ],
              ),

              // Main Content
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Smoke-Free Time Card
                    _buildSmokeFreeTimeCard(context, smokeFreeStats)
                        .animate()
                        .fadeIn(duration: 600.ms)
                        .slideY(begin: 0.2, end: 0),

                    const SizedBox(height: 16),

                    // Statistics Row
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            title: 'Money Saved',
                            value: '\$${smokeFreeStats['moneySaved'].toStringAsFixed(2)}',
                            icon: Icons.savings,
                            color: theme.colorScheme.successGreen,
                          )
                              .animate(delay: 200.ms)
                              .fadeIn(duration: 600.ms)
                              .slideX(begin: -0.2, end: 0),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            title: 'Cigarettes Avoided',
                            value: '${smokeFreeStats['cigarettesNotSmoked']}',
                            icon: Icons.smoke_free,
                            color: theme.colorScheme.primary,
                          )
                              .animate(delay: 400.ms)
                              .fadeIn(duration: 600.ms)
                              .slideX(begin: 0.2, end: 0),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Craving Statistics
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            title: 'Cravings Today',
                            value: '${ref.watch(todaysCravingsProvider).length}',
                            icon: Icons.psychology,
                            color: theme.colorScheme.warningOrange,
                          )
                              .animate(delay: 600.ms)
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
                              .animate(delay: 800.ms)
                              .fadeIn(duration: 600.ms)
                              .slideX(begin: 0.2, end: 0),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Next Milestone
                    if (nextMilestone != null)
                      MilestoneCard(
                        title: nextMilestone['description'],
                        progress: (nextMilestone['hours'] - nextMilestone['hoursRemaining']) / nextMilestone['hours'],
                        timeRemaining: '${nextMilestone['hoursRemaining']} hours to go',
                      )
                          .animate(delay: 1000.ms)
                          .fadeIn(duration: 600.ms)
                          .slideY(begin: 0.2, end: 0),

                    const SizedBox(height: 16),

                    // Health Benefit
                    if (currentHealthBenefit != null)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.favorite,
                                    color: theme.colorScheme.successGreen,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Health Benefit',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                currentHealthBenefit,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      )
                          .animate(delay: 1200.ms)
                          .fadeIn(duration: 600.ms)
                          .slideY(begin: 0.2, end: 0),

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
                          child: QuickActionButton(
                            title: 'Log Craving',
                            subtitle: 'Track your urges',
                            icon: Icons.psychology_outlined,
                            color: theme.colorScheme.warningOrange,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const LogCravingScreen(),
                                ),
                              );
                            },
                          )
                              .animate(delay: 1400.ms)
                              .fadeIn(duration: 600.ms)
                              .slideX(begin: -0.2, end: 0),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: QuickActionButton(
                            title: 'AI Support',
                            subtitle: 'Get instant help',
                            icon: Icons.chat_outlined,
                            color: theme.colorScheme.primary,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const AIChatScreen(),
                                ),
                              );
                            },
                          )
                              .animate(delay: 1600.ms)
                              .fadeIn(duration: 600.ms)
                              .slideX(begin: 0.2, end: 0),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Craving Trends Chart
                    if (cravingStats['total'] > 0)
                      _buildCravingTrendsChart(context, ref)
                          .animate(delay: 1800.ms)
                          .fadeIn(duration: 600.ms)
                          .slideY(begin: 0.2, end: 0),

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
      )
          .animate(delay: 2000.ms)
          .fadeIn(duration: 600.ms)
          .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1)),
    );
  }

  Widget _buildSmokeFreeTimeCard(BuildContext context, Map<String, dynamic> stats) {
    final theme = Theme.of(context);
    final smokeFreeTime = stats['smokeFreeTime'] as Duration;
    
    final days = smokeFreeTime.inDays;
    final hours = smokeFreeTime.inHours % 24;
    final minutes = smokeFreeTime.inMinutes % 60;

    return Card(
      elevation: 4,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              theme.colorScheme.primary,
              theme.colorScheme.primary.withOpacity(0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.smoke_free,
                  color: Colors.white,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Text(
                  'Smoke-Free Time',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildTimeUnit(context, days.toString(), 'Days'),
                _buildTimeUnit(context, hours.toString(), 'Hours'),
                _buildTimeUnit(context, minutes.toString(), 'Minutes'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeUnit(BuildContext context, String value, String label) {
    final theme = Theme.of(context);
    
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.headlineMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: Colors.white.withOpacity(0.9),
          ),
        ),
      ],
    );
  }

  Widget _buildCravingTrendsChart(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cravingNotifier = ref.read(cravingProvider.notifier);
    final frequencyTrend = cravingNotifier.frequencyTrend;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Craving Trends (Last 7 Days)',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true, reservedSize: 30),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                          if (value.toInt() >= 0 && value.toInt() < days.length) {
                            return Text(days[value.toInt()]);
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: frequencyTrend.asMap().entries.map((entry) {
                        return FlSpot(entry.key.toDouble(), entry.value.toDouble());
                      }).toList(),
                      isCurved: true,
                      color: theme.colorScheme.primary,
                      barWidth: 3,
                      dotData: FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: theme.colorScheme.primary.withOpacity(0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
