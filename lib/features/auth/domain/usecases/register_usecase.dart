import 'package:sistema_control_de_asistencia/core/constants/app_constants.dart';
import 'package:sistema_control_de_asistencia/core/errors/failures.dart';
import 'package:sistema_control_de_asistencia/features/auth/domain/entities/user.dart';
import 'package:sistema_control_de_asistencia/features/auth/domain/repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository _repository;

  const RegisterUseCase(this._repository);

  Future<Result<User>> call({
    required String universityCode,
    required String fullName,
    required String email,
    required String password,
    required String career,
    String role = AppConstants.roleStudent,
  }) async {
    if (universityCode.trim().length < 4) {
      return const ErrorResult(
        ValidationFailure('El código universitario debe tener al menos 4 caracteres'),
      );
    }
    if (fullName.trim().length < 3) {
      return const ErrorResult(
        ValidationFailure('Ingrese su nombre completo'),
      );
    }
    if (!email.contains('@')) {
      return const ErrorResult(
        ValidationFailure('Ingrese un correo electrónico válido'),
      );
    }
    if (password.length < 6) {
      return const ErrorResult(
        ValidationFailure('La contraseña debe tener al menos 6 caracteres'),
      );
    }

    return _repository.register(
      universityCode: universityCode.trim(),
      fullName: fullName.trim(),
      email: email.trim().toLowerCase(),
      password: password,
      career: career.trim().isEmpty
          ? 'Ingeniería Informática y de Sistemas'
          : career.trim(),
      role: role,
    );
  }
}
