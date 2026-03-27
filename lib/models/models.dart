// lib/models/user_model.dart
class UserModel {
  final int? id;
  final String name;
  final String email;
  final String passwordHash;
  final int age;
  final double weight; // kg
  final String activityLevel; // sedentario, moderado, activo, muy_activo
  final int dailyGoalMl;
  final DateTime createdAt;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.age,
    required this.weight,
    required this.activityLevel,
    required this.dailyGoalMl,
    required this.createdAt,
  });

  // Calcular meta diaria automáticamente según peso y actividad
  static int calculateDailyGoal(double weightKg, String activityLevel) {
    double base = weightKg * 35; // ml por kg
    switch (activityLevel) {
      case 'moderado':
        base *= 1.1;
        break;
      case 'activo':
        base *= 1.2;
        break;
      case 'muy_activo':
        base *= 1.35;
        break;
    }
    return base.round();
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'password_hash': passwordHash,
        'age': age,
        'weight': weight,
        'activity_level': activityLevel,
        'daily_goal_ml': dailyGoalMl,
        'created_at': createdAt.toIso8601String(),
      };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        id: map['id'],
        name: map['name'],
        email: map['email'],
        passwordHash: map['password_hash'],
        age: map['age'],
        weight: map['weight'],
        activityLevel: map['activity_level'],
        dailyGoalMl: map['daily_goal_ml'],
        createdAt: DateTime.parse(map['created_at']),
      );

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? passwordHash,
    int? age,
    double? weight,
    String? activityLevel,
    int? dailyGoalMl,
    DateTime? createdAt,
  }) =>
      UserModel(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        passwordHash: passwordHash ?? this.passwordHash,
        age: age ?? this.age,
        weight: weight ?? this.weight,
        activityLevel: activityLevel ?? this.activityLevel,
        dailyGoalMl: dailyGoalMl ?? this.dailyGoalMl,
        createdAt: createdAt ?? this.createdAt,
      );
}

// ─────────────────────────────────────────────

class HydrationLog {
  final int? id;
  final int userId;
  final int amountMl;
  final DateTime timestamp;
  final String source; // manual, bluetooth, reminder

  HydrationLog({
    this.id,
    required this.userId,
    required this.amountMl,
    required this.timestamp,
    this.source = 'manual',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'amount_ml': amountMl,
        'timestamp': timestamp.toIso8601String(),
        'source': source,
      };

  factory HydrationLog.fromMap(Map<String, dynamic> map) => HydrationLog(
        id: map['id'],
        userId: map['user_id'],
        amountMl: map['amount_ml'],
        timestamp: DateTime.parse(map['timestamp']),
        source: map['source'] ?? 'manual',
      );
}

// ─────────────────────────────────────────────

class EcoPoint {
  final int? id;
  final String name;
  final String address;
  final double lat;
  final double lng;
  final String type; // parque, gym, municipalidad, tienda
  final bool verified;

  EcoPoint({
    this.id,
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    this.type = 'parque',
    this.verified = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'address': address,
        'lat': lat,
        'lng': lng,
        'type': type,
        'verified': verified ? 1 : 0,
      };

  factory EcoPoint.fromMap(Map<String, dynamic> map) => EcoPoint(
        id: map['id'],
        name: map['name'],
        address: map['address'],
        lat: map['lat'],
        lng: map['lng'],
        type: map['type'] ?? 'parque',
        verified: map['verified'] == 1,
      );
}

// ─────────────────────────────────────────────

class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon; // emoji
  final AchievementType type;
  final int targetValue;
  bool isUnlocked;
  int currentProgress;
  DateTime? unlockedAt;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.type,
    required this.targetValue,
    this.isUnlocked = false,
    this.currentProgress = 0,
    this.unlockedAt,
  });

  double get progressPercent =>
      (currentProgress / targetValue).clamp(0.0, 1.0);

  static List<Achievement> defaultAchievements() => [
        Achievement(
          id: 'first_drop',
          title: 'Primera gota',
          description: 'Registra tu primer vaso de agua',
          icon: '💧',
          type: AchievementType.totalLogs,
          targetValue: 1,
        ),
        Achievement(
          id: 'daily_goal_1',
          title: 'Meta cumplida',
          description: 'Completa tu meta diaria por primera vez',
          icon: '🎯',
          type: AchievementType.dailyGoalStreak,
          targetValue: 1,
        ),
        Achievement(
          id: 'streak_7',
          title: 'Semana eco',
          description: '7 días consecutivos cumpliendo tu meta',
          icon: '🌿',
          type: AchievementType.dailyGoalStreak,
          targetValue: 7,
        ),
        Achievement(
          id: 'streak_30',
          title: 'Mes verde',
          description: '30 días consecutivos hidratado',
          icon: '🌱',
          type: AchievementType.dailyGoalStreak,
          targetValue: 30,
        ),
        Achievement(
          id: 'bottles_saved_10',
          title: 'Eco guerrero',
          description: 'Ahorraste 10 botellas plásticas',
          icon: '♻️',
          type: AchievementType.bottlesSaved,
          targetValue: 10,
        ),
        Achievement(
          id: 'bottles_saved_100',
          title: 'Héroe del planeta',
          description: 'Ahorraste 100 botellas plásticas',
          icon: '🌍',
          type: AchievementType.bottlesSaved,
          targetValue: 100,
        ),
        Achievement(
          id: 'total_liters_50',
          title: 'Gota de océano',
          description: 'Bebiste 50 litros en total',
          icon: '🌊',
          type: AchievementType.totalLiters,
          targetValue: 50000, // en ml
        ),
      ];
}

enum AchievementType {
  totalLogs,
  dailyGoalStreak,
  bottlesSaved,
  totalLiters,
}