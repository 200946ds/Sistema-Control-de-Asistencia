import 'package:sistema_control_de_asistencia/core/errors/failures.dart';
import 'package:sistema_control_de_asistencia/features/attendance/domain/repositories/attendance_repository.dart';

class SyncPendingAttendancesUseCase {
  final AttendanceRepository _repository;

  const SyncPendingAttendancesUseCase(this._repository);

  Future<Result<int>> call() {
    return _repository.syncPendingAttendances();
  }
}
