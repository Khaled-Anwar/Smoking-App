import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';
import '../../providers/user_provider.dart';
import '../../models/user_model.dart';
import '../../core/theme/app_theme.dart';
import '../home/main_navigation_screen.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  
  // Form controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _cigarettesPerDayController = TextEditingController();
  final _costPerPackController = TextEditingController();
  final _cigarettesPerPackController = TextEditingController(text: '20');
  
  DateTime _quitDate = DateTime.now();
  final List<String> _selectedMotivations = [];
  final List<String> _selectedTriggers = [];

  final List<String> _availableMotivations = [
    'Better health',
    'Save money',
    'Family/children',
    'Improved fitness',
    'Better appearance',
    'Social pressure',
    'Pregnancy',
    'Doctor\'s advice',
    'Bad breath/smell',
    'Self-control',
  ];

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
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _cigarettesPerDayController.dispose();
    _costPerPackController.dispose();
    _cigarettesPerPackController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 4) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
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

  Future<void> _completeOnboarding() async {
    if (!_validateCurrentPage()) return;

    final user = UserModel(
      id: const Uuid().v4(),
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      quitDate: _quitDate,
      cigarettesPerDay: int.tryParse(_cigarettesPerDayController.text) ?? 0,
      costPerPack: double.tryParse(_costPerPackController.text) ?? 0.0,
      cigarettesPerPack: int.tryParse(_cigarettesPerPackController.text) ?? 20,
      motivations: _selectedMotivations,
      triggers: _selectedTriggers,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      isOnboarded: true,
      timezone: DateTime.now().timeZoneName,
    );

    await ref.read(userProvider.notifier).createUser(user);

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
      );
    }
  }

  bool _validateCurrentPage() {
    switch (_currentPage) {
      case 0:
        return _nameController.text.trim().isNotEmpty;
      case 1:
        return _emailController.text.trim().isNotEmpty &&
               _emailController.text.contains('@');
      case 2:
        return _cigarettesPerDayController.text.isNotEmpty &&
               _costPerPackController.text.isNotEmpty;
      case 3:
        return _selectedMotivations.isNotEmpty;
      case 4:
        return _selectedTriggers.isNotEmpty;
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _currentPage > 0 ? _previousPage : null,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: (_currentPage + 1) / 5,
                      backgroundColor: theme.colorScheme.surfaceVariant,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  Text(
                    '${_currentPage + 1}/5',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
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
                  _buildWelcomePage(),
                  _buildPersonalInfoPage(),
                  _buildSmokingHabitsPage(),
                  _buildMotivationsPage(),
                  _buildTriggersPage(),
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
                      onPressed: _validateCurrentPage() ? _nextPage : null,
                      child: Text(_currentPage == 4 ? 'Get Started' : 'Next'),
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

  Widget _buildWelcomePage() {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.smoke_free,
            size: 100,
            color: theme.colorScheme.primary,
          )
              .animate()
              .scale(duration: 800.ms, curve: Curves.elasticOut)
              .fadeIn(duration: 600.ms),

          const SizedBox(height: 32),

          Text(
            'Welcome to QuitSmart AI',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          )
              .animate(delay: 400.ms)
              .fadeIn(duration: 800.ms)
              .slideY(begin: 0.3, end: 0),

          const SizedBox(height: 16),

          Text(
            'Your AI-powered companion for a smoke-free life. Let\'s personalize your journey to freedom.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          )
              .animate(delay: 800.ms)
              .fadeIn(duration: 800.ms)
              .slideY(begin: 0.3, end: 0),

          const SizedBox(height: 48),

          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'What should we call you?',
              hintText: 'Enter your name',
              prefixIcon: Icon(Icons.person),
            ),
            textCapitalization: TextCapitalization.words,
          )
              .animate(delay: 1200.ms)
              .fadeIn(duration: 600.ms)
              .slideX(begin: 0.3, end: 0),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoPage() {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Personal Information',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'This helps us personalize your experience and track your progress.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 32),

          TextField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Email Address',
              hintText: 'your@email.com',
              prefixIcon: Icon(Icons.email),
            ),
            keyboardType: TextInputType.emailAddress,
          ),

          const SizedBox(height: 24),

          Text(
            'When did you quit smoking?',
            style: theme.textTheme.titleMedium,
          ),

          const SizedBox(height: 16),

          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_today),
              title: Text(
                '${_quitDate.day}/${_quitDate.month}/${_quitDate.year}',
                style: theme.textTheme.titleMedium,
              ),
              subtitle: const Text('Tap to change'),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _quitDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  setState(() {
                    _quitDate = date;
                  });
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmokingHabitsPage() {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Smoking Habits',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Help us understand your previous smoking patterns to calculate your savings and health improvements.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 32),

          TextField(
            controller: _cigarettesPerDayController,
            decoration: const InputDecoration(
              labelText: 'Cigarettes per day',
              hintText: 'How many did you smoke daily?',
              prefixIcon: Icon(Icons.smoking_rooms),
            ),
            keyboardType: TextInputType.number,
          ),

          const SizedBox(height: 24),

          TextField(
            controller: _costPerPackController,
            decoration: const InputDecoration(
              labelText: 'Cost per pack (\$)',
              hintText: 'Price of a cigarette pack',
              prefixIcon: Icon(Icons.attach_money),
            ),
            keyboardType: TextInputType.numberWithOptions(decimal: true),
          ),

          const SizedBox(height: 24),

          TextField(
            controller: _cigarettesPerPackController,
            decoration: const InputDecoration(
              labelText: 'Cigarettes per pack',
              hintText: 'Usually 20',
              prefixIcon: Icon(Icons.inventory),
            ),
            keyboardType: TextInputType.number,
          ),
        ],
      ),
    );
  }

  Widget _buildMotivationsPage() {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Motivations',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'What motivates you to stay smoke-free? Select all that apply.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 24),

          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: _availableMotivations.length,
              itemBuilder: (context, index) {
                final motivation = _availableMotivations[index];
                final isSelected = _selectedMotivations.contains(motivation);
                
                return FilterChip(
                  label: Text(motivation),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedMotivations.add(motivation);
                      } else {
                        _selectedMotivations.remove(motivation);
                      }
                    });
                  },
                );
              },
            ),
          ),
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
            'Your Triggers',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'What situations typically triggered your urge to smoke? This helps us provide better support.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 24),

          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 3,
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
