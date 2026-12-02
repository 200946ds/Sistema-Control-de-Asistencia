import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sistema_control_de_asistencia/core/database/database_helper.dart';
import 'package:sistema_control_de_asistencia/core/network/network_info.dart';
import 'package:sistema_control_de_asistencia/features/attendance/data/datasources/attendance_local_datasource.dart';
import 'package:sistema_control_de_asistencia/features/attendance/data/repositories/attendance_repository_impl.dart';
import 'package:sistema_control_de_asistencia/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sistema_control_de_asistencia/features/attendance/domain/usecases/get_my_attendances_usecase.dart';
import 'package:sistema_control_de_asistencia/features/attendance/domain/usecases/mark_attendance_usecase.dart';
import 'package:sistema_control_de_asistencia/features/attendance/domain/usecases/sync_pending_attendances_usecase.dart';
import 'package:sistema_control_de_asistencia/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:sistema_control_de_asistencia/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:sistema_control_de_asistencia/features/auth/domain/repositories/auth_repository.dart';
import 'package:sistema_control_de_asistencia/features/auth/domain/usecases/login_usecase.dart';
import 'package:sistema_control_de_asistencia/features/auth/domain/usecases/register_usecase.dart';
import 'package:sistema_control_de_asistencia/features/talks/data/datasources/talks_csv_datasource.dart';
import 'package:sistema_control_de_asistencia/features/talks/data/datasources/talks_local_datasource.dart';
import 'package:sistema_control_de_asistencia/features/talks/data/repositories/talks_repository_impl.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/repositories/talks_repository.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/usecases/create_talk_usecase.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/usecases/get_talks_usecase.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/usecases/load_csv_talks_usecase.dart';

/// Provider de SharedPreferences inicializado en `main.dart` vía `overrideWithValue`.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider debe inicializarse en main.dart');
});

final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});

final connectivityProvider = Provider<Connectivity>((ref) {
  return Connectivity();
});

final networkInfoProvider = Provider<NetworkInfo>((ref) {
  return NetworkInfoImpl(ref.watch(connectivityProvider));
});

// ======================== AUTH ========================

final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  return AuthLocalDataSourceImpl(
    dbHelper: ref.watch(databaseHelperProvider),
    prefs: ref.watch(sharedPreferencesProvider),
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(authLocalDataSourceProvider));
});

final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  return LoginUseCase(ref.watch(authRepositoryProvider));
});

final registerUseCaseProvider = Provider<RegisterUseCase>((ref) {
  return RegisterUseCase(ref.watch(authRepositoryProvider));
});

// ======================== TALKS ========================

final talksLocalDataSourceProvider = Provider<TalksLocalDataSource>((ref) {
  return TalksLocalDataSourceImpl(
    dbHelper: ref.watch(databaseHelperProvider),
  );
});

final talksCsvDataSourceProvider = Provider<TalksCsvDataSource>((ref) {
  return TalksCsvDataSourceImpl();
});

final talksRepositoryProvider = Provider<TalksRepository>((ref) {
  return TalksRepositoryImpl(
    localDataSource: ref.watch(talksLocalDataSourceProvider),
    csvDataSource: ref.watch(talksCsvDataSourceProvider),
    prefs: ref.watch(sharedPreferencesProvider),
  );
});

final getTalksUseCaseProvider = Provider<GetTalksUseCase>((ref) {
  return GetTalksUseCase(ref.watch(talksRepositoryProvider));
});

final createTalkUseCaseProvider = Provider<CreateTalkUseCase>((ref) {
  return CreateTalkUseCase(ref.watch(talksRepositoryProvider));
});

final loadCsvTalksUseCaseProvider = Provider<LoadCsvTalksUseCase>((ref) {
  return LoadCsvTalksUseCase(ref.watch(talksRepositoryProvider));
});

// ======================== ATTENDANCE ========================

final attendanceLocalDataSourceProvider =
    Provider<AttendanceLocalDataSource>((ref) {
  return AttendanceLocalDataSourceImpl(ref.watch(databaseHelperProvider));
});

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepositoryImpl(
    localDataSource: ref.watch(attendanceLocalDataSourceProvider),
    talksLocalDataSource: ref.watch(talksLocalDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

final markAttendanceUseCaseProvider = Provider<MarkAttendanceUseCase>((ref) {
  return MarkAttendanceUseCase(ref.watch(attendanceRepositoryProvider));
});

final getMyAttendancesUseCaseProvider =
    Provider<GetMyAttendancesUseCase>((ref) {
  return GetMyAttendancesUseCase(ref.watch(attendanceRepositoryProvider));
});

final syncPendingAttendancesUseCaseProvider =
    Provider<SyncPendingAttendancesUseCase>((ref) {
  return SyncPendingAttendancesUseCase(ref.watch(attendanceRepositoryProvider));
});
