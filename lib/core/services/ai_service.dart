import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../constants/app_constants.dart';

class AIService {
  static const String _baseUrl = AppConstants.openAiBaseUrl;
  static const String _apiKey = AppConstants.openAiApiKey;
  
  static final Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $_apiKey',
  };

  // Chat conversation history
  static final List<Map<String, String>> _conversationHistory = [
    {
      'role': 'system',
      'content': AppConstants.aiChatSystemPrompt,
    }
  ];

  // Send message to AI and get response
  static Future<String> sendMessage(String userMessage) async {
    try {
      // Add user message to conversation history
      _conversationHistory.add({
        'role': 'user',
        'content': userMessage,
      });

      // Prepare request body
      final requestBody = {
        'model': 'gpt-3.5-turbo',
        'messages': _conversationHistory,
        'max_tokens': 500,
        'temperature': 0.7,
        'presence_penalty': 0.1,
        'frequency_penalty': 0.1,
      };

      // Make API request
      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: _headers,
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final aiResponse = data['choices'][0]['message']['content'] as String;
        
        // Add AI response to conversation history
        _conversationHistory.add({
          'role': 'assistant',
          'content': aiResponse,
        });

        // Keep conversation history manageable (last 20 messages)
        if (_conversationHistory.length > 21) { // 1 system + 20 messages
          _conversationHistory.removeRange(1, _conversationHistory.length - 20);
        }

        return aiResponse.trim();
      } else {
        debugPrint('AI API Error: ${response.statusCode} - ${response.body}');
        return _getFallbackResponse(userMessage);
      }
    } catch (e) {
      debugPrint('AI Service Error: $e');
      return _getFallbackResponse(userMessage);
    }
  }

  // Get personalized craving support message
  static Future<String> getCravingSupport({
    required int intensity,
    required List<String> triggers,
    required String emotionalState,
  }) async {
    final message = '''
I'm experiencing a craving right now. Here are the details:
- Intensity: $intensity/10
- Triggers: ${triggers.join(', ')}
- Emotional state: $emotionalState

Can you help me with specific strategies to overcome this craving?
''';

    return await sendMessage(message);
  }

  // Get motivational message based on progress
  static Future<String> getMotivationalMessage({
    required Duration smokeFreeTime,
    required double moneySaved,
    required int cravingsOvercome,
  }) async {
    final days = smokeFreeTime.inDays;
    final hours = smokeFreeTime.inHours % 24;
    
    final message = '''
I'd like some motivation! Here's my progress:
- Smoke-free for: $days days and $hours hours
- Money saved: \$${moneySaved.toStringAsFixed(2)}
- Cravings overcome: $cravingsOvercome

Can you give me an encouraging message about my progress?
''';

    return await sendMessage(message);
  }

  // Get advice for handling specific triggers
  static Future<String> getTriggerAdvice(List<String> triggers) async {
    final message = '''
I keep getting triggered to smoke by these situations:
${triggers.map((trigger) => '- $trigger').join('\n')}

Can you give me specific strategies to handle these triggers?
''';

    return await sendMessage(message);
  }

  // Get health information
  static Future<String> getHealthInfo(Duration smokeFreeTime) async {
    final hours = smokeFreeTime.inHours;
    
    final message = '''
I've been smoke-free for $hours hours. Can you tell me about the health benefits I'm experiencing or will experience soon?
''';

    return await sendMessage(message);
  }

  // Clear conversation history (start fresh)
  static void clearConversation() {
    _conversationHistory.clear();
    _conversationHistory.add({
      'role': 'system',
      'content': AppConstants.aiChatSystemPrompt,
    });
  }

  // Get conversation history for display
  static List<Map<String, String>> getConversationHistory() {
    return _conversationHistory.where((msg) => msg['role'] != 'system').toList();
  }

  // Fallback responses when AI is unavailable
  static String _getFallbackResponse(String userMessage) {
    final lowerMessage = userMessage.toLowerCase();
    
    if (lowerMessage.contains('craving') || lowerMessage.contains('urge')) {
      return _getCravingFallbackResponse();
    } else if (lowerMessage.contains('motivation') || lowerMessage.contains('encourage')) {
      return _getMotivationFallbackResponse();
    } else if (lowerMessage.contains('trigger')) {
      return _getTriggerFallbackResponse();
    } else if (lowerMessage.contains('health') || lowerMessage.contains('benefit')) {
      return _getHealthFallbackResponse();
    } else {
      return _getGeneralFallbackResponse();
    }
  }

  static String _getCravingFallbackResponse() {
    final responses = [
      "Remember, cravings are temporary and will pass. Try taking 10 deep breaths or going for a short walk.",
      "You're stronger than this craving! Try drinking a glass of water or calling a supportive friend.",
      "This feeling will pass in just a few minutes. Practice the 4-7-8 breathing technique: breathe in for 4, hold for 7, exhale for 8.",
      "Cravings are like waves - they build up, peak, and then crash down. You can ride this one out!",
    ];
    return responses[DateTime.now().millisecond % responses.length];
  }

  static String _getMotivationFallbackResponse() {
    final responses = [
      "You're doing amazing! Every moment smoke-free is a victory worth celebrating. 🎉",
      "Your body is healing and getting stronger every day. Keep up the fantastic work! 💪",
      "Think about all the positive changes you're making - for your health, your wallet, and your future!",
      "You've already proven you have the strength to quit. Now you're proving you have the strength to stay quit!",
    ];
    return responses[DateTime.now().millisecond % responses.length];
  }

  static String _getTriggerFallbackResponse() {
    return "Identifying your triggers is a huge step! Try to avoid or modify these situations when possible, and have a plan ready for when you can't avoid them. Consider replacing the smoking habit with a healthier alternative.";
  }

  static String _getHealthFallbackResponse() {
    return "Your body starts healing immediately after quitting! Within hours, your heart rate and blood pressure drop. Within days, your sense of taste and smell improve. Keep going - the benefits only get better with time!";
  }

  static String _getGeneralFallbackResponse() {
    return "I'm here to support you on your smoke-free journey! Feel free to ask me about cravings, triggers, health benefits, or anything else related to quitting smoking. You've got this! 💪";
  }

  // Analyze user's smoking patterns and provide insights
  static String analyzeSmokingPatterns({
    required List<String> commonTriggers,
    required Map<String, int> timePatterns,
    required double averageCravingIntensity,
  }) {
    final insights = <String>[];
    
    // Analyze triggers
    if (commonTriggers.isNotEmpty) {
      insights.add("Your most common triggers are: ${commonTriggers.take(3).join(', ')}.");
    }
    
    // Analyze time patterns
    if (timePatterns.isNotEmpty) {
      final peakTime = timePatterns.entries.reduce((a, b) => a.value > b.value ? a : b).key;
      insights.add("You tend to have more cravings during $peakTime.");
    }
    
    // Analyze intensity
    if (averageCravingIntensity > 7) {
      insights.add("Your cravings tend to be quite intense. Consider having stronger coping strategies ready.");
    } else if (averageCravingIntensity < 4) {
      insights.add("Your cravings are generally mild, which is great! You're building strong resistance.");
    }
    
    if (insights.isEmpty) {
      return "Keep tracking your patterns - I'll provide more insights as you log more data!";
    }
    
    return insights.join(' ') + " Use this information to better prepare for challenging moments.";
  }

  // Generate personalized quit plan
  static List<String> generateQuitPlan({
    required List<String> userTriggers,
    required List<String> userMotivations,
    required int cigarettesPerDay,
  }) {
    final plan = <String>[];
    
    plan.add("🎯 Your Personalized Quit Plan");
    plan.add("");
    
    // Motivation reminders
    if (userMotivations.isNotEmpty) {
      plan.add("💪 Remember Why You're Quitting:");
      for (final motivation in userMotivations.take(3)) {
        plan.add("• $motivation");
      }
      plan.add("");
    }
    
    // Trigger management
    if (userTriggers.isNotEmpty) {
      plan.add("🚫 Manage Your Triggers:");
      for (final trigger in userTriggers.take(3)) {
        plan.add("• When facing '$trigger', try: ${_getTriggerStrategy(trigger)}");
      }
      plan.add("");
    }
    
    // Daily strategies
    plan.add("📅 Daily Strategies:");
    plan.add("• Start each day by reviewing your motivations");
    plan.add("• Use the app to log any cravings immediately");
    plan.add("• Practice deep breathing exercises 3 times daily");
    plan.add("• Reward yourself for each smoke-free day");
    plan.add("");
    
    // Emergency plan
    plan.add("🆘 Emergency Craving Plan:");
    plan.add("• Take 10 deep breaths");
    plan.add("• Drink a glass of water");
    plan.add("• Use the AI chat for immediate support");
    plan.add("• Call your support person");
    plan.add("• Remember: cravings pass in 3-5 minutes");
    
    return plan;
  }

  static String _getTriggerStrategy(String trigger) {
    final strategies = {
      'stress': 'practice deep breathing or meditation',
      'alcohol': 'avoid drinking situations or have a non-alcoholic alternative ready',
      'coffee': 'switch to tea or take your coffee in a different location',
      'driving': 'keep your hands busy with a stress ball or toothpick',
      'after meals': 'brush your teeth immediately or go for a short walk',
      'social situations': 'let friends know you\'ve quit and ask for their support',
      'boredom': 'have a list of quick activities ready (puzzles, games, calls)',
      'work breaks': 'take breaks in non-smoking areas and do stretches instead',
    };
    
    for (final entry in strategies.entries) {
      if (trigger.toLowerCase().contains(entry.key)) {
        return entry.value;
      }
    }
    
    return 'find a healthy replacement activity';
  }
}
