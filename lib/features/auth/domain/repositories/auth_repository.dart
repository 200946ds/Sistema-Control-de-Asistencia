import 'package:sistema_control_de_asistencia/core/errors/failures.dart';
import 'package:sistema_control_de_asistencia/features/auth/domain/entities/user.dart';

/// Contrato del repositorio de autenticación (Domain Layer).
abstract class AuthRepository {
  Future<Result<User>> login({
    required String identifier,
    required String password,
  });

  Future<Result<User>> register({
    required String universityCode,
    required String fullName,
    required String email,
    required String password,
    required String career,
    String role,
  });

  Future<Result<User?>> getCurrentUser();

  Future<Result<void>> logout();
}
