import 'package:hive_flutter/hive_flutter.dart';
import '../constants/app_constants.dart';
import '../../models/user_model.dart';
import '../../models/smoking_session_model.dart';
import '../../models/craving_model.dart';
import '../../models/achievement_model.dart';

class HiveService {
  static late Box<UserModel> _userBox;
  static late Box<SmokingSessionModel> _smokingSessionBox;
  static late Box<CravingModel> _cravingBox;
  static late Box<AchievementModel> _achievementBox;
  static late Box<dynamic> _settingsBox;

  static Future<void> init() async {
    // Register adapters
    Hive.registerAdapter(UserModelAdapter());
    Hive.registerAdapter(SmokingSessionModelAdapter());
    Hive.registerAdapter(CravingModelAdapter());
    Hive.registerAdapter(AchievementModelAdapter());

    // Open boxes
    _userBox = await Hive.openBox<UserModel>(AppConstants.userBoxName);
    _smokingSessionBox = await Hive.openBox<SmokingSessionModel>(
        AppConstants.smokingSessionBoxName);
    _cravingBox = await Hive.openBox<CravingModel>(AppConstants.cravingBoxName);
    _achievementBox = await Hive.openBox<AchievementModel>(
        AppConstants.achievementBoxName);
    _settingsBox = await Hive.openBox(AppConstants.settingsBoxName);

    // Initialize default settings if not exists
    await _initializeDefaultSettings();
  }

  // User operations
  static Future<void> saveUser(UserModel user) async {
    await _userBox.put('current_user', user);
  }

  static UserModel? getUser() {
    return _userBox.get('current_user');
  }

  static Future<void> deleteUser() async {
    await _userBox.delete('current_user');
  }

  // Smoking session operations
  static Future<void> saveSmokingSession(SmokingSessionModel session) async {
    await _smokingSessionBox.put(session.id, session);
  }

  static List<SmokingSessionModel> getAllSmokingSessions() {
    return _smokingSessionBox.values.toList();
  }

  static List<SmokingSessionModel> getSmokingSessionsByDateRange(
      DateTime start, DateTime end) {
    return _smokingSessionBox.values
        .where((session) =>
            session.timestamp.isAfter(start) && session.timestamp.isBefore(end))
        .toList();
  }

  static SmokingSessionModel? getLastSmokingSession() {
    final sessions = _smokingSessionBox.values.toList();
    if (sessions.isEmpty) return null;
    
    sessions.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return sessions.first;
  }

  static Future<void> deleteSmokingSession(String id) async {
    await _smokingSessionBox.delete(id);
  }

  // Craving operations
  static Future<void> saveCraving(CravingModel craving) async {
    await _cravingBox.put(craving.id, craving);
  }

  static List<CravingModel> getAllCravings() {
    return _cravingBox.values.toList();
  }

  static List<CravingModel> getCravingsByDateRange(
      DateTime start, DateTime end) {
    return _cravingBox.values
        .where((craving) =>
            craving.timestamp.isAfter(start) && craving.timestamp.isBefore(end))
        .toList();
  }

  static List<CravingModel> getTodaysCravings() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    
    return getCravingsByDateRange(startOfDay, endOfDay);
  }

  static Future<void> deleteCraving(String id) async {
    await _cravingBox.delete(id);
  }

  // Achievement operations
  static Future<void> saveAchievement(AchievementModel achievement) async {
    await _achievementBox.put(achievement.id, achievement);
  }

  static List<AchievementModel> getAllAchievements() {
    return _achievementBox.values.toList();
  }

  static List<AchievementModel> getUnlockedAchievements() {
    return _achievementBox.values
        .where((achievement) => achievement.isUnlocked)
        .toList();
  }

  static AchievementModel? getAchievementById(String id) {
    return _achievementBox.get(id);
  }

  static Future<void> unlockAchievement(String id) async {
    final achievement = _achievementBox.get(id);
    if (achievement != null) {
      achievement.isUnlocked = true;
      achievement.unlockedAt = DateTime.now();
      await _achievementBox.put(id, achievement);
    }
  }

  // Settings operations
  static Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  static T? getSetting<T>(String key) {
    return _settingsBox.get(key) as T?;
  }

  static Map<String, dynamic> getAllSettings() {
    final Map<String, dynamic> settings = {};
    for (final key in _settingsBox.keys) {
      settings[key.toString()] = _settingsBox.get(key);
    }
    return settings;
  }

  static Future<void> deleteSetting(String key) async {
    await _settingsBox.delete(key);
  }

  // Statistics and analytics
  static int getTotalSmokingSessions() {
    return _smokingSessionBox.length;
  }

  static int getTotalCravings() {
    return _cravingBox.length;
  }

  static int getTotalAchievements() {
    return getUnlockedAchievements().length;
  }

  static Duration getSmokeFreeTime() {
    final lastSession = getLastSmokingSession();
    if (lastSession == null) {
      // If no smoking sessions recorded, assume they just started
      return Duration.zero;
    }
    return DateTime.now().difference(lastSession.timestamp);
  }

  static double getAverageCravingIntensity() {
    final cravings = getAllCravings();
    if (cravings.isEmpty) return 0.0;
    
    final totalIntensity = cravings.fold<int>(
        0, (sum, craving) => sum + craving.intensity);
    return totalIntensity / cravings.length;
  }

  static List<CravingModel> getCravingsThisWeek() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeekMidnight = DateTime(
        startOfWeek.year, startOfWeek.month, startOfWeek.day);
    final endOfWeek = startOfWeekMidnight.add(const Duration(days: 7));
    
    return getCravingsByDateRange(startOfWeekMidnight, endOfWeek);
  }

  static Map<String, int> getCravingTriggerStats() {
    final cravings = getAllCravings();
    final Map<String, int> triggerCounts = {};
    
    for (final craving in cravings) {
      for (final trigger in craving.triggers) {
        triggerCounts[trigger] = (triggerCounts[trigger] ?? 0) + 1;
      }
    }
    
    return triggerCounts;
  }

  // Data management
  static Future<void> clearAllData() async {
    await _userBox.clear();
    await _smokingSessionBox.clear();
    await _cravingBox.clear();
    await _achievementBox.clear();
    await _settingsBox.clear();
    await _initializeDefaultSettings();
  }

  static Future<void> exportData() async {
    // TODO: Implement data export functionality
    // This could export to JSON format for backup purposes
  }

  static Future<void> importData(Map<String, dynamic> data) async {
    // TODO: Implement data import functionality
    // This could import from JSON format for data restoration
  }

  // Private helper methods
  static Future<void> _initializeDefaultSettings() async {
    final currentSettings = getAllSettings();
    
    for (final entry in AppConstants.defaultSettings.entries) {
      if (!currentSettings.containsKey(entry.key)) {
        await saveSetting(entry.key, entry.value);
      }
    }
  }

  // Close all boxes (call this when app is closing)
  static Future<void> closeBoxes() async {
    await _userBox.close();
    await _smokingSessionBox.close();
    await _cravingBox.close();
    await _achievementBox.close();
    await _settingsBox.close();
  }
}
