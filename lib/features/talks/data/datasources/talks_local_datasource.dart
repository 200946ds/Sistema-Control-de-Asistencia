import 'package:sistema_control_de_asistencia/core/constants/app_constants.dart';
import 'package:sistema_control_de_asistencia/core/database/database_helper.dart';
import 'package:sistema_control_de_asistencia/core/errors/exceptions.dart';
import 'package:sistema_control_de_asistencia/features/talks/data/models/talk_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

abstract class TalksLocalDataSource {
  Future<List<TalkModel>> getTalks({
    String? area,
    String? date,
    String? query,
  });

  Future<TalkModel?> getTalkById(String id);

  Future<TalkModel> createTalk(TalkModel talk);

  Future<TalkModel> updateTalk(TalkModel talk);

  Future<int> upsertTalks(List<TalkModel> talks);

  Future<int> countTalks();

  Future<TalkModel> regenerateQrToken(String talkId);

  Future<TalkModel> toggleBluetoothBroadcast({
    required String talkId,
    required bool active,
  });
}

class TalksLocalDataSourceImpl implements TalksLocalDataSource {
  final DatabaseHelper _dbHelper;
  final Uuid _uuid;

  TalksLocalDataSourceImpl({
    required this._dbHelper,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  @override
  Future<List<TalkModel>> getTalks({
    String? area,
    String? date,
    String? query,
  }) async {
    final db = await _dbHelper.database;
    final whereClauses = <String>[];
    final whereArgs = <dynamic>[];

    if (area != null && area.isNotEmpty && area != 'Todas') {
      whereClauses.add('area = ?');
      whereArgs.add(area);
    }

    if (date != null && date.isNotEmpty) {
      whereClauses.add('fecha = ?');
      whereArgs.add(date);
    }

    if (query != null && query.trim().isNotEmpty) {
      final likePattern = '%${query.trim().toLowerCase()}%';
      whereClauses.add(
        '(LOWER(titulo) LIKE ? OR LOWER(ponente) LIKE ? OR LOWER(area) LIKE ? OR LOWER(lugar) LIKE ?)',
      );
      whereArgs.addAll([likePattern, likePattern, likePattern, likePattern]);
    }

    final rows = await db.query(
      AppConstants.tableTalks,
      where: whereClauses.isEmpty ? null : whereClauses.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'fecha ASC, hora_inicio ASC',
    );

    return rows.map(TalkModel.fromMap).toList();
  }

  @override
  Future<TalkModel?> getTalkById(String id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      AppConstants.tableTalks,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return TalkModel.fromMap(rows.first);
  }

  @override
  Future<TalkModel> createTalk(TalkModel talk) async {
    final db = await _dbHelper.database;
    final newTalk = TalkModel(
      id: talk.id.isEmpty
          ? 'CH-${_uuid.v4().substring(0, 5).toUpperCase()}'
          : talk.id,
      titulo: talk.titulo,
      ponente: talk.ponente,
      area: talk.area,
      fecha: talk.fecha,
      horaInicio: talk.horaInicio,
      horaFin: talk.horaFin,
      lugar: talk.lugar,
      duracionHoras: talk.duracionHoras,
      descripcion: talk.descripcion,
      estado: talk.estado,
      qrToken: talk.qrToken.isEmpty
          ? _uuid.v4().substring(0, 8).toUpperCase()
          : talk.qrToken,
      bluetoothActive: talk.bluetoothActive,
    );

    await db.insert(
      AppConstants.tableTalks,
      newTalk.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return newTalk;
  }

  @override
  Future<TalkModel> updateTalk(TalkModel talk) async {
    final db = await _dbHelper.database;
    final updated = await db.update(
      AppConstants.tableTalks,
      talk.toMap(),
      where: 'id = ?',
      whereArgs: [talk.id],
    );

    if (updated == 0) {
      throw const CacheException('No se encontró la charla para actualizar');
    }
    return talk;
  }

  @override
  Future<int> upsertTalks(List<TalkModel> talks) async {
    final db = await _dbHelper.database;
    final batch = db.batch();
    for (final talk in talks) {
      batch.insert(
        AppConstants.tableTalks,
        talk.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
    return talks.length;
  }

  @override
  Future<int> countTalks() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as total FROM ${AppConstants.tableTalks}',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  @override
  Future<TalkModel> regenerateQrToken(String talkId) async {
    final existing = await getTalkById(talkId);
    if (existing == null) {
      throw const CacheException('Charla no encontrada');
    }
    final newToken = _uuid.v4().substring(0, 8).toUpperCase();
    final updated = TalkModel.fromEntity(existing.copyWith(qrToken: newToken));
    return updateTalk(updated);
  }

  @override
  Future<TalkModel> toggleBluetoothBroadcast({
    required String talkId,
    required bool active,
  }) async {
    final existing = await getTalkById(talkId);
    if (existing == null) {
      throw const CacheException('Charla no encontrada');
    }
    final updated = TalkModel.fromEntity(
      existing.copyWith(bluetoothActive: active),
    );
    return updateTalk(updated);
  }
}
