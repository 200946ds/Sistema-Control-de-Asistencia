import 'package:sistema_control_de_asistencia/core/constants/app_constants.dart';
import 'package:sistema_control_de_asistencia/core/errors/exceptions.dart';
import 'package:sistema_control_de_asistencia/core/errors/failures.dart';
import 'package:sistema_control_de_asistencia/core/network/network_info.dart';
import 'package:sistema_control_de_asistencia/features/attendance/data/datasources/attendance_local_datasource.dart';
import 'package:sistema_control_de_asistencia/features/attendance/data/models/attendance_model.dart';
import 'package:sistema_control_de_asistencia/features/attendance/domain/entities/attendance.dart';
import 'package:sistema_control_de_asistencia/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sistema_control_de_asistencia/features/auth/domain/entities/user.dart';
import 'package:sistema_control_de_asistencia/features/talks/data/datasources/talks_local_datasource.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/entities/talk.dart';
import 'package:uuid/uuid.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceLocalDataSource _localDataSource;
  final TalksLocalDataSource _talksLocalDataSource;
  final NetworkInfo _networkInfo;
  final Uuid _uuid;

  AttendanceRepositoryImpl({
    required this._localDataSource,
    required this._talksLocalDataSource,
    required this._networkInfo,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  @override
  Future<Result<Attendance>> markAttendanceByQr({
    required String qrPayload,
    required User student,
  }) async {
    try {
      final parts = qrPayload.split('|');
      if (parts.length != 3 || parts[0] != AppConstants.qrPrefix) {
        return const ErrorResult(
          ValidationFailure('El código QR no pertenece al sistema UNSAAC'),
        );
      }

      final talkId = parts[1];
      final token = parts[2];

      final talk = await _talksLocalDataSource.getTalkById(talkId);
      if (talk == null) {
        return const ErrorResult(
          ValidationFailure('La charla asociada al código QR no existe'),
        );
      }

      if (talk.qrToken != token) {
        return const ErrorResult(
          ValidationFailure('El código QR ha expirado o fue regenerado por el docente'),
        );
      }

      final alreadyRegistered = await _localDataSource.hasStudentAttended(
        talkId: talk.id,
        studentId: student.id,
      );
      if (alreadyRegistered) {
        return const ErrorResult(
          ValidationFailure('Ya registraste tu asistencia para esta charla'),
        );
      }

      final isOnline = await _networkInfo.isConnected;
      final attendance = AttendanceModel(
        id: _uuid.v4(),
        talkId: talk.id,
        talkTitle: talk.titulo,
        talkArea: talk.area,
        talkHours: talk.duracionHoras,
        studentId: student.id,
        studentCode: student.universityCode,
        studentName: student.fullName,
        method: AppConstants.methodQr,
        status: AppConstants.statusValidated,
        timestamp: DateTime.now(),
        isSynced: isOnline,
      );

      final saved = await _localDataSource.saveAttendance(attendance);
      return Success(saved);
    } catch (e) {
      return ErrorResult(CacheFailure('Error al registrar asistencia QR: $e'));
    }
  }

  @override
  Future<Result<Attendance>> markAttendanceByVoucher({
    required Talk talk,
    required User student,
    required String voucherPath,
    required String voucherName,
    String? notes,
  }) async {
    try {
      final alreadyRegistered = await _localDataSource.hasStudentAttended(
        talkId: talk.id,
        studentId: student.id,
      );
      if (alreadyRegistered) {
        return const ErrorResult(
          ValidationFailure('Ya existe un registro de asistencia para esta charla'),
        );
      }

      final isOnline = await _networkInfo.isConnected;
      final attendance = AttendanceModel(
        id: _uuid.v4(),
        talkId: talk.id,
        talkTitle: talk.titulo,
        talkArea: talk.area,
        talkHours: talk.duracionHoras,
        studentId: student.id,
        studentCode: student.universityCode,
        studentName: student.fullName,
        method: AppConstants.methodVoucher,
        status: AppConstants.statusPending,
        voucherPath: voucherPath,
        voucherName: voucherName,
        notes: notes,
        timestamp: DateTime.now(),
        isSynced: isOnline,
      );

      final saved = await _localDataSource.saveAttendance(attendance);
      return Success(saved);
    } catch (e) {
      return ErrorResult(CacheFailure('Error al subir comprobante: $e'));
    }
  }

  @override
  Future<Result<List<Attendance>>> getMyAttendances(String studentId) async {
    try {
      final items = await _localDataSource.getStudentAttendances(studentId);
      return Success(items);
    } catch (e) {
      return ErrorResult(CacheFailure('Error al cargar historial: $e'));
    }
  }

  @override
  Future<Result<List<Attendance>>> getAllAttendances({String? talkId}) async {
    try {
      final items = await _localDataSource.getAllAttendances(talkId: talkId);
      return Success(items);
    } catch (e) {
      return ErrorResult(CacheFailure('Error al cargar reporte: $e'));
    }
  }

  @override
  Future<Result<Attendance>> updateValidationStatus({
    required String attendanceId,
    required String newStatus,
  }) async {
    try {
      final updated = await _localDataSource.updateStatus(
        attendanceId: attendanceId,
        newStatus: newStatus,
      );
      return Success(updated);
    } on CacheException catch (e) {
      return ErrorResult(CacheFailure(e.message));
    } catch (e) {
      return ErrorResult(CacheFailure('Error al actualizar estado: $e'));
    }
  }

  @override
  Future<Result<int>> syncPendingAttendances() async {
    try {
      final isOnline = await _networkInfo.isConnected;
      if (!isOnline) {
        return const ErrorResult(
          NetworkFailure('Sin conexión a Internet. Los registros permanecen en caché local.'),
        );
      }

      // Simula latencia breve de envío al servidor REST institucional
      await Future<void>.delayed(const Duration(milliseconds: 350));
      final syncedCount = await _localDataSource.markPendingAsSynced();
      return Success(syncedCount);
    } catch (e) {
      return ErrorResult(CacheFailure('Error al sincronizar asistencias: $e'));
    }
  }
}
