import 'package:hive/hive.dart';

part 'achievement_model.g.dart';

@HiveType(typeId: 3)
class AchievementModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  String iconPath;

  @HiveField(4)
  String category; // time_based, craving_based, milestone, health, financial

  @HiveField(5)
  bool isUnlocked;

  @HiveField(6)
  DateTime? unlockedAt;

  @HiveField(7)
  int requiredValue; // hours smoke-free, cravings overcome, etc.

  @HiveField(8)
  String unit; // hours, days, cravings, dollars, etc.

  @HiveField(9)
  int points; // gamification points

  @HiveField(10)
  String badgeColor; // bronze, silver, gold, platinum

  @HiveField(11)
  int sortOrder;

  @HiveField(12)
  bool isHidden; // hidden until unlocked

  @HiveField(13)
  Map<String, dynamic> metadata;

  AchievementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.iconPath,
    required this.category,
    this.isUnlocked = false,
    this.unlockedAt,
    required this.requiredValue,
    required this.unit,
    this.points = 10,
    this.badgeColor = 'bronze',
    this.sortOrder = 0,
    this.isHidden = false,
    this.metadata = const {},
  });

  // Get formatted unlock date
  String get formattedUnlockDate {
    if (unlockedAt == null) return 'Not unlocked';
    return '${unlockedAt!.day}/${unlockedAt!.month}/${unlockedAt!.year}';
  }

  // Get achievement rarity based on points
  String get rarity {
    if (points >= 100) return 'Legendary';
    if (points >= 50) return 'Epic';
    if (points >= 25) return 'Rare';
    if (points >= 10) return 'Common';
    return 'Basic';
  }

  // Get badge emoji based on color
  String get badgeEmoji {
    switch (badgeColor.toLowerCase()) {
      case 'bronze':
        return '🥉';
      case 'silver':
        return '🥈';
      case 'gold':
        return '🥇';
      case 'platinum':
        return '💎';
      default:
        return '🏆';
    }
  }

  // Get category emoji
  String get categoryEmoji {
    switch (category.toLowerCase()) {
      case 'time_based':
        return '⏰';
      case 'craving_based':
        return '🧘';
      case 'milestone':
        return '🎯';
      case 'health':
        return '❤️';
      case 'financial':
        return '💰';
      default:
        return '🏆';
    }
  }

  // Get progress description
  String get progressDescription {
    return '$requiredValue $unit';
  }

  // Check if achievement should be visible
  bool get shouldBeVisible {
    return !isHidden || isUnlocked;
  }

  // Get time since unlocked
  Duration? get timeSinceUnlocked {
    if (unlockedAt == null) return null;
    return DateTime.now().difference(unlockedAt!);
  }

  // Check if recently unlocked (within last 24 hours)
  bool get isRecentlyUnlocked {
    final timeSince = timeSinceUnlocked;
    if (timeSince == null) return false;
    return timeSince.inHours <= 24;
  }

  // Create a copy with updated fields
  AchievementModel copyWith({
    String? id,
    String? title,
    String? description,
    String? iconPath,
    String? category,
    bool? isUnlocked,
    DateTime? unlockedAt,
    int? requiredValue,
    String? unit,
    int? points,
    String? badgeColor,
    int? sortOrder,
    bool? isHidden,
    Map<String, dynamic>? metadata,
  }) {
    return AchievementModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      iconPath: iconPath ?? this.iconPath,
      category: category ?? this.category,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      requiredValue: requiredValue ?? this.requiredValue,
      unit: unit ?? this.unit,
      points: points ?? this.points,
      badgeColor: badgeColor ?? this.badgeColor,
      sortOrder: sortOrder ?? this.sortOrder,
      isHidden: isHidden ?? this.isHidden,
      metadata: metadata ?? this.metadata,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'iconPath': iconPath,
      'category': category,
      'isUnlocked': isUnlocked,
      'unlockedAt': unlockedAt?.toIso8601String(),
      'requiredValue': requiredValue,
      'unit': unit,
      'points': points,
      'badgeColor': badgeColor,
      'sortOrder': sortOrder,
      'isHidden': isHidden,
      'metadata': metadata,
    };
  }

  // Create from JSON
  factory AchievementModel.fromJson(Map<String, dynamic> json) {
    return AchievementModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      iconPath: json['iconPath'],
      category: json['category'],
      isUnlocked: json['isUnlocked'] ?? false,
      unlockedAt: json['unlockedAt'] != null ? DateTime.parse(json['unlockedAt']) : null,
      requiredValue: json['requiredValue'],
      unit: json['unit'],
      points: json['points'] ?? 10,
      badgeColor: json['badgeColor'] ?? 'bronze',
      sortOrder: json['sortOrder'] ?? 0,
      isHidden: json['isHidden'] ?? false,
      metadata: Map<String, dynamic>.from(json['metadata'] ?? {}),
    );
  }

  @override
  String toString() {
    return 'AchievementModel(id: $id, title: $title, isUnlocked: $isUnlocked)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AchievementModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  // Static method to create default achievements
  static List<AchievementModel> getDefaultAchievements() {
    return [
      // Time-based achievements
      AchievementModel(
        id: 'smoke_free_1_hour',
        title: 'First Hour',
        description: 'Smoke-free for 1 hour',
        iconPath: 'assets/icons/clock_1h.png',
        category: 'time_based',
        requiredValue: 1,
        unit: 'hours',
        points: 10,
        badgeColor: 'bronze',
        sortOrder: 1,
      ),
      AchievementModel(
        id: 'smoke_free_24_hours',
        title: 'One Day Strong',
        description: 'Smoke-free for 24 hours',
        iconPath: 'assets/icons/calendar_1d.png',
        category: 'time_based',
        requiredValue: 24,
        unit: 'hours',
        points: 25,
        badgeColor: 'silver',
        sortOrder: 2,
      ),
      AchievementModel(
        id: 'smoke_free_1_week',
        title: 'Week Warrior',
        description: 'Smoke-free for 1 week',
        iconPath: 'assets/icons/calendar_1w.png',
        category: 'time_based',
        requiredValue: 168,
        unit: 'hours',
        points: 50,
        badgeColor: 'gold',
        sortOrder: 3,
      ),
      AchievementModel(
        id: 'smoke_free_1_month',
        title: 'Monthly Master',
        description: 'Smoke-free for 1 month',
        iconPath: 'assets/icons/calendar_1m.png',
        category: 'time_based',
        requiredValue: 720,
        unit: 'hours',
        points: 100,
        badgeColor: 'platinum',
        sortOrder: 4,
      ),

      // Craving-based achievements
      AchievementModel(
        id: 'overcome_first_craving',
        title: 'Craving Crusher',
        description: 'Overcome your first craving',
        iconPath: 'assets/icons/shield.png',
        category: 'craving_based',
        requiredValue: 1,
        unit: 'cravings',
        points: 15,
        badgeColor: 'bronze',
        sortOrder: 5,
      ),
      AchievementModel(
        id: 'overcome_10_cravings',
        title: 'Willpower Warrior',
        description: 'Overcome 10 cravings',
        iconPath: 'assets/icons/sword.png',
        category: 'craving_based',
        requiredValue: 10,
        unit: 'cravings',
        points: 30,
        badgeColor: 'silver',
        sortOrder: 6,
      ),

      // Financial achievements
      AchievementModel(
        id: 'saved_first_dollar',
        title: 'Money Saver',
        description: 'Saved your first dollar',
        iconPath: 'assets/icons/piggy_bank.png',
        category: 'financial',
        requiredValue: 1,
        unit: 'dollars',
        points: 10,
        badgeColor: 'bronze',
        sortOrder: 7,
      ),
      AchievementModel(
        id: 'saved_100_dollars',
        title: 'Financial Freedom',
        description: 'Saved \$100 by not smoking',
        iconPath: 'assets/icons/money_bag.png',
        category: 'financial',
        requiredValue: 100,
        unit: 'dollars',
        points: 75,
        badgeColor: 'gold',
        sortOrder: 8,
      ),

      // Health achievements
      AchievementModel(
        id: 'improved_circulation',
        title: 'Better Circulation',
        description: 'Your circulation has improved',
        iconPath: 'assets/icons/heart.png',
        category: 'health',
        requiredValue: 12,
        unit: 'hours',
        points: 20,
        badgeColor: 'silver',
        sortOrder: 9,
      ),
      AchievementModel(
        id: 'improved_lung_function',
        title: 'Breathing Better',
        description: 'Your lung function has improved',
        iconPath: 'assets/icons/lungs.png',
        category: 'health',
        requiredValue: 72,
        unit: 'hours',
        points: 40,
        badgeColor: 'gold',
        sortOrder: 10,
      ),
    ];
  }
}
