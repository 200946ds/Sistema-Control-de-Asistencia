import 'package:sistema_control_de_asistencia/core/errors/failures.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/entities/talk.dart';

abstract class TalksRepository {
  Future<Result<List<Talk>>> getTalks({
    String? area,
    String? date,
    String? query,
  });

  Future<Result<Talk>> createTalk(Talk talk);

  Future<Result<Talk>> updateTalk(Talk talk);

  Future<Result<Talk>> regenerateQrToken(String talkId);

  Future<Result<Talk>> toggleBluetoothBroadcast({
    required String talkId,
    required bool active,
  });

  /// Precarga las charlas desde `assets/charlas_cc_unsaac.csv` si aún no se han cargado
  /// o si `forceReload` es true.
  Future<Result<int>> loadCsvTalks({bool forceReload = false});

  /// Importa charlas desde contenido CSV seleccionado por el administrador.
  Future<Result<int>> importCsvContent(String csvContent);
}
