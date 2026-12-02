import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sistema_control_de_asistencia/core/di/injection.dart';
import 'package:sistema_control_de_asistencia/core/network/network_info.dart';
import 'package:sistema_control_de_asistencia/features/attendance/domain/entities/attendance.dart';
import 'package:sistema_control_de_asistencia/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sistema_control_de_asistencia/features/attendance/domain/usecases/get_my_attendances_usecase.dart';
import 'package:sistema_control_de_asistencia/features/attendance/domain/usecases/mark_attendance_usecase.dart';
import 'package:sistema_control_de_asistencia/features/attendance/domain/usecases/sync_pending_attendances_usecase.dart';
import 'package:sistema_control_de_asistencia/features/auth/domain/entities/user.dart';
import 'package:sistema_control_de_asistencia/features/auth/presentation/providers/auth_provider.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/entities/talk.dart';

class AttendanceState {
  final List<Attendance> myAttendances;
  final List<Attendance> reportAttendances;
  final bool isLoading;
  final bool isOnline;
  final bool isSimulatedOffline;
  final String? errorMessage;
  final String? lastSyncMessage;

  const AttendanceState({
    this.myAttendances = const [],
    this.reportAttendances = const [],
    this.isLoading = false,
    this.isOnline = true,
    this.isSimulatedOffline = false,
    this.errorMessage,
    this.lastSyncMessage,
  });

  int get pendingSyncCount =>
      myAttendances.where((a) => !a.isSynced).length;

  double get totalValidatedHours => myAttendances
      .where((a) => a.isValidated)
      .fold(0.0, (sum, item) => sum + item.talkHours);

  int get totalValidatedTalks =>
      myAttendances.where((a) => a.isValidated).length;

  AttendanceState copyWith({
    List<Attendance>? myAttendances,
    List<Attendance>? reportAttendances,
    bool? isLoading,
    bool? isOnline,
    bool? isSimulatedOffline,
    String? errorMessage,
    bool clearError = false,
    String? lastSyncMessage,
    bool clearSyncMessage = false,
  }) {
    return AttendanceState(
      myAttendances: myAttendances ?? this.myAttendances,
      reportAttendances: reportAttendances ?? this.reportAttendances,
      isLoading: isLoading ?? this.isLoading,
      isOnline: isOnline ?? this.isOnline,
      isSimulatedOffline: isSimulatedOffline ?? this.isSimulatedOffline,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastSyncMessage:
          clearSyncMessage ? null : (lastSyncMessage ?? this.lastSyncMessage),
    );
  }
}

class AttendanceNotifier extends StateNotifier<AttendanceState> {
  final MarkAttendanceUseCase _markAttendanceUseCase;
  final GetMyAttendancesUseCase _getMyAttendancesUseCase;
  final SyncPendingAttendancesUseCase _syncPendingUseCase;
  final AttendanceRepository _repository;
  final NetworkInfo _networkInfo;
  final User? _currentUser;

  StreamSubscription<bool>? _connectivitySub;

  AttendanceNotifier({
    required this._markAttendanceUseCase,
    required this._getMyAttendancesUseCase,
    required this._syncPendingUseCase,
    required this._repository,
    required this._networkInfo,
    required this._currentUser,
  }) : super(const AttendanceState()) {
    _init();
  }

  Future<void> _init() async {
    final online = await _networkInfo.isConnected;
    state = state.copyWith(
      isOnline: online,
      isSimulatedOffline: _networkInfo.isSimulatedOffline,
    );

    _connectivitySub = _networkInfo.onConnectivityChanged.listen((connected) async {
      state = state.copyWith(isOnline: connected);
      if (connected) {
        await syncPending(silent: true);
      }
    });

    if (_currentUser != null) {
      if (_currentUser.isAdmin) {
        await loadReport();
      } else {
        await loadMyAttendances();
      }
    }
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
  }

  Future<void> toggleSimulatedOffline(bool offline) async {
    _networkInfo.setSimulatedOffline(offline);
    final online = await _networkInfo.isConnected;
    state = state.copyWith(
      isSimulatedOffline: offline,
      isOnline: online,
      clearSyncMessage: true,
    );

    if (online) {
      await syncPending(silent: false);
    }
  }

  Future<void> loadMyAttendances() async {
    final user = _currentUser;
    if (user == null) return;

    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _getMyAttendancesUseCase(user.id);
    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
      ),
      (items) => state = state.copyWith(
        isLoading: false,
        myAttendances: items,
      ),
    );
  }

  Future<void> loadReport({String? talkId}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _repository.getAllAttendances(talkId: talkId);
    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
      ),
      (items) => state = state.copyWith(
        isLoading: false,
        reportAttendances: items,
      ),
    );
  }

  Future<Attendance?> markByQr(String qrPayload) async {
    final user = _currentUser;
    if (user == null) return null;

    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _markAttendanceUseCase.byQr(
      qrPayload: qrPayload,
      student: user,
    );

    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
        return null;
      },
      (attendance) async {
        await loadMyAttendances();
        return attendance;
      },
    );
  }

  Future<Attendance?> markByVoucher({
    required Talk talk,
    required String voucherPath,
    required String voucherName,
    String? notes,
  }) async {
    final user = _currentUser;
    if (user == null) return null;

    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _markAttendanceUseCase.byVoucher(
      talk: talk,
      student: user,
      voucherPath: voucherPath,
      voucherName: voucherName,
      notes: notes,
    );

    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
        return null;
      },
      (attendance) async {
        await loadMyAttendances();
        return attendance;
      },
    );
  }

  Future<bool> updateValidationStatus({
    required String attendanceId,
    required String newStatus,
    String? filterTalkId,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _repository.updateValidationStatus(
      attendanceId: attendanceId,
      newStatus: newStatus,
    );

    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
        return false;
      },
      (_) async {
        await loadReport(talkId: filterTalkId);
        return true;
      },
    );
  }

  Future<int> syncPending({bool silent = false}) async {
    final result = await _syncPendingUseCase();
    return result.fold(
      (failure) {
        if (!silent) {
          state = state.copyWith(errorMessage: failure.message);
        }
        return 0;
      },
      (count) async {
        await loadMyAttendances();
        if (count > 0) {
          state = state.copyWith(
            lastSyncMessage: '$count asistencia(s) sincronizada(s) con el servidor',
          );
        }
        return count;
      },
    );
  }
}

final attendanceProvider =
    StateNotifierProvider<AttendanceNotifier, AttendanceState>((ref) {
  final user = ref.watch(authProvider).user;
  return AttendanceNotifier(
    markAttendanceUseCase: ref.watch(markAttendanceUseCaseProvider),
    getMyAttendancesUseCase: ref.watch(getMyAttendancesUseCaseProvider),
    syncPendingUseCase: ref.watch(syncPendingAttendancesUseCaseProvider),
    repository: ref.watch(attendanceRepositoryProvider),
    networkInfo: ref.watch(networkInfoProvider),
    currentUser: user,
  );
});
