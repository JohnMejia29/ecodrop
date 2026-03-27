import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

// ══════════════════════════════════════════════
// AUTH PROVIDER
// ══════════════════════════════════════════════
class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _loading = false;
  String? _error;

  UserModel? get user => _user;
  bool get loading => _loading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;

  Future<void> tryAutoLogin() async {
    _loading = true;
    notifyListeners();
    _user = await AuthService.getCurrentUser();
    _loading = false;
    notifyListeners();
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required int age,
    required double weight,
    required String activityLevel,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    final result = await AuthService.register(
      name: name,
      email: email,
      password: password,
      age: age,
      weight: weight,
      activityLevel: activityLevel,
    );

    _loading = false;
    if (result.success) {
      _user = result.user;
      try {
        await NotificationService.scheduleDefaultReminders();
      } catch (e) {
        print('Error scheduling default reminders: $e');
        // No lanzar error, permitir que continúe el registro
      }
    } else {
      _error = result.errorMessage;
    }
    notifyListeners();
    return result.success;
  }

  Future<bool> login(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();

    final result = await AuthService.login(email: email, password: password);

    _loading = false;
    if (result.success) {
      _user = result.user;
    } else {
      _error = result.errorMessage;
    }
    notifyListeners();
    return result.success;
  }

  Future<void> logout() async {
    await AuthService.logout();
    await NotificationService.cancelAll();
    _user = null;
    notifyListeners();
  }

  Future<void> updateProfile(UserModel updated) async {
    await AuthService.updateProfile(updated);
    _user = updated;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

// ══════════════════════════════════════════════
// HYDRATION PROVIDER
// ══════════════════════════════════════════════
class HydrationProvider extends ChangeNotifier {
  List<HydrationLog> _todayLogs = [];
  Map<String, int> _weeklyData = {};
  int _totalMlToday = 0;
  bool _loading = false;

  List<HydrationLog> get todayLogs => _todayLogs;
  Map<String, int> get weeklyData => _weeklyData;
  int get totalMlToday => _totalMlToday;
  bool get loading => _loading;

  double progressPercent(int goalMl) =>
      goalMl > 0 ? (_totalMlToday / goalMl).clamp(0.0, 1.0) : 0;

  int bottlesSaved() {
    // Asumimos que cada litro de EcoDrop = 2 botellas plásticas ahorradas
    return (_totalMlToday / 500).floor();
  }

  Future<void> loadTodayData(int userId) async {
    _loading = true;
    notifyListeners();
    _todayLogs = await DatabaseService.getLogsForDay(userId, DateTime.now());
    _totalMlToday = _todayLogs.fold(0, (sum, l) => sum + l.amountMl);
    _loading = false;
    notifyListeners();
  }

  Future<void> loadWeeklyData(int userId) async {
    _weeklyData = await DatabaseService.getLast7DaysTotals(userId);
    notifyListeners();
  }

  Future<void> addWater(
    int userId,
    int amountMl, {
    String source = 'manual',
  }) async {
    final log = HydrationLog(
      userId: userId,
      amountMl: amountMl,
      timestamp: DateTime.now(),
      source: source,
    );
    await DatabaseService.insertLog(log);
    _todayLogs.add(log);
    _totalMlToday += amountMl;
    notifyListeners();

    // Notificación de ánimo
    if (_totalMlToday >= 1000 && _totalMlToday - amountMl < 1000) {
      await NotificationService.showReminder(
        '🎉 ¡Mitad del camino!',
        'Ya llevas 1 litro de agua hoy. ¡Sigue así!',
      );
    }
  }

  void reset() {
    _todayLogs = [];
    _weeklyData = {};
    _totalMlToday = 0;
    notifyListeners();
  }
}

// ══════════════════════════════════════════════
// ACHIEVEMENTS PROVIDER
// ══════════════════════════════════════════════
class AchievementsProvider extends ChangeNotifier {
  List<Achievement> _achievements = Achievement.defaultAchievements();
  bool _loading = false;

  List<Achievement> get achievements => _achievements;
  bool get loading => _loading;

  List<Achievement> get unlocked =>
      _achievements.where((a) => a.isUnlocked).toList();
  List<Achievement> get locked =>
      _achievements.where((a) => !a.isUnlocked).toList();

  int get totalPoints => unlocked.length * 100;

  Future<void> loadAchievements(int userId) async {
    _loading = true;
    notifyListeners();

    final progressMap = await DatabaseService.getAchievementsProgress(userId);

    for (final ach in _achievements) {
      if (progressMap.containsKey(ach.id)) {
        final data = progressMap[ach.id]!;
        ach.currentProgress = data['current_progress'] as int;
        ach.isUnlocked = data['unlocked_at'] != null;
        if (ach.isUnlocked && data['unlocked_at'] != null) {
          ach.unlockedAt = DateTime.parse(data['unlocked_at'] as String);
        }
      }
    }

    _loading = false;
    notifyListeners();
  }

  Future<void> checkAndUpdate(
    int userId, {
    required int totalLogs,
    required int totalMl,
    required int streak,
    required int bottlesSaved,
  }) async {
    bool anyNew = false;

    for (final ach in _achievements) {
      if (ach.isUnlocked) continue;

      int progress = 0;
      switch (ach.type) {
        case AchievementType.totalLogs:
          progress = totalLogs;
          break;
        case AchievementType.totalLiters:
          progress = totalMl;
          break;
        case AchievementType.dailyGoalStreak:
          progress = streak;
          break;
        case AchievementType.bottlesSaved:
          progress = bottlesSaved;
          break;
      }

      final wasUnlocked = progress >= ach.targetValue;
      ach.currentProgress = progress;
      if (wasUnlocked) {
        ach.isUnlocked = true;
        ach.unlockedAt = DateTime.now();
        anyNew = true;

        await NotificationService.showReminder(
          '${ach.icon} ¡Logro desbloqueado!',
          '${ach.title}: ${ach.description}',
        );
      }

      await DatabaseService.upsertAchievementProgress(
        userId,
        ach.id,
        progress,
        wasUnlocked,
      );
    }

    if (anyNew) notifyListeners();
  }
}
