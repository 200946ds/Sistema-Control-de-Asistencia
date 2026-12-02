import 'package:sistema_control_de_asistencia/core/errors/failures.dart';
import 'package:sistema_control_de_asistencia/features/attendance/domain/entities/attendance.dart';
import 'package:sistema_control_de_asistencia/features/attendance/domain/repositories/attendance_repository.dart';

class GetMyAttendancesUseCase {
  final AttendanceRepository _repository;

  const GetMyAttendancesUseCase(this._repository);

  Future<Result<List<Attendance>>> call(String studentId) {
    return _repository.getMyAttendances(studentId);
  }
}
