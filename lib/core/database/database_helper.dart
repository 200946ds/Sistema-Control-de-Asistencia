import 'package:path/path.dart';
import 'package:sistema_control_de_asistencia/core/constants/app_constants.dart';
import 'package:sqflite/sqflite.dart';

/// Helper centralizado para la base de datos SQLite local (Offline-First).
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.databaseName);

    return openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${AppConstants.tableUsers} (
        id TEXT PRIMARY KEY,
        university_code TEXT NOT NULL UNIQUE,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL,
        career TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${AppConstants.tableTalks} (
        id TEXT PRIMARY KEY,
        titulo TEXT NOT NULL,
        ponente TEXT NOT NULL,
        area TEXT NOT NULL,
        fecha TEXT NOT NULL,
        hora_inicio TEXT NOT NULL,
        hora_fin TEXT NOT NULL,
        lugar TEXT NOT NULL,
        duracion_horas REAL NOT NULL,
        descripcion TEXT NOT NULL,
        estado TEXT NOT NULL,
        qr_token TEXT NOT NULL,
        bluetooth_active INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE ${AppConstants.tableAttendances} (
        id TEXT PRIMARY KEY,
        talk_id TEXT NOT NULL,
        talk_title TEXT NOT NULL,
        talk_area TEXT NOT NULL,
        talk_hours REAL NOT NULL,
        student_id TEXT NOT NULL,
        student_code TEXT NOT NULL,
        student_name TEXT NOT NULL,
        method TEXT NOT NULL,
        status TEXT NOT NULL,
        voucher_path TEXT,
        voucher_name TEXT,
        notes TEXT,
        timestamp TEXT NOT NULL,
        is_synced INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (talk_id) REFERENCES ${AppConstants.tableTalks} (id) ON DELETE CASCADE
      )
    ''');

    // Usuarios iniciales de prueba (Docente/Admin y Estudiante)
    final now = DateTime.now().toIso8601String();
    await db.insert(AppConstants.tableUsers, {
      'id': 'admin-001',
      'university_code': 'DOC-001',
      'full_name': 'Dr. Carlos Quispe (Docente)',
      'email': 'admin@unsaac.edu.pe',
      'password': 'admin123',
      'role': AppConstants.roleAdmin,
      'career': 'Ingeniería Informática y de Sistemas',
      'created_at': now,
    });

    await db.insert(AppConstants.tableUsers, {
      'id': 'est-001',
      'university_code': '201234',
      'full_name': 'Ana María Condori',
      'email': '201234@unsaac.edu.pe',
      'password': '123456',
      'role': AppConstants.roleStudent,
      'career': 'Ingeniería Informática y de Sistemas',
      'created_at': now,
    });
  }
}
