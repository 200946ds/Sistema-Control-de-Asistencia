import 'package:sistema_control_de_asistencia/core/errors/failures.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/entities/talk.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/repositories/talks_repository.dart';

class CreateTalkUseCase {
  final TalksRepository _repository;

  const CreateTalkUseCase(this._repository);

  Future<Result<Talk>> call(Talk talk, {bool isEdit = false}) async {
    if (talk.titulo.trim().isEmpty) {
      return const ErrorResult(
        ValidationFailure('El título de la charla es obligatorio'),
      );
    }
    if (talk.ponente.trim().isEmpty) {
      return const ErrorResult(
        ValidationFailure('El nombre del ponente es obligatorio'),
      );
    }
    if (talk.lugar.trim().isEmpty) {
      return const ErrorResult(
        ValidationFailure('El lugar o auditorio es obligatorio'),
      );
    }
    if (talk.duracionHoras <= 0) {
      return const ErrorResult(
        ValidationFailure('La duración debe ser mayor a 0 horas'),
      );
    }

    if (isEdit) {
      return _repository.updateTalk(talk);
    }
    return _repository.createTalk(talk);
  }
}
