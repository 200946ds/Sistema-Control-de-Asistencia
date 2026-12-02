import 'package:sistema_control_de_asistencia/core/errors/failures.dart';
import 'package:sistema_control_de_asistencia/features/attendance/domain/entities/attendance.dart';
import 'package:sistema_control_de_asistencia/features/auth/domain/entities/user.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/entities/talk.dart';

abstract class AttendanceRepository {
  /// Registra asistencia vía escaneo QR validando el payload `UNSAAC_ASISTENCIA|<talkId>|<token>`.
  Future<Result<Attendance>> markAttendanceByQr({
    required String qrPayload,
    required User student,
  });

  /// Registra asistencia por contingencia mediante comprobante (foto o PDF).
  Future<Result<Attendance>> markAttendanceByVoucher({
    required Talk talk,
    required User student,
    required String voucherPath,
    required String voucherName,
    String? notes,
  });

  /// Obtiene el historial de asistencias de un estudiante.
  Future<Result<List<Attendance>>> getMyAttendances(String studentId);

  /// Obtiene todas las asistencias (o filtradas por charla) para el panel de reportes del docente/admin.
  Future<Result<List<Attendance>>> getAllAttendances({String? talkId});

  /// Aprueba o rechaza un comprobante adjunto (Admin/Docente).
  Future<Result<Attendance>> updateValidationStatus({
    required String attendanceId,
    required String newStatus,
  });

  /// Sincroniza registros pendientes guardados en modo offline cuando hay conexión.
  Future<Result<int>> syncPendingAttendances();
}
