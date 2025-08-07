import 'package:hive/hive.dart';

part 'smoking_session_model.g.dart';

@HiveType(typeId: 1)
class SmokingSessionModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime timestamp;

  @HiveField(2)
  String location;

  @HiveField(3)
  List<String> triggers;

  @HiveField(4)
  int moodBefore; // 1-10 scale

  @HiveField(5)
  int moodAfter; // 1-10 scale

  @HiveField(6)
  String notes;

  @HiveField(7)
  int cigarettesSmoked;

  @HiveField(8)
  Duration duration;

  @HiveField(9)
  bool wasPlanned;

  @HiveField(10)
  String socialContext; // alone, with_friends, with_family, etc.

  @HiveField(11)
  String emotionalState;

  @HiveField(12)
  double latitude;

  @HiveField(13)
  double longitude;

  @HiveField(14)
  Map<String, dynamic> metadata;

  SmokingSessionModel({
    required this.id,
    required this.timestamp,
    required this.location,
    required this.triggers,
    required this.moodBefore,
    required this.moodAfter,
    this.notes = '',
    this.cigarettesSmoked = 1,
    required this.duration,
    this.wasPlanned = false,
    this.socialContext = 'alone',
    this.emotionalState = 'neutral',
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.metadata = const {},
  });

  // Get formatted timestamp
  String get formattedTimestamp {
    return '${timestamp.day}/${timestamp.month}/${timestamp.year} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
  }

  // Get time of day category
  String get timeOfDay {
    final hour = timestamp.hour;
    if (hour >= 5 && hour < 12) return 'Morning';
    if (hour >= 12 && hour < 17) return 'Afternoon';
    if (hour >= 17 && hour < 21) return 'Evening';
    return 'Night';
  }

  // Get day of week
  String get dayOfWeek {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[timestamp.weekday - 1];
  }

  // Check if session was today
  bool get isToday {
    final now = DateTime.now();
    return timestamp.year == now.year &&
           timestamp.month == now.month &&
           timestamp.day == now.day;
  }

  // Check if session was this week
  bool get isThisWeek {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeekMidnight = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    return timestamp.isAfter(startOfWeekMidnight);
  }

  // Get mood change
  int get moodChange => moodAfter - moodBefore;

  // Get mood change description
  String get moodChangeDescription {
    final change = moodChange;
    if (change > 2) return 'Much better';
    if (change > 0) return 'Better';
    if (change == 0) return 'No change';
    if (change > -3) return 'Worse';
    return 'Much worse';
  }

  // Create a copy with updated fields
  SmokingSessionModel copyWith({
    String? id,
    DateTime? timestamp,
    String? location,
    List<String>? triggers,
    int? moodBefore,
    int? moodAfter,
    String? notes,
    int? cigarettesSmoked,
    Duration? duration,
    bool? wasPlanned,
    String? socialContext,
    String? emotionalState,
    double? latitude,
    double? longitude,
    Map<String, dynamic>? metadata,
  }) {
    return SmokingSessionModel(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      location: location ?? this.location,
      triggers: triggers ?? this.triggers,
      moodBefore: moodBefore ?? this.moodBefore,
      moodAfter: moodAfter ?? this.moodAfter,
      notes: notes ?? this.notes,
      cigarettesSmoked: cigarettesSmoked ?? this.cigarettesSmoked,
      duration: duration ?? this.duration,
      wasPlanned: wasPlanned ?? this.wasPlanned,
      socialContext: socialContext ?? this.socialContext,
      emotionalState: emotionalState ?? this.emotionalState,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      metadata: metadata ?? this.metadata,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'location': location,
      'triggers': triggers,
      'moodBefore': moodBefore,
      'moodAfter': moodAfter,
      'notes': notes,
      'cigarettesSmoked': cigarettesSmoked,
      'duration': duration.inMinutes,
      'wasPlanned': wasPlanned,
      'socialContext': socialContext,
      'emotionalState': emotionalState,
      'latitude': latitude,
      'longitude': longitude,
      'metadata': metadata,
    };
  }

  // Create from JSON
  factory SmokingSessionModel.fromJson(Map<String, dynamic> json) {
    return SmokingSessionModel(
      id: json['id'],
      timestamp: DateTime.parse(json['timestamp']),
      location: json['location'],
      triggers: List<String>.from(json['triggers']),
      moodBefore: json['moodBefore'],
      moodAfter: json['moodAfter'],
      notes: json['notes'] ?? '',
      cigarettesSmoked: json['cigarettesSmoked'] ?? 1,
      duration: Duration(minutes: json['duration']),
      wasPlanned: json['wasPlanned'] ?? false,
      socialContext: json['socialContext'] ?? 'alone',
      emotionalState: json['emotionalState'] ?? 'neutral',
      latitude: json['latitude']?.toDouble() ?? 0.0,
      longitude: json['longitude']?.toDouble() ?? 0.0,
      metadata: Map<String, dynamic>.from(json['metadata'] ?? {}),
    );
  }

  @override
  String toString() {
    return 'SmokingSessionModel(id: $id, timestamp: $timestamp, location: $location)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SmokingSessionModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
