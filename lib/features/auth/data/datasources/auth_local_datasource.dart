import 'package:shared_preferences/shared_preferences.dart';
import 'package:sistema_control_de_asistencia/core/constants/app_constants.dart';
import 'package:sistema_control_de_asistencia/core/database/database_helper.dart';
import 'package:sistema_control_de_asistencia/core/errors/exceptions.dart';
import 'package:sistema_control_de_asistencia/features/auth/data/models/user_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

abstract class AuthLocalDataSource {
  Future<UserModel> login({
    required String identifier,
    required String password,
  });

  Future<UserModel> register({
    required String universityCode,
    required String fullName,
    required String email,
    required String password,
    required String career,
    required String role,
  });

  Future<UserModel?> getCurrentUser();

  Future<void> logout();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final DatabaseHelper _dbHelper;
  final SharedPreferences _prefs;
  final Uuid _uuid;

  AuthLocalDataSourceImpl({
    required this._dbHelper,
    required this._prefs,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  @override
  Future<UserModel> login({
    required String identifier,
    required String password,
  }) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      AppConstants.tableUsers,
      where: '(university_code = ? OR LOWER(email) = ?) AND password = ?',
      whereArgs: [identifier, identifier.toLowerCase(), password],
      limit: 1,
    );

    if (rows.isEmpty) {
      throw const AuthException('Código universitario, correo o contraseña incorrectos');
    }

    final user = UserModel.fromMap(rows.first);
    await _prefs.setString(AppConstants.prefCurrentUserId, user.id);
    return user;
  }

  @override
  Future<UserModel> register({
    required String universityCode,
    required String fullName,
    required String email,
    required String password,
    required String career,
    required String role,
  }) async {
    final db = await _dbHelper.database;

    final existing = await db.query(
      AppConstants.tableUsers,
      where: 'university_code = ? OR LOWER(email) = ?',
      whereArgs: [universityCode, email.toLowerCase()],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      throw const AuthException(
        'Ya existe un usuario con ese código universitario o correo',
      );
    }

    final user = UserModel(
      id: _uuid.v4(),
      universityCode: universityCode,
      fullName: fullName,
      email: email.toLowerCase(),
      role: role,
      career: career,
      createdAt: DateTime.now(),
    );

    try {
      await db.insert(
        AppConstants.tableUsers,
        user.toMap(password: password),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
      await _prefs.setString(AppConstants.prefCurrentUserId, user.id);
      return user;
    } catch (e) {
      throw CacheException('No se pudo registrar el usuario: $e');
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final userId = _prefs.getString(AppConstants.prefCurrentUserId);
    if (userId == null || userId.isEmpty) return null;

    final db = await _dbHelper.database;
    final rows = await db.query(
      AppConstants.tableUsers,
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  @override
  Future<void> logout() async {
    await _prefs.remove(AppConstants.prefCurrentUserId);
  }
}
