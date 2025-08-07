import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/craving_model.dart';
import '../core/services/hive_service.dart';
import '../core/services/notification_service.dart';
import '../core/constants/app_constants.dart';

// Craving state notifier
class CravingNotifier extends StateNotifier<List<CravingModel>> {
  CravingNotifier() : super([]) {
    _loadCravings();
  }

  final _uuid = const Uuid();

  // Load cravings from local storage
  void _loadCravings() {
    final cravings = HiveService.getAllCravings();
    cravings.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    state = cravings;
  }

  // Add new craving
  Future<void> addCraving({
    required int intensity,
    required List<String> triggers,
    required String location,
    required String emotionalState,
    int stressLevel = 5,
    String socialContext = 'alone',
    String notes = '',
    double latitude = 0.0,
    double longitude = 0.0,
  }) async {
    final craving = CravingModel(
      id: _uuid.v4(),
      timestamp: DateTime.now(),
      intensity: intensity,
      triggers: triggers,
      location: location,
      emotionalState: emotionalState,
      stressLevel: stressLevel,
      socialContext: socialContext,
      notes: notes,
      latitude: latitude,
      longitude: longitude,
    );

    await HiveService.saveCraving(craving);
    
    // Schedule reminder notification
    await NotificationService.scheduleCravingReminder(
      AppConstants.defaultCravingDurationMinutes,
    );

    // Update state
    state = [craving, ...state];
  }

  // Update craving (mark as overcome, add coping strategies, etc.)
  Future<void> updateCraving(String id, {
    bool? wasOvercome,
    List<String>? copingStrategiesUsed,
    Duration? duration,
    String? notes,
    bool? hadSupport,
    String? supportType,
  }) async {
    final cravingIndex = state.indexWhere((c) => c.id == id);
    if (cravingIndex == -1) return;

    final updatedCraving = state[cravingIndex].copyWith(
      wasOvercome: wasOvercome,
      copingStrategiesUsed: copingStrategiesUsed,
      duration: duration,
      notes: notes,
      hadSupport: hadSupport,
      supportType: supportType,
      resolvedAt: wasOvercome == true ? DateTime.now() : null,
    );

    await HiveService.saveCraving(updatedCraving);

    // Update state
    final newState = [...state];
    newState[cravingIndex] = updatedCraving;
    state = newState;
  }

  // Mark craving as overcome
  Future<void> markCravingAsOvercome(
    String id, {
    required List<String> strategiesUsed,
    String? notes,
    Duration? actualDuration,
    bool hadSupport = false,
    String supportType = '',
  }) async {
    await updateCraving(
      id,
      wasOvercome: true,
      copingStrategiesUsed: strategiesUsed,
      duration: actualDuration,
      notes: notes,
      hadSupport: hadSupport,
      supportType: supportType,
    );
  }

  // Delete craving
  Future<void> deleteCraving(String id) async {
    await HiveService.deleteCraving(id);
    state = state.where((craving) => craving.id != id).toList();
  }

  // Get today's cravings
  List<CravingModel> get todaysCravings {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return state.where((craving) =>
        craving.timestamp.isAfter(startOfDay) &&
        craving.timestamp.isBefore(endOfDay)).toList();
  }

  // Get this week's cravings
  List<CravingModel> get thisWeeksCravings {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeekMidnight = DateTime(
        startOfWeek.year, startOfWeek.month, startOfWeek.day);
    final endOfWeek = startOfWeekMidnight.add(const Duration(days: 7));

    return state.where((craving) =>
        craving.timestamp.isAfter(startOfWeekMidnight) &&
        craving.timestamp.isBefore(endOfWeek)).toList();
  }

  // Get cravings by date range
  List<CravingModel> getCravingsByDateRange(DateTime start, DateTime end) {
    return state.where((craving) =>
        craving.timestamp.isAfter(start) &&
        craving.timestamp.isBefore(end)).toList();
  }

