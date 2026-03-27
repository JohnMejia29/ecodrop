import 'dart:convert';
import 'package:crypto/crypto.dart' show sha256;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import 'database_service.dart';

// NOTA: agrega crypto: ^3.0.3 a pubspec.yaml

class AuthService {
  static const String _keyUserId = 'current_user_id';

  static String _hashPassword(String password) {
    final bytes = utf8.encode(password + 'ecodrop_salt_2024');
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  static Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    required int age,
    required double weight,
    required String activityLevel,
  }) async {
    // Validaciones básicas
    if (name.trim().isEmpty) return AuthResult.error('El nombre es requerido');
    if (!email.contains('@')) return AuthResult.error('Email inválido');
    if (password.length < 6) {
      return AuthResult.error('La contraseña debe tener al menos 6 caracteres');
    }

    // Verificar si ya existe
    final existing = await DatabaseService.getUserByEmail(email.toLowerCase());
    if (existing != null) {
      return AuthResult.error('Este email ya está registrado');
    }

    final dailyGoal =
        UserModel.calculateDailyGoal(weight, activityLevel);

    final user = UserModel(
      name: name.trim(),
      email: email.toLowerCase(),
      passwordHash: _hashPassword(password),
      age: age,
      weight: weight,
      activityLevel: activityLevel,
      dailyGoalMl: dailyGoal,
      createdAt: DateTime.now(),
    );

    final id = await DatabaseService.insertUser(user);
    final createdUser = user.copyWith(id: id);

    // Guardar sesión
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyUserId, id);

    return AuthResult.success(createdUser);
  }

  static Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final user = await DatabaseService.getUserByEmail(email.toLowerCase());
    if (user == null) {
      return AuthResult.error('No existe una cuenta con ese email');
    }

    if (user.passwordHash != _hashPassword(password)) {
      return AuthResult.error('Contraseña incorrecta');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyUserId, user.id!);

    return AuthResult.success(user);
  }

  static Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_keyUserId);
    if (id == null) return null;
    return await DatabaseService.getUserById(id);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUserId);
  }

  static Future<void> updateProfile(UserModel user) async {
    await DatabaseService.updateUser(user);
  }
}

class AuthResult {
  final bool success;
  final UserModel? user;
  final String? errorMessage;

  AuthResult._({required this.success, this.user, this.errorMessage});

  factory AuthResult.success(UserModel user) =>
      AuthResult._(success: true, user: user);

  factory AuthResult.error(String msg) =>
      AuthResult._(success: false, errorMessage: msg);
}