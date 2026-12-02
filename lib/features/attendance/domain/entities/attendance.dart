import 'package:equatable/equatable.dart';
import 'package:sistema_control_de_asistencia/core/constants/app_constants.dart';

/// Entidad de dominio para el registro de asistencia a una charla.
class Attendance extends Equatable {
  final String id;
  final String talkId;
  final String talkTitle;
  final String talkArea;
  final double talkHours;
  final String studentId;
  final String studentCode;
  final String studentName;
  final String method; // qr | comprobante | bluetooth
  final String status; // validado | pendiente | rechazado
  final String? voucherPath;
  final String? voucherName;
  final String? notes;
  final DateTime timestamp;
  final bool isSynced;

  const Attendance({
    required this.id,
    required this.talkId,
    required this.talkTitle,
    required this.talkArea,
    required this.talkHours,
    required this.studentId,
    required this.studentCode,
    required this.studentName,
    required this.method,
    required this.status,
    this.voucherPath,
    this.voucherName,
    this.notes,
    required this.timestamp,
    required this.isSynced,
  });

  bool get isValidated => status == AppConstants.statusValidated;
  bool get isPending => status == AppConstants.statusPending;
  bool get isRejected => status == AppConstants.statusRejected;

  Attendance copyWith({
    String? status,
    bool? isSynced,
    String? notes,
  }) {
    return Attendance(
      id: id,
      talkId: talkId,
      talkTitle: talkTitle,
      talkArea: talkArea,
      talkHours: talkHours,
      studentId: studentId,
      studentCode: studentCode,
      studentName: studentName,
      method: method,
      status: status ?? this.status,
      voucherPath: voucherPath,
      voucherName: voucherName,
      notes: notes ?? this.notes,
      timestamp: timestamp,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  @override
  List<Object?> get props => [
        id,
        talkId,
        talkTitle,
        talkArea,
        talkHours,
        studentId,
        studentCode,
        studentName,
        method,
        status,
        voucherPath,
        voucherName,
        notes,
        timestamp,
        isSynced,
      ];
}
