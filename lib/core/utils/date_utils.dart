import 'package:intl/intl.dart';

/// Utilidades para formateo y análisis de fechas y horas de charlas y asistencias.
class AppDateUtils {
  AppDateUtils._();

  static String formatDate(String isoDate) {
    try {
      final parsed = DateTime.parse(isoDate);
      return DateFormat('dd/MM/yyyy').format(parsed);
    } catch (_) {
      return isoDate;
    }
  }

  static String formatDateTime(DateTime dateTime) {
    return DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
  }

  static String formatTimeRange(String start, String end) {
    return '$start - $end';
  }

  static String todayIsoDate() {
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }
}
