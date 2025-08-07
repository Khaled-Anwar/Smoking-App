import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/user_provider.dart';
import '../../providers/craving_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/milestone_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(userProvider);
    final smokeFreeStats = ref.watch(smokeFreeStatsProvider);
    final cravingStats = ref.watch(cravingStatsProvider);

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
        child: CustomScrollView(
          slivers: [
            // Profile Header
            SliverAppBar(
              expandedHeight: 200,
              floating: false,
              pinned: true,
              backgroundColor: theme.colorScheme.primary,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        theme.colorScheme.primary,
                        theme.colorScheme.primary.withOpacity(0.8),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        child: Text(
                          user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      )
                          .animate()
                          .scale(duration: 800.ms, curve: Curves.elasticOut),
                      const SizedBox(height: 12),
                      Text(
                        user.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                          .animate(delay: 200.ms)
                          .fadeIn(duration: 600.ms),
                      Text(
                        'Smoke-free since ${_formatDate(user.quitDate)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                      )
                          .animate(delay: 400.ms)
                          .fadeIn(duration: 600.ms),
                    ],
                  ),
                ),
              ),
              actions: [
                IconButton(
                  onPressed: () {
                    _showSettingsBottomSheet(context, ref);
                  },
                  icon: const Icon(Icons.settings, color: Colors.white),
                ),
              ],
            ),

            // Profile Content
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Achievement Summary
                  Text(
                    'Your Journey',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Stats Grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.2,
                    children: [
                      StatCard(
                        title: 'Days Smoke-Free',
                        value: '${smokeFreeStats['smokeFreeTime'].inDays}',
                        icon: Icons.calendar_today,
                        color: theme.colorScheme.primary,
                      )
                          .animate(delay: 600.ms)
                          .fadeIn(duration: 600.ms)
                          .slideX(begin: -0.2, end: 0),
                      
                      StatCard(
                        title: 'Money Saved',
                        value: '\$${smokeFreeStats['moneySaved'].toStringAsFixed(0)}',
                        icon: Icons.savings,
                        color: theme.colorScheme.successGreen,
                      )
                          .animate(delay: 800.ms)
                          .fadeIn(duration: 600.ms)
                          .slideX(begin: 0.2, end: 0),
                      
                      StatCard(
                        title: 'Cravings Overcome',
                        value: '${cravingStats['overcome']}',
                        icon: Icons.check_circle,
                        color: theme.colorScheme.warningOrange,
                      )
                          .animate(delay: 1000.ms)
                          .fadeIn(duration: 600.ms)
                          .slideX(begin: -0.2, end: 0),
                      
                      StatCard(
                        title: 'Success Rate',
                        value: '${cravingStats['successRate'].toStringAsFixed(0)}%',
                        icon: Icons.trending_up,
                        color: theme.colorScheme.primary,
                      )
                          .animate(delay: 1200.ms)
                          .fadeIn(duration: 600.ms)
                          .slideX(begin: 0.2, end: 0),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Health Benefits
                  Text(
                    'Health Benefits',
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
                                Icons.favorite,
                                color: theme.colorScheme.successGreen,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Your Body is Healing',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ..._getHealthBenefits(smokeFreeStats['smokeFreeTime']).map(
                            (benefit) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    size: 16,
                                    color: theme.colorScheme.successGreen,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      benefit,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                      .animate(delay: 1400.ms)
                      .fadeIn(duration: 600.ms)
                      .slideY(begin: 0.2, end: 0),

                  const SizedBox(height: 24),

                  // Motivations
                  Text(
                    'Your Motivations',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: user.motivations.map((motivation) {
                      return Chip(
                        label: Text(motivation),
                        backgroundColor: theme.colorScheme.primaryContainer,
                      );
                    }).toList(),
                  )
                      .animate(delay: 1600.ms)
                      .fadeIn(duration: 600.ms),

                  const SizedBox(height: 24),

                  // Profile Details
                  Text(
                    'Profile Details',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _buildProfileDetailRow(
                            'Email',
                            user.email,
                            Icons.email,
                          ),
                          const Divider(),
                          _buildProfileDetailRow(
                            'Quit Date',
                            _formatDate(user.quitDate),
                            Icons.calendar_today,
                          ),
                          const Divider(),
                          _buildProfileDetailRow(
                            'Previous Daily Cigarettes',
                            '${user.cigarettesPerDay}',
                            Icons.smoking_rooms,
                          ),
                          const Divider(),
                          _buildProfileDetailRow(
                            'Cost per Pack',
                            '\$${user.costPerPack.toStringAsFixed(2)}',
                            Icons.attach_money,
                          ),
                        ],
                      ),
                    ),
                  )
                      .animate(delay: 1800.ms)
                      .fadeIn(duration: 600.ms)
                      .slideY(begin: 0.2, end: 0),

                  const SizedBox(height: 100), // Bottom padding
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  List<String> _getHealthBenefits(Duration smokeFreeTime) {
    final hours = smokeFreeTime.inHours;
    final benefits = <String>[];

    if (hours >= 1) {
      benefits.add('Your heart rate and blood pressure have dropped');
    }
    if (hours >= 12) {
      benefits.add('Carbon monoxide level in your blood has normalized');
    }
    if (hours >= 24) {
      benefits.add('Your chance of a heart attack has decreased');
    }
    if (hours >= 48) {
      benefits.add('Your sense of smell and taste are improving');
    }
    if (hours >= 72) {
      benefits.add('Breathing is becoming easier');
    }
    if (hours >= 168) {
      benefits.add('Your risk of heart attack continues to drop');
    }

    if (benefits.isEmpty) {
      benefits.add('Your body is starting to heal from the effects of smoking');
    }

    return benefits;
  }

  void _showSettingsBottomSheet(BuildContext context, WidgetRef ref) {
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
                  'Settings',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Settings options
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.edit),
                        title: const Text('Edit Profile'),
                        onTap: () {
                          Navigator.of(context).pop();
                          // Navigate to edit profile
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.notifications),
                        title: const Text('Notifications'),
                        onTap: () {
                          Navigator.of(context).pop();
                          // Navigate to notification settings
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.backup),
                        title: const Text('Backup & Sync'),
                        onTap: () {
                          Navigator.of(context).pop();
                          // Navigate to backup settings
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.help),
                        title: const Text('Help & Support'),
                        onTap: () {
                          Navigator.of(context).pop();
                          // Navigate to help
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.info),
                        title: const Text('About'),
                        onTap: () {
                          Navigator.of(context).pop();
                          _showAboutDialog(context);
                        },
                      ),
                      const Divider(),
                      ListTile(
                        leading: Icon(Icons.logout, color: Colors.red[600]),
                        title: Text(
                          'Reset All Data',
                          style: TextStyle(color: Colors.red[600]),
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          _showResetDataDialog(context, ref);
                        },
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

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'QuitSmart AI',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.smoke_free, size: 48),
      children: [
        const Text(
          'Your AI-powered companion for a smoke-free life. '
          'Built with Flutter and powered by advanced AI to provide '
          'personalized support on your journey to quit smoking.',
        ),
      ],
    );
  }

  void _showResetDataDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset All Data'),
        content: const Text(
          'This will permanently delete all your data including progress, '
          'cravings, and settings. This action cannot be undone.\n\n'
          'Are you sure you want to continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              // Reset all data
              await ref.read(userProvider.notifier).deleteUser();
              Navigator.of(context).pop();
              
              // Navigate back to onboarding
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/',
                (route) => false,
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}
