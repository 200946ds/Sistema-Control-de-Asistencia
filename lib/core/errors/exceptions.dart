/// Excepciones técnicas lanzadas por la capa de datos.
class CacheException implements Exception {
  final String message;
  const CacheException([this.message = 'Error en almacenamiento local']);

  @override
  String toString() => 'CacheException: $message';
}

class AuthException implements Exception {
  final String message;
  const AuthException([this.message = 'Error de autenticación']);

  @override
  String toString() => 'AuthException: $message';
}

class CsvParseException implements Exception {
  final String message;
  const CsvParseException([this.message = 'Error al procesar el archivo CSV']);

  @override
  String toString() => 'CsvParseException: $message';
}

class ValidationException implements Exception {
  final String message;
  const ValidationException([this.message = 'Datos inválidos']);

  @override
  String toString() => 'ValidationException: $message';
}

class NetworkException implements Exception {
  final String message;
  const NetworkException([this.message = 'Sin conexión a Internet']);

  @override
  String toString() => 'NetworkException: $message';
}
