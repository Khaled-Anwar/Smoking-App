import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/craving_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/craving_model.dart';

class CravingHistoryScreen extends ConsumerStatefulWidget {
  const CravingHistoryScreen({super.key});

  @override
  ConsumerState<CravingHistoryScreen> createState() => _CravingHistoryScreenState();
}

class _CravingHistoryScreenState extends ConsumerState<CravingHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allCravings = ref.watch(cravingProvider);
    final cravingStats = ref.watch(cravingStatsProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text('Craving History'),
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Active'),
            Tab(text: 'Overcome'),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _selectedFilter = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'All', child: Text('All Time')),
              const PopupMenuItem(value: 'Today', child: Text('Today')),
              const PopupMenuItem(value: 'This Week', child: Text('This Week')),
              const PopupMenuItem(value: 'This Month', child: Text('This Month')),
            ],
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_selectedFilter),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats Summary
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total',
                    '${cravingStats['total']}',
                    theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Overcome',
                    '${cravingStats['overcome']}',
                    theme.colorScheme.successGreen,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Success Rate',
                    '${cravingStats['successRate'].toStringAsFixed(0)}%',
                    theme.colorScheme.warningOrange,
                  ),
                ),
              ],
            ),
          ),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildCravingList(_getFilteredCravings(allCravings)),
                _buildCravingList(allCravings.where((c) => !c.wasOvercome).toList()),
                _buildCravingList(allCravings.where((c) => c.wasOvercome).toList()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  List<CravingModel> _getFilteredCravings(List<CravingModel> cravings) {
    final now = DateTime.now();
    
    switch (_selectedFilter) {
      case 'Today':
        final startOfDay = DateTime(now.year, now.month, now.day);
        final endOfDay = startOfDay.add(const Duration(days: 1));
        return cravings.where((c) =>
            c.timestamp.isAfter(startOfDay) && c.timestamp.isBefore(endOfDay)).toList();
      
      case 'This Week':
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        final startOfWeekMidnight = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
        return cravings.where((c) => c.timestamp.isAfter(startOfWeekMidnight)).toList();
      
      case 'This Month':
        final startOfMonth = DateTime(now.year, now.month, 1);
        return cravings.where((c) => c.timestamp.isAfter(startOfMonth)).toList();
      
      default:
        return cravings;
    }
  }

  Widget _buildCravingList(List<CravingModel> cravings) {
    if (cravings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.psychology_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No cravings found',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Keep up the great work!',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: cravings.length,
      itemBuilder: (context, index) {
        final craving = cravings[index];
        return _buildCravingCard(craving, index);
      },
    );
  }

  Widget _buildCravingCard(CravingModel craving, int index) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showCravingDetails(craving),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  // Intensity indicator
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _getIntensityColor(theme, craving.intensity),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '${craving.intensity}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(width: 12),
                  
                  // Time and status
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          craving.formattedTimestamp,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${craving.timeOfDay} • ${craving.emotionalState}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Status indicator
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: craving.wasOvercome
                          ? theme.colorScheme.successGreen.withOpacity(0.2)
                          : theme.colorScheme.warningOrange.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      craving.wasOvercome ? 'Overcome' : 'Active',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: craving.wasOvercome
                            ? theme.colorScheme.successGreen
                            : theme.colorScheme.warningOrange,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Triggers
              if (craving.triggers.isNotEmpty) ...[
                Text(
                  'Triggers:',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: craving.triggers.map((trigger) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        trigger,
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
              
              // Coping strategies (if overcome)
              if (craving.wasOvercome && craving.copingStrategiesUsed.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Strategies used:',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  craving.copingStrategiesUsed.join(', '),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.successGreen,
                  ),
                ),
              ],
              
              // Notes
              if (craving.notes.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  craving.notes,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    )
        .animate(delay: (index * 100).ms)
        .fadeIn(duration: 600.ms)
        .slideX(begin: 0.2, end: 0);
  }

  Color _getIntensityColor(ThemeData theme, int intensity) {
    if (intensity <= 3) return theme.colorScheme.successGreen;
    if (intensity <= 6) return theme.colorScheme.warningOrange;
    return theme.colorScheme.dangerRed;
  }

  void _showCravingDetails(CravingModel craving) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        builder: (context, scrollController) {
          final theme = Theme.of(context);
          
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
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: _getIntensityColor(theme, craving.intensity),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          '${craving.intensity}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Craving Details',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            craving.formattedTimestamp,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: craving.wasOvercome
                            ? theme.colorScheme.successGreen.withOpacity(0.2)
                            : theme.colorScheme.warningOrange.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        craving.wasOvercome ? 'Overcome' : 'Active',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: craving.wasOvercome
                              ? theme.colorScheme.successGreen
                              : theme.colorScheme.warningOrange,
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Details
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    children: [
                      _buildDetailSection('Intensity', '${craving.intensity}/10 (${craving.intensityDescription})'),
                      _buildDetailSection('Triggers', craving.triggers.join(', ')),
                      _buildDetailSection('Emotional State', craving.emotionalState),
                      _buildDetailSection('Stress Level', '${craving.stressLevel}/10'),
                      _buildDetailSection('Social Context', craving.socialContext),
                      _buildDetailSection('Location', craving.location),
                      
                      if (craving.wasOvercome) ...[
                        _buildDetailSection('Duration', craving.formattedDuration),
                        if (craving.copingStrategiesUsed.isNotEmpty)
                          _buildDetailSection('Coping Strategies', craving.copingStrategiesUsed.join(', ')),
                        if (craving.hadSupport)
                          _buildDetailSection('Support Type', craving.supportType),
                      ],
                      
                      if (craving.notes.isNotEmpty)
                        _buildDetailSection('Notes', craving.notes),
                    ],
                  ),
                ),
                
                // Actions
                if (!craving.wasOvercome)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          _showOvercomeCravingDialog(craving);
                        },
                        child: const Text('Mark as Overcome'),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailSection(String title, String content) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            content.isEmpty ? 'Not specified' : content,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  void _showOvercomeCravingDialog(CravingModel craving) {
    // This would show a dialog to mark the craving as overcome
    // with options to select coping strategies used
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mark as Overcome'),
        content: const Text('Great job overcoming this craving! This feature will be enhanced to track the strategies you used.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(cravingProvider.notifier).markCravingAsOvercome(
                craving.id,
                strategiesUsed: ['Willpower'], // This would be selected by user
              );
              Navigator.of(context).pop();
            },
            child: const Text('Mark as Overcome'),
          ),
        ],
      ),
    );
  }
}
