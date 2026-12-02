import 'package:sistema_control_de_asistencia/features/talks/domain/entities/talk.dart';

class TalkModel extends Talk {
  const TalkModel({
    required super.id,
    required super.titulo,
    required super.ponente,
    required super.area,
    required super.fecha,
    required super.horaInicio,
    required super.horaFin,
    required super.lugar,
    required super.duracionHoras,
    required super.descripcion,
    required super.estado,
    required super.qrToken,
    super.bluetoothActive = false,
  });

  factory TalkModel.fromEntity(Talk talk) {
    return TalkModel(
      id: talk.id,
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
      qrToken: talk.qrToken,
      bluetoothActive: talk.bluetoothActive,
    );
  }

  factory TalkModel.fromMap(Map<String, dynamic> map) {
    return TalkModel(
      id: map['id'] as String,
      titulo: map['titulo'] as String,
      ponente: map['ponente'] as String,
      area: map['area'] as String,
      fecha: map['fecha'] as String,
      horaInicio: map['hora_inicio'] as String,
      horaFin: map['hora_fin'] as String,
      lugar: map['lugar'] as String,
      duracionHoras: (map['duracion_horas'] as num).toDouble(),
      descripcion: map['descripcion'] as String,
      estado: map['estado'] as String,
      qrToken: map['qr_token'] as String,
      bluetoothActive: (map['bluetooth_active'] as int? ?? 0) == 1,
    );
  }

  factory TalkModel.fromCsvRow(Map<String, String> row, {required String generatedToken, required String fallbackId}) {
    final id = (row['id'] ?? '').isNotEmpty ? row['id']! : fallbackId;
    final duration = double.tryParse(row['duracion_horas'] ?? '') ?? 1.5;

    return TalkModel(
      id: id,
      titulo: row['titulo'] ?? 'Charla sin título',
      ponente: row['ponente'] ?? 'Ponente por confirmar',
      area: row['area'] ?? 'Ingeniería de Software',
      fecha: row['fecha'] ?? '2026-12-01',
      horaInicio: row['hora_inicio'] ?? '09:00',
      horaFin: row['hora_fin'] ?? '11:00',
      lugar: row['lugar'] ?? 'Auditorio EPIS',
      duracionHoras: duration,
      descripcion: row['descripcion'] ?? '',
      estado: (row['estado'] ?? '').isNotEmpty ? row['estado']! : 'programada',
      qrToken: generatedToken,
      bluetoothActive: false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'ponente': ponente,
      'area': area,
      'fecha': fecha,
      'hora_inicio': horaInicio,
      'hora_fin': horaFin,
      'lugar': lugar,
      'duracion_horas': duracionHoras,
      'descripcion': descripcion,
      'estado': estado,
      'qr_token': qrToken,
      'bluetooth_active': bluetoothActive ? 1 : 0,
    };
  }
}
