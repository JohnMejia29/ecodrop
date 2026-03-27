import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/models.dart';

class DatabaseService {
  static Database? _db;
  static const String _dbName = 'ecodrop.db';
  static const int _version = 1;

  static Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), _dbName);
    return await openDatabase(path, version: _version, onCreate: _onCreate);
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        age INTEGER NOT NULL,
        weight REAL NOT NULL,
        activity_level TEXT NOT NULL,
        daily_goal_ml INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE hydration_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        amount_ml INTEGER NOT NULL,
        timestamp TEXT NOT NULL,
        source TEXT DEFAULT 'manual',
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE eco_points (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        address TEXT NOT NULL,
        lat REAL NOT NULL,
        lng REAL NOT NULL,
        type TEXT DEFAULT 'parque',
        verified INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE achievements (
        id TEXT PRIMARY KEY,
        user_id INTEGER NOT NULL,
        unlocked_at TEXT,
        current_progress INTEGER DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    // Insertar puntos ecológicos de José Leonardo Ortiz / Chiclayo como demo
    await _insertDefaultEcoPoints(db);
  }

  static Future<void> _insertDefaultEcoPoints(Database db) async {
    final points = [
      {
        'name': 'Parque Principal JLO',
        'address': 'Av. Chiclayo, José Leonardo Ortiz',
        'lat': -6.7530,
        'lng': -79.8448,
        'type': 'parque',
        'verified': 1,
      },
      {
        'name': 'Gimnasio EcoFit',
        'address': 'Calle Los Incas 234, JLO',
        'lat': -6.7510,
        'lng': -79.8460,
        'type': 'gym',
        'verified': 1,
      },
      {
        'name': 'Municipalidad JLO',
        'address': 'Av. Augusto B. Leguía, JLO',
        'lat': -6.7545,
        'lng': -79.8430,
        'type': 'municipalidad',
        'verified': 1,
      },
      {
        'name': 'Parque Elvira García',
        'address': 'Chiclayo centro',
        'lat': -6.7712,
        'lng': -79.8401,
        'type': 'parque',
        'verified': 1,
      },
      {
        'name': 'Complejo Deportivo Regional',
        'address': 'Av. Balta, Chiclayo',
        'lat': -6.7680,
        'lng': -79.8365,
        'type': 'gym',
        'verified': 1,
      },
    ];

    for (final p in points) {
      await db.insert('eco_points', p);
    }
  }

  // ── USERS ──────────────────────────────────

  static Future<int> insertUser(UserModel user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  static Future<UserModel?> getUserByEmail(String email) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  static Future<UserModel?> getUserById(int id) async {
    final db = await database;
    final maps = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  static Future<void> updateUser(UserModel user) async {
    final db = await database;
    await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  // ── HYDRATION LOGS ──────────────────────────

  static Future<int> insertLog(HydrationLog log) async {
    final db = await database;
    return await db.insert('hydration_logs', log.toMap());
  }

  static Future<List<HydrationLog>> getLogsForDay(
    int userId,
    DateTime day,
  ) async {
    final db = await database;
    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));
    final maps = await db.query(
      'hydration_logs',
      where: 'user_id = ? AND timestamp >= ? AND timestamp < ?',
      whereArgs: [userId, start.toIso8601String(), end.toIso8601String()],
      orderBy: 'timestamp ASC',
    );
    return maps.map(HydrationLog.fromMap).toList();
  }

  static Future<List<HydrationLog>> getLogsForWeek(
    int userId,
    DateTime weekStart,
  ) async {
    final db = await database;
    final end = weekStart.add(const Duration(days: 7));
    final maps = await db.query(
      'hydration_logs',
      where: 'user_id = ? AND timestamp >= ? AND timestamp < ?',
      whereArgs: [userId, weekStart.toIso8601String(), end.toIso8601String()],
      orderBy: 'timestamp ASC',
    );
    return maps.map(HydrationLog.fromMap).toList();
  }

  static Future<double> getTotalMlToday(int userId) async {
    final logs = await getLogsForDay(userId, DateTime.now());
    return logs.fold<double>(0.0, (sum, log) => sum + log.amountMl);
  }

  static Future<Map<String, int>> getLast7DaysTotals(int userId) async {
    final result = <String, int>{};
    for (int i = 6; i >= 0; i--) {
      final day = DateTime.now().subtract(Duration(days: i));
      final key =
          '${day.day.toString().padLeft(2, '0')}/${day.month.toString().padLeft(2, '0')}';
      final logs = await getLogsForDay(userId, day);
      result[key] = logs.fold(0, (sum, log) => sum + log.amountMl);
    }
    return result;
  }

  static Future<int> getTotalLogsCount(int userId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM hydration_logs WHERE user_id = ?',
      [userId],
    );
    return result.first['count'] as int;
  }

  static Future<int> getTotalMlAllTime(int userId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(amount_ml) as total FROM hydration_logs WHERE user_id = ?',
      [userId],
    );
    return (result.first['total'] as int?) ?? 0;
  }

  // ── ECO POINTS ──────────────────────────────

  static Future<List<EcoPoint>> getAllEcoPoints() async {
    final db = await database;
    final maps = await db.query('eco_points');
    return maps.map(EcoPoint.fromMap).toList();
  }

  // ── ACHIEVEMENTS ───────────────────────────

  static Future<void> upsertAchievementProgress(
    int userId,
    String achId,
    int progress,
    bool unlocked,
  ) async {
    final db = await database;
    await db.insert('achievements', {
      'id': '${userId}_$achId',
      'user_id': userId,
      'unlocked_at': unlocked ? DateTime.now().toIso8601String() : null,
      'current_progress': progress,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<Map<String, Map<String, dynamic>>> getAchievementsProgress(
    int userId,
  ) async {
    final db = await database;
    final maps = await db.query(
      'achievements',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    final result = <String, Map<String, dynamic>>{};
    for (final m in maps) {
      final rawId = m['id'] as String;
      final achId = rawId.replaceFirst('${userId}_', '');
      result[achId] = m;
    }
    return result;
  }
}