  // Get active cravings (not overcome yet)
  List<CravingModel> get activeCravings {
    return state.where((craving) => !craving.wasOvercome).toList();
  }

  // Get overcome cravings
  List<CravingModel> get overcomeCravings {
    return state.where((craving) => craving.wasOvercome).toList();
  }

  // Get average craving intensity
  double get averageCravingIntensity {
    if (state.isEmpty) return 0.0;
    final totalIntensity = state.fold<int>(0, (sum, craving) => sum + craving.intensity);
    return totalIntensity / state.length;
  }

  // Get most common triggers
  Map<String, int> get triggerFrequency {
    final Map<String, int> triggerCounts = {};
    
    for (final craving in state) {
      for (final trigger in craving.triggers) {
        triggerCounts[trigger] = (triggerCounts[trigger] ?? 0) + 1;
      }
    }
    
    return triggerCounts;
  }

  // Get most common triggers (sorted)
  List<MapEntry<String, int>> get topTriggers {
    final triggers = triggerFrequency.entries.toList();
    triggers.sort((a, b) => b.value.compareTo(a.value));
    return triggers.take(5).toList();
  }

  // Get craving patterns by time of day
  Map<String, int> get cravingsByTimeOfDay {
    final Map<String, int> timePatterns = {
      'Morning': 0,
      'Afternoon': 0,
      'Evening': 0,
      'Night': 0,
    };

    for (final craving in state) {
      timePatterns[craving.timeOfDay] = (timePatterns[craving.timeOfDay] ?? 0) + 1;
    }

    return timePatterns;
  }

  // Get craving patterns by day of week
  Map<String, int> get cravingsByDayOfWeek {
    final Map<String, int> dayPatterns = {
      'Monday': 0,
      'Tuesday': 0,
      'Wednesday': 0,
      'Thursday': 0,
      'Friday': 0,
      'Saturday': 0,
      'Sunday': 0,
    };

    for (final craving in state) {
      dayPatterns[craving.dayOfWeek] = (dayPatterns[craving.dayOfWeek] ?? 0) + 1;
    }

    return dayPatterns;
  }

  // Get success rate (percentage of cravings overcome)
  double get successRate {
    if (state.isEmpty) return 0.0;
    final overcomeCravingsCount = overcomeCravings.length;
    return (overcomeCravingsCount / state.length) * 100;
  }

  // Get most effective coping strategies
  Map<String, int> get copingStrategyEffectiveness {
    final Map<String, int> strategyCounts = {};
    
    for (final craving in overcomeCravings) {
      for (final strategy in craving.copingStrategiesUsed) {
        strategyCounts[strategy] = (strategyCounts[strategy] ?? 0) + 1;
      }
    }
    
    return strategyCounts;
  }

  // Get top coping strategies (sorted by effectiveness)
  List<MapEntry<String, int>> get topCopingStrategies {
    final strategies = copingStrategyEffectiveness.entries.toList();
    strategies.sort((a, b) => b.value.compareTo(a.value));
    return strategies.take(5).toList();
  }

  // Get craving intensity trends (last 7 days)
  List<double> get intensityTrend {
    final now = DateTime.now();
    final trends = <double>[];
    
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      
      final dayCravings = state.where((craving) =>
          craving.timestamp.isAfter(startOfDay) &&
          craving.timestamp.isBefore(endOfDay)).toList();
      
      if (dayCravings.isEmpty) {
        trends.add(0.0);
      } else {
        final avgIntensity = dayCravings.fold<int>(0, (sum, c) => sum + c.intensity) / dayCravings.length;
        trends.add(avgIntensity);
      }
    }
    
