/// Constantes globales de la aplicación UNSAAC - Control de Asistencia.
class AppConstants {
  AppConstants._();

  static const String appName = 'Asistencia UNSAAC';
  static const String appSubtitle =
      'Escuela Profesional de Ingeniería Informática y de Sistemas';

  // Base de datos SQLite
  static const String databaseName = 'unsaac_asistencia.db';
  static const int databaseVersion = 1;

  // Tablas SQLite
  static const String tableUsers = 'users';
  static const String tableTalks = 'talks';
  static const String tableAttendances = 'attendances';

  // SharedPreferences Keys
  static const String prefCurrentUserId = 'current_user_id';
  static const String prefSimulatedOffline = 'simulated_offline_mode';
  static const String prefCsvSeeded = 'csv_talks_seeded_v1';

  // Assets
  static const String talksCsvAsset = 'assets/charlas_cc_unsaac.csv';

  // Roles
  static const String roleAdmin = 'admin';
  static const String roleStudent = 'student';

  // Estados de asistencia
  static const String statusValidated = 'validado';
  static const String statusPending = 'pendiente';
  static const String statusRejected = 'rechazado';

  // Métodos de registro
  static const String methodQr = 'qr';
  static const String methodVoucher = 'comprobante';
  static const String methodBluetooth = 'bluetooth';

  // Áreas temáticas por defecto
  static const List<String> talkAreas = [
    'Todas',
    'Inteligencia Artificial',
    'Ingeniería de Software',
    'Ciberseguridad',
    'Computación Gráfica',
    'Sistemas Distribuidos',
  ];

  // Prefijo QR institucional para validar códigos generados por la app
  static const String qrPrefix = 'UNSAAC_ASISTENCIA';
}
