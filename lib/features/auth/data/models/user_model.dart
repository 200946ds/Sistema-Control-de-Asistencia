import 'package:sistema_control_de_asistencia/features/auth/domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.universityCode,
    required super.fullName,
    required super.email,
    required super.role,
    required super.career,
    required super.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      universityCode: map['university_code'] as String,
      fullName: map['full_name'] as String,
      email: map['email'] as String,
      role: map['role'] as String,
      career: map['career'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap({required String password}) {
    return {
      'id': id,
      'university_code': universityCode,
      'full_name': fullName,
      'email': email,
      'password': password,
      'role': role,
      'career': career,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
