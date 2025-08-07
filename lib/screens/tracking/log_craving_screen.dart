import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/craving_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/ai_service.dart';

class LogCravingScreen extends ConsumerStatefulWidget {
  const LogCravingScreen({super.key});

  @override
  ConsumerState<LogCravingScreen> createState() => _LogCravingScreenState();
}

class _LogCravingScreenState extends ConsumerState<LogCravingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  
  // Form data
  int _intensity = 5;
  final List<String> _selectedTriggers = [];
  String _location = '';
  String _emotionalState = 'neutral';
  int _stressLevel = 5;
  String _socialContext = 'alone';
  String _notes = '';
  
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();

  final List<String> _availableTriggers = [
    'Stress',
    'Alcohol',
    'Coffee',
    'After meals',
    'Driving',
    'Work breaks',
    'Social situations',
    'Boredom',
    'Phone calls',
    'Anxiety',
    'Anger',
    'Sadness',
    'Celebration',
    'Habit/routine',
  ];

  final List<String> _emotionalStates = [
    'Happy',
    'Sad',
    'Angry',
    'Anxious',
    'Stressed',
    'Bored',
    'Excited',
    'Frustrated',
    'Lonely',
    'Neutral',
  ];

  final List<String> _socialContexts = [
    'Alone',
    'With friends',
    'With family',
    'At work',
    'In public',
    'At home',
  ];

  bool _isLogging = false;

  @override
  void dispose() {
    _locationController.dispose();
    _notesController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _logCraving();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _logCraving() async {
    if (_isLogging) return;
    
    setState(() {
      _isLogging = true;
    });

    try {
      await ref.read(cravingProvider.notifier).addCraving(
        intensity: _intensity,
        triggers: _selectedTriggers,
        location: _locationController.text.trim().isEmpty 
            ? 'Not specified' 
            : _locationController.text.trim(),
        emotionalState: _emotionalState,
        stressLevel: _stressLevel,
        socialContext: _socialContext,
        notes: _notesController.text.trim(),
      );

      if (mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Craving logged successfully!'),
            backgroundColor: Theme.of(context).colorScheme.successGreen,
            action: SnackBarAction(
              label: 'Get AI Support',
              textColor: Colors.white,
              onPressed: () {
                _getAISupport();
              },
            ),
          ),
        );

        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error logging craving: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      setState(() {
        _isLogging = false;
      });
    }
  }

  Future<void> _getAISupport() async {
    try {
      final response = await AIService.getCravingSupport(
        intensity: _intensity,
        triggers: _selectedTriggers,
        emotionalState: _emotionalState,
      );
      
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('AI Support'),
            content: SingleChildScrollView(
              child: Text(response),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  // Navigate to AI chat
                },
                child: const Text('Continue Chat'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error getting AI support: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  bool _canProceed() {
    switch (_currentPage) {
      case 0:
        return true; // Intensity is always valid
      case 1:
        return _selectedTriggers.isNotEmpty;
      case 2:
        return true; // Emotional state and context are always valid
      case 3:
        return true; // Notes are optional
      default:
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text('Log Craving'),
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        actions: [
          if (_currentPage > 0)
            TextButton(
              onPressed: _logCraving,
              child: const Text('Skip'),
            ),
        ],
      ),
      body: Column(
        children: [
          // Progress indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: LinearProgressIndicator(
              value: (_currentPage + 1) / 4,
              backgroundColor: theme.colorScheme.surfaceVariant,
              valueColor: AlwaysStoppedAnimation<Color>(
                theme.colorScheme.primary,
              ),
            ),
          ),

          // Page content
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              children: [
                _buildIntensityPage(),
                _buildTriggersPage(),
                _buildContextPage(),
                _buildNotesPage(),
              ],
            ),
          ),

          // Navigation buttons
          Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                if (_currentPage > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _previousPage,
                      child: const Text('Back'),
                    ),
                  ),
                if (_currentPage > 0) const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _canProceed() 
                        ? (_isLogging ? null : _nextPage)
                        : null,
                    child: _isLogging
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_currentPage == 3 ? 'Log Craving' : 'Next'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntensityPage() {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How intense is your craving?',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          )
              .animate()
              .fadeIn(duration: 600.ms)
              .slideY(begin: 0.2, end: 0),

          const SizedBox(height: 8),

          Text(
            'Rate your craving intensity from 1 (very mild) to 10 (extremely intense)',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
              .animate(delay: 200.ms)
              .fadeIn(duration: 600.ms)
              .slideY(begin: 0.2, end: 0),

          const SizedBox(height: 48),

          // Intensity display
          Center(
            child: Column(
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: _getIntensityColor(theme, _intensity),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$_intensity',
                      style: theme.textTheme.headlineLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                )
                    .animate()
                    .scale(duration: 800.ms, curve: Curves.elasticOut)
                    .fadeIn(duration: 600.ms),

                const SizedBox(height: 16),

                Text(
                  _getIntensityDescription(_intensity),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: _getIntensityColor(theme, _intensity),
                  ),
                )
                    .animate(delay: 400.ms)
                    .fadeIn(duration: 600.ms),
              ],
            ),
          ),

          const SizedBox(height: 48),

          // Intensity slider
          Slider(
            value: _intensity.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            label: '$_intensity',
            onChanged: (value) {
              setState(() {
                _intensity = value.round();
              });
            },
          )
              .animate(delay: 600.ms)
              .fadeIn(duration: 600.ms)
              .slideX(begin: 0.2, end: 0),

          // Intensity scale labels
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Very Mild',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  'Extremely Intense',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          )
              .animate(delay: 800.ms)
              .fadeIn(duration: 600.ms),
        ],
      ),
    );
  }

  Widget _buildTriggersPage() {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What triggered this craving?',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          )
              .animate()
              .fadeIn(duration: 600.ms)
              .slideY(begin: 0.2, end: 0),

          const SizedBox(height: 8),

          Text(
            'Select all triggers that apply. Understanding your triggers helps build better coping strategies.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
              .animate(delay: 200.ms)
              .fadeIn(duration: 600.ms)
              .slideY(begin: 0.2, end: 0),

          const SizedBox(height: 24),

          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 2.5,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: _availableTriggers.length,
              itemBuilder: (context, index) {
                final trigger = _availableTriggers[index];
                final isSelected = _selectedTriggers.contains(trigger);
                
                return FilterChip(
                  label: Text(trigger),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedTriggers.add(trigger);
                      } else {
                        _selectedTriggers.remove(trigger);
                      }
                    });
                  },
                  selectedColor: theme.colorScheme.primaryContainer,
                  checkmarkColor: theme.colorScheme.primary,
                )
                    .animate(delay: (400 + index * 50).ms)
                    .fadeIn(duration: 600.ms)
                    .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1));
              },
            ),
          ),

          if (_selectedTriggers.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selected triggers:',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _selectedTriggers.join(', '),
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(duration: 600.ms)
                .slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }

  Widget _buildContextPage() {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Context & Environment',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          )
              .animate()
              .fadeIn(duration: 600.ms)
              .slideY(begin: 0.2, end: 0),

          const SizedBox(height: 8),

          Text(
            'Help us understand the situation and your emotional state.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
              .animate(delay: 200.ms)
              .fadeIn(duration: 600.ms)
              .slideY(begin: 0.2, end: 0),

          const SizedBox(height: 32),

          // Location
          TextField(
            controller: _locationController,
            decoration: const InputDecoration(
              labelText: 'Location (optional)',
              hintText: 'Where are you?',
              prefixIcon: Icon(Icons.location_on),
            ),
          )
              .animate(delay: 400.ms)
              .fadeIn(duration: 600.ms)
              .slideX(begin: 0.2, end: 0),

          const SizedBox(height: 24),

          // Emotional State
          Text(
            'How are you feeling?',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _emotionalStates.map((state) {
              final isSelected = _emotionalState == state.toLowerCase();
              return ChoiceChip(
                label: Text(state),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) {
                    setState(() {
                      _emotionalState = state.toLowerCase();
                    });
                  }
                },
              );
            }).toList(),
          )
              .animate(delay: 600.ms)
              .fadeIn(duration: 600.ms),

          const SizedBox(height: 24),

          // Social Context
          Text(
            'Social situation?',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _socialContexts.map((context) {
              final isSelected = _socialContext == context.toLowerCase();
              return ChoiceChip(
                label: Text(context),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) {
                    setState(() {
                      _socialContext = context.toLowerCase();
                    });
                  }
                },
              );
            }).toList(),
          )
              .animate(delay: 800.ms)
              .fadeIn(duration: 600.ms),

          const SizedBox(height: 24),

          // Stress Level
          Text(
            'Stress level: $_stressLevel/10',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),

          Slider(
            value: _stressLevel.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            label: '$_stressLevel',
            onChanged: (value) {
              setState(() {
                _stressLevel = value.round();
              });
            },
          )
              .animate(delay: 1000.ms)
              .fadeIn(duration: 600.ms)
              .slideX(begin: 0.2, end: 0),
        ],
      ),
    );
  }

  Widget _buildNotesPage() {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Additional Notes',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          )
              .animate()
              .fadeIn(duration: 600.ms)
              .slideY(begin: 0.2, end: 0),

          const SizedBox(height: 8),

          Text(
            'Any additional details about this craving? This information helps improve your personalized support.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
              .animate(delay: 200.ms)
              .fadeIn(duration: 600.ms)
              .slideY(begin: 0.2, end: 0),

          const SizedBox(height: 32),

          TextField(
            controller: _notesController,
            maxLines: 6,
            decoration: const InputDecoration(
              hintText: 'Describe what happened, how you felt, or any other relevant details...',
              border: OutlineInputBorder(),
            ),
          )
              .animate(delay: 400.ms)
              .fadeIn(duration: 600.ms)
              .slideY(begin: 0.2, end: 0),

          const SizedBox(height: 24),

          // Summary card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Summary',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSummaryRow('Intensity', '$_intensity/10'),
                  _buildSummaryRow('Triggers', _selectedTriggers.join(', ')),
                  _buildSummaryRow('Emotional State', _emotionalState),
                  _buildSummaryRow('Social Context', _socialContext),
                  _buildSummaryRow('Stress Level', '$_stressLevel/10'),
                  if (_locationController.text.isNotEmpty)
                    _buildSummaryRow('Location', _locationController.text),
                ],
              ),
            ),
          )
              .animate(delay: 600.ms)
              .fadeIn(duration: 600.ms)
              .slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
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
            child: Text(value.isEmpty ? 'Not specified' : value),
          ),
        ],
      ),
    );
  }

  Color _getIntensityColor(ThemeData theme, int intensity) {
    if (intensity <= 3) return theme.colorScheme.successGreen;
    if (intensity <= 6) return theme.colorScheme.warningOrange;
    return theme.colorScheme.dangerRed;
  }

  String _getIntensityDescription(int intensity) {
    switch (intensity) {
      case 1:
      case 2:
        return 'Very Mild';
      case 3:
      case 4:
        return 'Mild';
      case 5:
      case 6:
        return 'Moderate';
      case 7:
      case 8:
        return 'Strong';
      case 9:
      case 10:
        return 'Very Strong';
      default:
        return 'Unknown';
    }
  }
}
