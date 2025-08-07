import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String email;

  @HiveField(3)
  DateTime quitDate;

  @HiveField(4)
  int cigarettesPerDay;

  @HiveField(5)
  double costPerPack;

  @HiveField(6)
  int cigarettesPerPack;

  @HiveField(7)
  List<String> motivations;

  @HiveField(8)
  List<String> triggers;

  @HiveField(9)
  String profileImagePath;

  @HiveField(10)
  DateTime createdAt;

  @HiveField(11)
  DateTime updatedAt;

  @HiveField(12)
  bool isOnboarded;

  @HiveField(13)
  String timezone;

  @HiveField(14)
  Map<String, dynamic> preferences;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.quitDate,
    required this.cigarettesPerDay,
    required this.costPerPack,
    required this.cigarettesPerPack,
    required this.motivations,
    required this.triggers,
    this.profileImagePath = '',
    required this.createdAt,
    required this.updatedAt,
    this.isOnboarded = false,
    required this.timezone,
    this.preferences = const {},
  });

  // Calculate money saved since quit date
  double get moneySaved {
    final daysSinceQuit = DateTime.now().difference(quitDate).inDays;
    final packsPerDay = cigarettesPerDay / cigarettesPerPack;
    return daysSinceQuit * packsPerDay * costPerPack;
  }

  // Calculate cigarettes not smoked since quit date
  int get cigarettesNotSmoked {
    final daysSinceQuit = DateTime.now().difference(quitDate).inDays;
    return daysSinceQuit * cigarettesPerDay;
  }

  // Calculate time smoke-free
  Duration get smokeFreeTime {
    return DateTime.now().difference(quitDate);
  }

  // Calculate life time gained (rough estimate: 11 minutes per cigarette)
  Duration get lifeTimeGained {
    const minutesPerCigarette = 11;
    final totalMinutesGained = cigarettesNotSmoked * minutesPerCigarette;
    return Duration(minutes: totalMinutesGained);
  }

  // Get formatted smoke-free time
  String get formattedSmokeFreeTime {
    final duration = smokeFreeTime;
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;

    if (days > 0) {
      return '$days days, $hours hours, $minutes minutes';
    } else if (hours > 0) {
      return '$hours hours, $minutes minutes';
    } else {
      return '$minutes minutes';
    }
  }

  // Create a copy with updated fields
  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    DateTime? quitDate,
    int? cigarettesPerDay,
    double? costPerPack,
    int? cigarettesPerPack,
    List<String>? motivations,
    List<String>? triggers,
    String? profileImagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isOnboarded,
    String? timezone,
    Map<String, dynamic>? preferences,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      quitDate: quitDate ?? this.quitDate,
      cigarettesPerDay: cigarettesPerDay ?? this.cigarettesPerDay,
      costPerPack: costPerPack ?? this.costPerPack,
      cigarettesPerPack: cigarettesPerPack ?? this.cigarettesPerPack,
      motivations: motivations ?? this.motivations,
      triggers: triggers ?? this.triggers,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isOnboarded: isOnboarded ?? this.isOnboarded,
      timezone: timezone ?? this.timezone,
      preferences: preferences ?? this.preferences,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'quitDate': quitDate.toIso8601String(),
      'cigarettesPerDay': cigarettesPerDay,
      'costPerPack': costPerPack,
      'cigarettesPerPack': cigarettesPerPack,
      'motivations': motivations,
      'triggers': triggers,
      'profileImagePath': profileImagePath,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isOnboarded': isOnboarded,
      'timezone': timezone,
      'preferences': preferences,
    };
  }

  // Create from JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      quitDate: DateTime.parse(json['quitDate']),
      cigarettesPerDay: json['cigarettesPerDay'],
      costPerPack: json['costPerPack'].toDouble(),
      cigarettesPerPack: json['cigarettesPerPack'],
      motivations: List<String>.from(json['motivations']),
      triggers: List<String>.from(json['triggers']),
      profileImagePath: json['profileImagePath'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      isOnboarded: json['isOnboarded'] ?? false,
      timezone: json['timezone'],
      preferences: Map<String, dynamic>.from(json['preferences'] ?? {}),
    );
  }

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, email: $email, quitDate: $quitDate)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
