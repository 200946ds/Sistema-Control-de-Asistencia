import 'package:equatable/equatable.dart';

/// Clase base para representar fallos de dominio (Clean Architecture).
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Error al acceder a la base de datos local']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Credenciales inválidas o sesión expirada']);
}

class CsvFailure extends Failure {
  const CsvFailure([super.message = 'No se pudo leer el archivo CSV']);
}

class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'Los datos ingresados no son válidos']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No hay conexión de red disponible']);
}

/// Tipo funcional ligero (Either-like) para evitar dependencias externas pesadas.
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is ErrorResult<T>;

  R fold<R>(
    R Function(Failure failure) onFailure,
    R Function(T data) onSuccess,
  ) {
    return switch (this) {
      Success<T>(:final data) => onSuccess(data),
      ErrorResult<T>(:final failure) => onFailure(failure),
    };
  }
}

class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

class ErrorResult<T> extends Result<T> {
  final Failure failure;
  const ErrorResult(this.failure);
}
