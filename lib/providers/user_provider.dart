import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../core/services/hive_service.dart';

// User state notifier
class UserNotifier extends StateNotifier<UserModel?> {
  UserNotifier() : super(null) {
    _loadUser();
  }

  // Load user from local storage
  void _loadUser() {
    final user = HiveService.getUser();
    state = user;
  }

  // Create new user
  Future<void> createUser(UserModel user) async {
    await HiveService.saveUser(user);
    state = user;
  }

  // Update user
  Future<void> updateUser(UserModel updatedUser) async {
    await HiveService.saveUser(updatedUser);
    state = updatedUser;
  }

  // Update specific user fields
  Future<void> updateUserField({
    String? name,
    String? email,
    DateTime? quitDate,
    int? cigarettesPerDay,
    double? costPerPack,
    int? cigarettesPerPack,
    List<String>? motivations,
    List<String>? triggers,
    String? profileImagePath,
    bool? isOnboarded,
    Map<String, dynamic>? preferences,
  }) async {
    if (state == null) return;

    final updatedUser = state!.copyWith(
      name: name,
      email: email,
      quitDate: quitDate,
      cigarettesPerDay: cigarettesPerDay,
      costPerPack: costPerPack,
      cigarettesPerPack: cigarettesPerPack,
      motivations: motivations,
      triggers: triggers,
      profileImagePath: profileImagePath,
      isOnboarded: isOnboarded,
      preferences: preferences,
      updatedAt: DateTime.now(),
    );

    await HiveService.saveUser(updatedUser);
    state = updatedUser;
  }

  // Delete user
  Future<void> deleteUser() async {
    await HiveService.deleteUser();
    state = null;
  }

  // Check if user is onboarded
  bool get isOnboarded => state?.isOnboarded ?? false;

  // Get smoke-free statistics
  Map<String, dynamic> get smokeFreeStats {
    if (state == null) {
      return {
        'smokeFreeTime': Duration.zero,
        'moneySaved': 0.0,
        'cigarettesNotSmoked': 0,
        'lifeTimeGained': Duration.zero,
      };
    }

    return {
      'smokeFreeTime': state!.smokeFreeTime,
      'moneySaved': state!.moneySaved,
      'cigarettesNotSmoked': state!.cigarettesNotSmoked,
      'lifeTimeGained': state!.lifeTimeGained,
    };
  }

  // Get formatted smoke-free time
  String get formattedSmokeFreeTime {
    return state?.formattedSmokeFreeTime ?? '0 minutes';
  }

  // Get user's common triggers
  List<String> get userTriggers {
    return state?.triggers ?? [];
  }

  // Get user's motivations
  List<String> get userMotivations {
    return state?.motivations ?? [];
  }

  // Calculate daily savings
  double get dailySavings {
    if (state == null) return 0.0;
    final packsPerDay = state!.cigarettesPerDay / state!.cigarettesPerPack;
    return packsPerDay * state!.costPerPack;
  }

  // Calculate weekly savings
  double get weeklySavings => dailySavings * 7;

  // Calculate monthly savings
  double get monthlySavings => dailySavings * 30;

  // Calculate yearly savings
  double get yearlySavings => dailySavings * 365;

  // Get next milestone
  Map<String, dynamic>? get nextMilestone {
    if (state == null) return null;

    final smokeFreeHours = state!.smokeFreeTime.inHours;
    const milestones = [1, 6, 12, 24, 48, 72, 168, 336, 720, 2160, 4320, 8760];

    for (final milestone in milestones) {
      if (smokeFreeHours < milestone) {
        final hoursRemaining = milestone - smokeFreeHours;
        return {
          'hours': milestone,
          'hoursRemaining': hoursRemaining,
          'description': _getMilestoneDescription(milestone),
        };
      }
    }

    return null; // All milestones achieved
  }

  String _getMilestoneDescription(int hours) {
    switch (hours) {
      case 1:
        return 'First hour smoke-free';
      case 6:
        return 'Quarter day milestone';
      case 12:
        return 'Half day milestone';
      case 24:
        return 'One full day';
      case 48:
        return 'Two days strong';
      case 72:
        return 'Three days clean';
      case 168:
        return 'One week warrior';
      case 336:
        return 'Two weeks champion';
      case 720:
        return 'One month master';
      case 2160:
        return 'Three months hero';
      case 4320:
        return 'Six months legend';
      case 8760:
        return 'One year champion';
      default:
        return 'Major milestone';
    }
  }

  // Get health benefit for current smoke-free time
  String? get currentHealthBenefit {
    if (state == null) return null;

    final smokeFreeHours = state!.smokeFreeTime.inHours;
    const benefits = {
      1: "Your heart rate and blood pressure drop",
      12: "Carbon monoxide level in your blood drops to normal",
      24: "Your chance of a heart attack decreases",
      48: "Nerve endings start regrowing and your sense of smell and taste improve",
      72: "Breathing becomes easier and lung function increases",
      168: "Your risk of heart attack continues to drop",
      336: "Coughing and shortness of breath decrease",
      720: "Your risk of coronary heart disease is cut in half",
      2160: "Your stroke risk is reduced to that of a non-smoker",
      4320: "Your risk of cancer of the mouth, throat, esophagus, and bladder are cut in half",
      8760: "Your risk of dying from lung cancer is about half that of a smoker",
    };

    String? latestBenefit;
    for (final entry in benefits.entries) {
      if (smokeFreeHours >= entry.key) {
        latestBenefit = entry.value;
      } else {
        break;
      }
    }

    return latestBenefit;
  }
}

// Provider for user state
final userProvider = StateNotifierProvider<UserNotifier, UserModel?>((ref) {
  return UserNotifier();
});

// Provider for checking if user exists
final hasUserProvider = Provider<bool>((ref) {
  final user = ref.watch(userProvider);
  return user != null;
});

// Provider for onboarding status
final isOnboardedProvider = Provider<bool>((ref) {
  final user = ref.watch(userProvider);
  return user?.isOnboarded ?? false;
});

// Provider for smoke-free statistics
final smokeFreeStatsProvider = Provider<Map<String, dynamic>>((ref) {
  final userNotifier = ref.read(userProvider.notifier);
  return userNotifier.smokeFreeStats;
});

// Provider for formatted smoke-free time
final formattedSmokeFreeTimeProvider = Provider<String>((ref) {
  final userNotifier = ref.read(userProvider.notifier);
  return userNotifier.formattedSmokeFreeTime;
});

// Provider for daily savings
final dailySavingsProvider = Provider<double>((ref) {
  final userNotifier = ref.read(userProvider.notifier);
  return userNotifier.dailySavings;
});

// Provider for next milestone
final nextMilestoneProvider = Provider<Map<String, dynamic>?>((ref) {
  final userNotifier = ref.read(userProvider.notifier);
  return userNotifier.nextMilestone;
});

// Provider for current health benefit
final currentHealthBenefitProvider = Provider<String?>((ref) {
  final userNotifier = ref.read(userProvider.notifier);
  return userNotifier.currentHealthBenefit;
});
