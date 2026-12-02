import 'package:sistema_control_de_asistencia/core/errors/failures.dart';
import 'package:sistema_control_de_asistencia/features/attendance/domain/entities/attendance.dart';
import 'package:sistema_control_de_asistencia/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sistema_control_de_asistencia/features/auth/domain/entities/user.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/entities/talk.dart';

class MarkAttendanceUseCase {
  final AttendanceRepository _repository;

  const MarkAttendanceUseCase(this._repository);

  Future<Result<Attendance>> byQr({
    required String qrPayload,
    required User student,
  }) {
    if (qrPayload.trim().isEmpty) {
      return Future.value(
        const ErrorResult(ValidationFailure('Código QR vacío')),
      );
    }
    return _repository.markAttendanceByQr(
      qrPayload: qrPayload.trim(),
      student: student,
    );
  }

  Future<Result<Attendance>> byVoucher({
    required Talk talk,
    required User student,
    required String voucherPath,
    required String voucherName,
    String? notes,
  }) {
    if (voucherPath.trim().isEmpty) {
      return Future.value(
        const ErrorResult(
          ValidationFailure('Debe adjuntar una imagen o archivo PDF'),
        ),
      );
    }
    return _repository.markAttendanceByVoucher(
      talk: talk,
      student: student,
      voucherPath: voucherPath,
      voucherName: voucherName,
      notes: notes,
    );
  }
}
