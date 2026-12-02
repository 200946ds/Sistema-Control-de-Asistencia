import 'package:sistema_control_de_asistencia/core/errors/failures.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/entities/talk.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/repositories/talks_repository.dart';

class GetTalksUseCase {
  final TalksRepository _repository;

  const GetTalksUseCase(this._repository);

  Future<Result<List<Talk>>> call({
    String? area,
    String? date,
    String? query,
  }) {
    return _repository.getTalks(
      area: area,
      date: date,
      query: query,
    );
  }
}
