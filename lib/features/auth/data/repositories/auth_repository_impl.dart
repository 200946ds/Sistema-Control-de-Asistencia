import 'package:sistema_control_de_asistencia/core/errors/exceptions.dart';
import 'package:sistema_control_de_asistencia/core/errors/failures.dart';
import 'package:sistema_control_de_asistencia/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:sistema_control_de_asistencia/features/auth/domain/entities/user.dart';
import 'package:sistema_control_de_asistencia/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource _localDataSource;

  const AuthRepositoryImpl(this._localDataSource);

  @override
  Future<Result<User>> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final user = await _localDataSource.login(
        identifier: identifier,
        password: password,
      );
      return Success(user);
    } on AuthException catch (e) {
      return ErrorResult(AuthFailure(e.message));
    } catch (e) {
      return ErrorResult(CacheFailure('Error al iniciar sesión: $e'));
    }
  }

  @override
  Future<Result<User>> register({
    required String universityCode,
    required String fullName,
    required String email,
    required String password,
    required String career,
    String role = 'student',
  }) async {
    try {
      final user = await _localDataSource.register(
        universityCode: universityCode,
        fullName: fullName,
        email: email,
        password: password,
        career: career,
        role: role,
      );
      return Success(user);
    } on AuthException catch (e) {
      return ErrorResult(AuthFailure(e.message));
    } catch (e) {
      return ErrorResult(CacheFailure('Error al registrar usuario: $e'));
    }
  }

  @override
  Future<Result<User?>> getCurrentUser() async {
    try {
      final user = await _localDataSource.getCurrentUser();
      return Success(user);
    } catch (e) {
      return ErrorResult(CacheFailure('Error al obtener sesión actual: $e'));
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _localDataSource.logout();
      return const Success(null);
    } catch (e) {
      return ErrorResult(CacheFailure('Error al cerrar sesión: $e'));
    }
  }
}
