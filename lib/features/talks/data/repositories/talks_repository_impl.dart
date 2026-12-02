import 'package:shared_preferences/shared_preferences.dart';
import 'package:sistema_control_de_asistencia/core/constants/app_constants.dart';
import 'package:sistema_control_de_asistencia/core/errors/exceptions.dart';
import 'package:sistema_control_de_asistencia/core/errors/failures.dart';
import 'package:sistema_control_de_asistencia/features/talks/data/datasources/talks_csv_datasource.dart';
import 'package:sistema_control_de_asistencia/features/talks/data/datasources/talks_local_datasource.dart';
import 'package:sistema_control_de_asistencia/features/talks/data/models/talk_model.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/entities/talk.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/repositories/talks_repository.dart';

class TalksRepositoryImpl implements TalksRepository {
  final TalksLocalDataSource _localDataSource;
  final TalksCsvDataSource _csvDataSource;
  final SharedPreferences _prefs;

  const TalksRepositoryImpl({
    required this._localDataSource,
    required this._csvDataSource,
    required this._prefs,
  });

  @override
  Future<Result<List<Talk>>> getTalks({
    String? area,
    String? date,
    String? query,
  }) async {
    try {
      final talks = await _localDataSource.getTalks(
        area: area,
        date: date,
        query: query,
      );
      return Success(talks);
    } catch (e) {
      return ErrorResult(CacheFailure('Error al obtener charlas: $e'));
    }
  }

  @override
  Future<Result<Talk>> createTalk(Talk talk) async {
    try {
      final created = await _localDataSource.createTalk(
        TalkModel.fromEntity(talk),
      );
      return Success(created);
    } catch (e) {
      return ErrorResult(CacheFailure('Error al crear la charla: $e'));
    }
  }

  @override
  Future<Result<Talk>> updateTalk(Talk talk) async {
    try {
      final updated = await _localDataSource.updateTalk(
        TalkModel.fromEntity(talk),
      );
      return Success(updated);
    } on CacheException catch (e) {
      return ErrorResult(CacheFailure(e.message));
    } catch (e) {
      return ErrorResult(CacheFailure('Error al actualizar la charla: $e'));
    }
  }

  @override
  Future<Result<Talk>> regenerateQrToken(String talkId) async {
    try {
      final updated = await _localDataSource.regenerateQrToken(talkId);
      return Success(updated);
    } on CacheException catch (e) {
      return ErrorResult(CacheFailure(e.message));
    } catch (e) {
      return ErrorResult(CacheFailure('Error al regenerar código QR: $e'));
    }
  }

  @override
  Future<Result<Talk>> toggleBluetoothBroadcast({
    required String talkId,
    required bool active,
  }) async {
    try {
      final updated = await _localDataSource.toggleBluetoothBroadcast(
        talkId: talkId,
        active: active,
      );
      return Success(updated);
    } on CacheException catch (e) {
      return ErrorResult(CacheFailure(e.message));
    } catch (e) {
      return ErrorResult(
        CacheFailure('Error al cambiar estado de emisión Bluetooth: $e'),
      );
    }
  }

  @override
  Future<Result<int>> loadCsvTalks({bool forceReload = false}) async {
    try {
      final alreadySeeded = _prefs.getBool(AppConstants.prefCsvSeeded) ?? false;
      final existingCount = await _localDataSource.countTalks();

      if (!forceReload && alreadySeeded && existingCount > 0) {
        return Success(existingCount);
      }

      final csvTalks = await _csvDataSource.loadFromAsset();
      final count = await _localDataSource.upsertTalks(csvTalks);
      await _prefs.setBool(AppConstants.prefCsvSeeded, true);
      return Success(count);
    } on CsvParseException catch (e) {
      return ErrorResult(CsvFailure(e.message));
    } catch (e) {
      return ErrorResult(CsvFailure('Error al precargar CSV: $e'));
    }
  }

  @override
  Future<Result<int>> importCsvContent(String csvContent) async {
    try {
      final csvTalks = _csvDataSource.parseCsvString(csvContent);
      final count = await _localDataSource.upsertTalks(csvTalks);
      await _prefs.setBool(AppConstants.prefCsvSeeded, true);
      return Success(count);
    } on CsvParseException catch (e) {
      return ErrorResult(CsvFailure(e.message));
    } catch (e) {
      return ErrorResult(CsvFailure('Error al importar CSV: $e'));
    }
  }
}
