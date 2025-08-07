class AppConstants {
  // App Information
  static const String appName = 'QuitSmart AI';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'AI-Powered Smoking Cessation Assistant';
  
  // API Configuration
  static const String openAiApiKey = 'sk-PtGuIXewvK6vUcfuS_ThSg';
  static const String openAiBaseUrl = 'https://api.openai.com/v1';
  
  // Hive Box Names
  static const String userBoxName = 'user_box';
  static const String smokingSessionBoxName = 'smoking_session_box';
  static const String cravingBoxName = 'craving_box';
  static const String achievementBoxName = 'achievement_box';
  static const String settingsBoxName = 'settings_box';
  
  // Notification IDs
  static const int dailyMotivationNotificationId = 1;
  static const int cravingReminderNotificationId = 2;
  static const int milestoneNotificationId = 3;
  static const int checkInReminderNotificationId = 4;
  
  // Time Constants
  static const int defaultCravingDurationMinutes = 3;
  static const int dailyCheckInHour = 20; // 8 PM
  static const int motivationalMessageHour = 9; // 9 AM
  
  // Craving Intensity Levels
  static const int cravingIntensityLow = 1;
  static const int cravingIntensityMedium = 5;
  static const int cravingIntensityHigh = 10;
  
  // Achievement Milestones (in hours)
  static const List<int> smokeFreeHourMilestones = [
    1, 6, 12, 24, 48, 72, 168, 336, 720, 2160, 4320, 8760
  ];
  
  // Health Benefits Timeline (in hours)
  static const Map<int, String> healthBenefitsTimeline = {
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
  
  // Motivational Messages
  static const List<String> motivationalMessages = [
    "Every moment smoke-free is a victory! 🎉",
    "You're stronger than your cravings! 💪",
    "Your lungs are thanking you right now! 🫁",
    "Think of all the money you're saving! 💰",
    "You're setting a great example for others! ⭐",
    "Your sense of taste and smell are improving! 👃",
    "You're reducing your risk of heart disease! ❤️",
    "Every day smoke-free adds time to your life! ⏰",
    "You're breaking free from addiction! 🔓",
    "Your family and friends are proud of you! 👨‍👩‍👧‍👦",
  ];
  
  // Craving Coping Strategies
  static const List<String> cravingCopingStrategies = [
    "Take 10 deep breaths slowly",
    "Drink a glass of water",
    "Go for a 5-minute walk",
    "Call a supportive friend",
    "Practice the 4-7-8 breathing technique",
    "Chew sugar-free gum",
    "Do 10 jumping jacks",
    "Listen to your favorite song",
    "Write in your journal",
    "Practice mindfulness meditation",
    "Brush your teeth",
    "Take a cold shower",
    "Do a quick workout",
    "Play a mobile game",
    "Read motivational quotes",
  ];
  
  // Default User Settings
  static const Map<String, dynamic> defaultSettings = {
    'notificationsEnabled': true,
    'dailyCheckInEnabled': true,
    'cravingRemindersEnabled': true,
    'motivationalMessagesEnabled': true,
    'soundEnabled': true,
    'vibrationEnabled': true,
    'darkModeEnabled': false,
    'aiChatEnabled': true,
    'dataBackupEnabled': true,
  };
  
  // AI Chat Configuration
  static const String aiChatSystemPrompt = '''
You are QuitSmart AI, a compassionate and knowledgeable smoking cessation counselor. 
Your role is to provide supportive, evidence-based guidance to help users quit smoking.

Key principles:
- Be empathetic and non-judgmental
- Provide practical, actionable advice
- Use motivational interviewing techniques
- Focus on the user's strengths and progress
- Offer specific coping strategies for cravings
- Celebrate milestones and achievements
- Provide health education when relevant
- Be concise but thorough in responses
- Always maintain a positive, encouraging tone

Remember: You're here to support their journey to becoming smoke-free.
''';
  
  // Error Messages
  static const String networkErrorMessage = 'Please check your internet connection and try again.';
  static const String genericErrorMessage = 'Something went wrong. Please try again.';
  static const String dataLoadErrorMessage = 'Unable to load data. Please restart the app.';
  
  // Success Messages
  static const String dataSavedMessage = 'Data saved successfully!';
  static const String settingsUpdatedMessage = 'Settings updated successfully!';
  static const String achievementUnlockedMessage = 'Achievement unlocked! 🏆';
}
