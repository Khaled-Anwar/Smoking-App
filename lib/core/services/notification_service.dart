import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../constants/app_constants.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    // Android initialization
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions for iOS
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await _notifications
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
    }

    // Request permissions for Android 13+
    if (defaultTargetPlatform == TargetPlatform.android) {
      await _notifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }
  }

  static void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
    // Handle notification tap - navigate to specific screen based on payload
  }

  // Show immediate notification
  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'smoking_cessation_channel',
      'Smoking Cessation Notifications',
      channelDescription: 'Notifications for smoking cessation support',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(id, title, body, details, payload: payload);
  }

  // Schedule daily motivational message
  static Future<void> scheduleDailyMotivation() async {
    await _notifications.zonedSchedule(
      AppConstants.dailyMotivationNotificationId,
      'Daily Motivation 💪',
      _getRandomMotivationalMessage(),
      _nextInstanceOfTime(AppConstants.motivationalMessageHour, 0),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_motivation_channel',
          'Daily Motivation',
          channelDescription: 'Daily motivational messages',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // Schedule daily check-in reminder
  static Future<void> scheduleDailyCheckIn() async {
    await _notifications.zonedSchedule(
      AppConstants.checkInReminderNotificationId,
      'Daily Check-in 📝',
      'How are you feeling today? Log your progress!',
      _nextInstanceOfTime(AppConstants.dailyCheckInHour, 0),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_checkin_channel',
          'Daily Check-in',
          channelDescription: 'Daily check-in reminders',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // Schedule craving reminder (for when user logs a craving)
  static Future<void> scheduleCravingReminder(int delayMinutes) async {
    final scheduledDate = tz.TZDateTime.now(tz.local)
        .add(Duration(minutes: delayMinutes));

    await _notifications.zonedSchedule(
      AppConstants.cravingReminderNotificationId,
      'Craving Check-in 🧘',
      'How are you feeling now? The craving should be passing.',
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'craving_reminder_channel',
          'Craving Reminders',
          channelDescription: 'Reminders to check in after cravings',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  // Show milestone achievement notification
  static Future<void> showMilestoneNotification({
    required String milestone,
    required String healthBenefit,
  }) async {
    await showNotification(
      id: AppConstants.milestoneNotificationId,
      title: '🎉 Milestone Achieved!',
      body: '$milestone - $healthBenefit',
      payload: 'milestone_$milestone',
    );
  }

  // Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  // Cancel specific notification
  static Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  // Helper method to get next instance of a specific time
  static tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  // Helper method to get random motivational message
  static String _getRandomMotivationalMessage() {
    final messages = AppConstants.motivationalMessages;
    final randomIndex = DateTime.now().millisecond % messages.length;
    return messages[randomIndex];
  }

  // Check if notifications are enabled
  static Future<bool> areNotificationsEnabled() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidImplementation = _notifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      return await androidImplementation?.areNotificationsEnabled() ?? false;
    }
    return true; // iOS handles this at system level
  }

  // Get pending notifications (for debugging)
  static Future<List<PendingNotificationRequest>>
      getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }
}