    return trends;
  }

  // Get craving frequency trends (last 7 days)
  List<int> get frequencyTrend {
    final now = DateTime.now();
    final trends = <int>[];
    
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      
      final dayCravings = state.where((craving) =>
          craving.timestamp.isAfter(startOfDay) &&
          craving.timestamp.isBefore(endOfDay)).length;
      
      trends.add(dayCravings);
    }
    
    return trends;
  }

  // Get insights based on craving patterns
  List<String> get insights {
    final insights = <String>[];
    
    // Trigger insights
    final topTriggersList = topTriggers;
    if (topTriggersList.isNotEmpty) {
      insights.add("Your most common trigger is '${topTriggersList.first.key}' (${topTriggersList.first.value} times)");
    }
    
    // Time pattern insights
    final timePatterns = cravingsByTimeOfDay;
    final peakTime = timePatterns.entries.reduce((a, b) => a.value > b.value ? a : b);
    if (peakTime.value > 0) {
      insights.add("You experience most cravings in the ${peakTime.key.toLowerCase()}");
    }
    
    // Success rate insights
    final rate = successRate;
    if (rate >= 80) {
      insights.add("Excellent! You're overcoming ${rate.toStringAsFixed(0)}% of your cravings");
    } else if (rate >= 60) {
      insights.add("Good progress! You're overcoming ${rate.toStringAsFixed(0)}% of your cravings");
    } else if (rate > 0) {
      insights.add("Keep working! You're overcoming ${rate.toStringAsFixed(0)}% of your cravings");
    }
    
    // Intensity insights
    final avgIntensity = averageCravingIntensity;
    if (avgIntensity > 7) {
      insights.add("Your cravings tend to be intense. Consider stronger coping strategies");
    } else if (avgIntensity < 4) {
      insights.add("Great! Your cravings are generally mild and manageable");
    }
    
    return insights;
  }

  // Get current streak of overcome cravings
  int get currentOvercomeStreak {
    int streak = 0;
    for (final craving in state) {
      if (craving.wasOvercome) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  // Get longest streak of overcome cravings
  int get longestOvercomeStreak {
    int longestStreak = 0;
    int currentStreak = 0;
    
    for (final craving in state.reversed) {
      if (craving.wasOvercome) {
        currentStreak++;
        longestStreak = currentStreak > longestStreak ? currentStreak : longestStreak;
      } else {
        currentStreak = 0;
      }
    }
    
    return longestStreak;
  }
}

// Provider for craving state
final cravingProvider = StateNotifierProvider<CravingNotifier, List<CravingModel>>((ref) {
  return CravingNotifier();
});

// Provider for today's cravings
final todaysCravingsProvider = Provider<List<CravingModel>>((ref) {
  final cravingNotifier = ref.read(cravingProvider.notifier);
  return cravingNotifier.todaysCravings;
});

// Provider for active cravings
final activeCravingsProvider = Provider<List<CravingModel>>((ref) {
  final cravingNotifier = ref.read(cravingProvider.notifier);
  return cravingNotifier.activeCravings;
});

// Provider for craving statistics
final cravingStatsProvider = Provider<Map<String, dynamic>>((ref) {
  final cravingNotifier = ref.read(cravingProvider.notifier);
  return {
    'total': cravingNotifier.state.length,
    'overcome': cravingNotifier.overcomeCravings.length,
    'active': cravingNotifier.activeCravings.length,
    'successRate': cravingNotifier.successRate,
    'averageIntensity': cravingNotifier.averageCravingIntensity,
    'currentStreak': cravingNotifier.currentOvercomeStreak,
    'longestStreak': cravingNotifier.longestOvercomeStreak,
  };
});

// Provider for craving insights
final cravingInsightsProvider = Provider<List<String>>((ref) {
  final cravingNotifier = ref.read(cravingProvider.notifier);
  return cravingNotifier.insights;
});

// Provider for top triggers
final topTriggersProvider = Provider<List<MapEntry<String, int>>>((ref) {
  final cravingNotifier = ref.read(cravingProvider.notifier);
  return cravingNotifier.topTriggers;
});

// Provider for top coping strategies
final topCopingStrategiesProvider = Provider<List<MapEntry<String, int>>>((ref) {
  final cravingNotifier = ref.read(cravingProvider.notifier);
  return cravingNotifier.topCopingStrategies;
});
