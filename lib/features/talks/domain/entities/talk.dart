import 'package:equatable/equatable.dart';
import 'package:sistema_control_de_asistencia/core/constants/app_constants.dart';

/// Entidad de dominio para una Charla o Conferencia UNSAAC.
class Talk extends Equatable {
  final String id;
  final String titulo;
  final String ponente;
  final String area;
  final String fecha;
  final String horaInicio;
  final String horaFin;
  final String lugar;
  final double duracionHoras;
  final String descripcion;
  final String estado;
  final String qrToken;
  final bool bluetoothActive;

  const Talk({
    required this.id,
    required this.titulo,
    required this.ponente,
    required this.area,
    required this.fecha,
    required this.horaInicio,
    required this.horaFin,
    required this.lugar,
    required this.duracionHoras,
    required this.descripcion,
    required this.estado,
    required this.qrToken,
    this.bluetoothActive = false,
  });

  /// Payload estándar del código QR para esta charla.
  String get qrPayload => '${AppConstants.qrPrefix}|$id|$qrToken';

  Talk copyWith({
    String? id,
    String? titulo,
    String? ponente,
    String? area,
    String? fecha,
    String? horaInicio,
    String? horaFin,
    String? lugar,
    double? duracionHoras,
    String? descripcion,
    String? estado,
    String? qrToken,
    bool? bluetoothActive,
  }) {
    return Talk(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      ponente: ponente ?? this.ponente,
      area: area ?? this.area,
      fecha: fecha ?? this.fecha,
      horaInicio: horaInicio ?? this.horaInicio,
      horaFin: horaFin ?? this.horaFin,
      lugar: lugar ?? this.lugar,
      duracionHoras: duracionHoras ?? this.duracionHoras,
      descripcion: descripcion ?? this.descripcion,
      estado: estado ?? this.estado,
      qrToken: qrToken ?? this.qrToken,
      bluetoothActive: bluetoothActive ?? this.bluetoothActive,
    );
  }

  @override
  List<Object?> get props => [
        id,
        titulo,
        ponente,
        area,
        fecha,
        horaInicio,
        horaFin,
        lugar,
        duracionHoras,
        descripcion,
        estado,
        qrToken,
        bluetoothActive,
      ];
}
