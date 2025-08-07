import 'package:hive/hive.dart';

part 'craving_model.g.dart';

@HiveType(typeId: 2)
class CravingModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime timestamp;

  @HiveField(2)
  int intensity; // 1-10 scale

  @HiveField(3)
  List<String> triggers;

  @HiveField(4)
  String location;

  @HiveField(5)
  String emotionalState;

  @HiveField(6)
  List<String> copingStrategiesUsed;

  @HiveField(7)
  bool wasOvercome;

  @HiveField(8)
  Duration duration;

  @HiveField(9)
  String notes;

  @HiveField(10)
  int stressLevel; // 1-10 scale

  @HiveField(11)
  String socialContext;

  @HiveField(12)
  bool hadSupport;

  @HiveField(13)
  String supportType; // friend, family, app, etc.

  @HiveField(14)
  double latitude;

  @HiveField(15)
  double longitude;

  @HiveField(16)
  Map<String, dynamic> metadata;

  @HiveField(17)
  DateTime? resolvedAt;

  CravingModel({
    required this.id,
    required this.timestamp,
    required this.intensity,
    required this.triggers,
    required this.location,
    required this.emotionalState,
    this.copingStrategiesUsed = const [],
    this.wasOvercome = false,
    this.duration = Duration.zero,
    this.notes = '',
    this.stressLevel = 5,
    this.socialContext = 'alone',
    this.hadSupport = false,
    this.supportType = '',
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.metadata = const {},
    this.resolvedAt,
  });

  // Get intensity level description
  String get intensityDescription {
    switch (intensity) {
      case 1:
      case 2:
        return 'Very Low';
      case 3:
      case 4:
        return 'Low';
      case 5:
      case 6:
        return 'Moderate';
      case 7:
      case 8:
        return 'High';
      case 9:
      case 10:
        return 'Very High';
      default:
        return 'Unknown';
    }
  }

  // Get intensity color based on level
  String get intensityColor {
    if (intensity <= 3) return 'green';
    if (intensity <= 6) return 'orange';
    return 'red';
  }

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

  // Check if craving was today
  bool get isToday {
    final now = DateTime.now();
    return timestamp.year == now.year &&
           timestamp.month == now.month &&
           timestamp.day == now.day;
  }

  // Check if craving was this week
  bool get isThisWeek {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeekMidnight = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    return timestamp.isAfter(startOfWeekMidnight);
  }

  // Check if craving is currently active
  bool get isActive {
    return !wasOvercome && resolvedAt == null;
  }

  // Get formatted duration
  String get formattedDuration {
    if (duration == Duration.zero) return 'Not recorded';
    
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    
    if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }

  // Get success rate for coping strategies
  double get copingSuccessRate {
    if (copingStrategiesUsed.isEmpty) return 0.0;
    return wasOvercome ? 1.0 : 0.0;
  }

  // Mark craving as overcome
  void markAsOvercome({
    required List<String> strategiesUsed,
    String? notes,
    Duration? actualDuration,
  }) {
    wasOvercome = true;
    resolvedAt = DateTime.now();
    copingStrategiesUsed = strategiesUsed;
    if (notes != null) this.notes = notes;
    if (actualDuration != null) duration = actualDuration;
  }

  // Create a copy with updated fields
  CravingModel copyWith({
    String? id,
    DateTime? timestamp,
    int? intensity,
    List<String>? triggers,
    String? location,
    String? emotionalState,
    List<String>? copingStrategiesUsed,
    bool? wasOvercome,
    Duration? duration,
    String? notes,
    int? stressLevel,
    String? socialContext,
    bool? hadSupport,
    String? supportType,
    double? latitude,
    double? longitude,
    Map<String, dynamic>? metadata,
    DateTime? resolvedAt,
  }) {
    return CravingModel(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      intensity: intensity ?? this.intensity,
      triggers: triggers ?? this.triggers,
      location: location ?? this.location,
      emotionalState: emotionalState ?? this.emotionalState,
      copingStrategiesUsed: copingStrategiesUsed ?? this.copingStrategiesUsed,
      wasOvercome: wasOvercome ?? this.wasOvercome,
      duration: duration ?? this.duration,
      notes: notes ?? this.notes,
      stressLevel: stressLevel ?? this.stressLevel,
      socialContext: socialContext ?? this.socialContext,
      hadSupport: hadSupport ?? this.hadSupport,
      supportType: supportType ?? this.supportType,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      metadata: metadata ?? this.metadata,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'intensity': intensity,
      'triggers': triggers,
      'location': location,
      'emotionalState': emotionalState,
      'copingStrategiesUsed': copingStrategiesUsed,
      'wasOvercome': wasOvercome,
      'duration': duration.inSeconds,
      'notes': notes,
      'stressLevel': stressLevel,
      'socialContext': socialContext,
      'hadSupport': hadSupport,
      'supportType': supportType,
      'latitude': latitude,
      'longitude': longitude,
      'metadata': metadata,
      'resolvedAt': resolvedAt?.toIso8601String(),
    };
  }

  // Create from JSON
  factory CravingModel.fromJson(Map<String, dynamic> json) {
    return CravingModel(
      id: json['id'],
      timestamp: DateTime.parse(json['timestamp']),
      intensity: json['intensity'],
      triggers: List<String>.from(json['triggers']),
      location: json['location'],
      emotionalState: json['emotionalState'],
      copingStrategiesUsed: List<String>.from(json['copingStrategiesUsed'] ?? []),
      wasOvercome: json['wasOvercome'] ?? false,
      duration: Duration(seconds: json['duration'] ?? 0),
      notes: json['notes'] ?? '',
      stressLevel: json['stressLevel'] ?? 5,
      socialContext: json['socialContext'] ?? 'alone',
      hadSupport: json['hadSupport'] ?? false,
      supportType: json['supportType'] ?? '',
      latitude: json['latitude']?.toDouble() ?? 0.0,
      longitude: json['longitude']?.toDouble() ?? 0.0,
      metadata: Map<String, dynamic>.from(json['metadata'] ?? {}),
      resolvedAt: json['resolvedAt'] != null ? DateTime.parse(json['resolvedAt']) : null,
    );
  }

  @override
  String toString() {
    return 'CravingModel(id: $id, timestamp: $timestamp, intensity: $intensity, wasOvercome: $wasOvercome)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CravingModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
