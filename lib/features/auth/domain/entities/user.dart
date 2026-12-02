import 'package:equatable/equatable.dart';
import 'package:sistema_control_de_asistencia/core/constants/app_constants.dart';

/// Entidad de dominio para usuarios (Estudiante o Administrador/Docente).
class User extends Equatable {
  final String id;
  final String universityCode;
  final String fullName;
  final String email;
  final String role;
  final String career;
  final DateTime createdAt;

  const User({
    required this.id,
    required this.universityCode,
    required this.fullName,
    required this.email,
    required this.role,
    required this.career,
    required this.createdAt,
  });

  bool get isAdmin => role == AppConstants.roleAdmin;
  bool get isStudent => role == AppConstants.roleStudent;

  @override
  List<Object?> get props => [
        id,
        universityCode,
        fullName,
        email,
        role,
        career,
        createdAt,
      ];
}
