import 'package:sistema_control_de_asistencia/core/constants/app_constants.dart';
import 'package:sistema_control_de_asistencia/core/database/database_helper.dart';
import 'package:sistema_control_de_asistencia/core/errors/exceptions.dart';
import 'package:sistema_control_de_asistencia/features/attendance/data/models/attendance_model.dart';
import 'package:sqflite/sqflite.dart';

abstract class AttendanceLocalDataSource {
  Future<AttendanceModel> saveAttendance(AttendanceModel attendance);

  Future<bool> hasStudentAttended({
    required String talkId,
    required String studentId,
  });

  Future<List<AttendanceModel>> getStudentAttendances(String studentId);

  Future<List<AttendanceModel>> getAllAttendances({String? talkId});

  Future<AttendanceModel> updateStatus({
    required String attendanceId,
    required String newStatus,
  });

  Future<int> markPendingAsSynced();

  Future<int> countPendingSync();
}

class AttendanceLocalDataSourceImpl implements AttendanceLocalDataSource {
  final DatabaseHelper _dbHelper;

  const AttendanceLocalDataSourceImpl(this._dbHelper);

  @override
  Future<AttendanceModel> saveAttendance(AttendanceModel attendance) async {
    final db = await _dbHelper.database;
    await db.insert(
      AppConstants.tableAttendances,
      attendance.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return attendance;
  }

  @override
  Future<bool> hasStudentAttended({
    required String talkId,
    required String studentId,
  }) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      AppConstants.tableAttendances,
      where: 'talk_id = ? AND student_id = ?',
      whereArgs: [talkId, studentId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  @override
  Future<List<AttendanceModel>> getStudentAttendances(String studentId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      AppConstants.tableAttendances,
      where: 'student_id = ?',
      whereArgs: [studentId],
      orderBy: 'timestamp DESC',
    );
    return rows.map(AttendanceModel.fromMap).toList();
  }

  @override
  Future<List<AttendanceModel>> getAllAttendances({String? talkId}) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      AppConstants.tableAttendances,
      where: talkId != null ? 'talk_id = ?' : null,
      whereArgs: talkId != null ? [talkId] : null,
      orderBy: 'timestamp DESC',
    );
    return rows.map(AttendanceModel.fromMap).toList();
  }

  @override
  Future<AttendanceModel> updateStatus({
    required String attendanceId,
    required String newStatus,
  }) async {
    final db = await _dbHelper.database;
    final count = await db.update(
      AppConstants.tableAttendances,
      {'status': newStatus},
      where: 'id = ?',
      whereArgs: [attendanceId],
    );

    if (count == 0) {
      throw const CacheException('Registro de asistencia no encontrado');
    }

    final rows = await db.query(
      AppConstants.tableAttendances,
      where: 'id = ?',
      whereArgs: [attendanceId],
      limit: 1,
    );
    return AttendanceModel.fromMap(rows.first);
  }

  @override
  Future<int> markPendingAsSynced() async {
    final db = await _dbHelper.database;
    return db.update(
      AppConstants.tableAttendances,
      {'is_synced': 1},
      where: 'is_synced = 0',
    );
  }

  @override
  Future<int> countPendingSync() async {
    final db = await _dbHelper.database;
    final res = await db.rawQuery(
      'SELECT COUNT(*) FROM ${AppConstants.tableAttendances} WHERE is_synced = 0',
    );
    return Sqflite.firstIntValue(res) ?? 0;
  }
}
