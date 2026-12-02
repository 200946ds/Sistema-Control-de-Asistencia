import 'package:sistema_control_de_asistencia/core/errors/failures.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/repositories/talks_repository.dart';

class LoadCsvTalksUseCase {
  final TalksRepository _repository;

  const LoadCsvTalksUseCase(this._repository);

  Future<Result<int>> call({bool forceReload = false}) {
    return _repository.loadCsvTalks(forceReload: forceReload);
  }

  Future<Result<int>> importFromContent(String csvContent) {
    if (csvContent.trim().isEmpty) {
      return Future.value(
        const ErrorResult(CsvFailure('El archivo CSV seleccionado está vacío')),
      );
    }
    return _repository.importCsvContent(csvContent);
  }
}
