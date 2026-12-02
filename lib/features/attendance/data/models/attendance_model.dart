import 'package:sistema_control_de_asistencia/features/attendance/domain/entities/attendance.dart';

class AttendanceModel extends Attendance {
  const AttendanceModel({
    required super.id,
    required super.talkId,
    required super.talkTitle,
    required super.talkArea,
    required super.talkHours,
    required super.studentId,
    required super.studentCode,
    required super.studentName,
    required super.method,
    required super.status,
    super.voucherPath,
    super.voucherName,
    super.notes,
    required super.timestamp,
    required super.isSynced,
  });

  factory AttendanceModel.fromMap(Map<String, dynamic> map) {
    return AttendanceModel(
      id: map['id'] as String,
      talkId: map['talk_id'] as String,
      talkTitle: map['talk_title'] as String,
      talkArea: map['talk_area'] as String,
      talkHours: (map['talk_hours'] as num).toDouble(),
      studentId: map['student_id'] as String,
      studentCode: map['student_code'] as String,
      studentName: map['student_name'] as String,
      method: map['method'] as String,
      status: map['status'] as String,
      voucherPath: map['voucher_path'] as String?,
      voucherName: map['voucher_name'] as String?,
      notes: map['notes'] as String?,
      timestamp: DateTime.parse(map['timestamp'] as String),
      isSynced: (map['is_synced'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'talk_id': talkId,
      'talk_title': talkTitle,
      'talk_area': talkArea,
      'talk_hours': talkHours,
      'student_id': studentId,
      'student_code': studentCode,
      'student_name': studentName,
      'method': method,
      'status': status,
      'voucher_path': voucherPath,
      'voucher_name': voucherName,
      'notes': notes,
      'timestamp': timestamp.toIso8601String(),
      'is_synced': isSynced ? 1 : 0,
    };
  }
}
