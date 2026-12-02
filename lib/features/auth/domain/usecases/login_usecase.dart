import 'package:sistema_control_de_asistencia/core/errors/failures.dart';
import 'package:sistema_control_de_asistencia/features/auth/domain/entities/user.dart';
import 'package:sistema_control_de_asistencia/features/auth/domain/repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository _repository;

  const LoginUseCase(this._repository);

  Future<Result<User>> call({
    required String identifier,
    required String password,
  }) async {
    final cleanIdentifier = identifier.trim();
    if (cleanIdentifier.isEmpty || password.isEmpty) {
      return const ErrorResult(
        ValidationFailure('Ingrese su código/correo y contraseña'),
      );
    }
    return _repository.login(
      identifier: cleanIdentifier,
      password: password,
    );
  }
}
