import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sistema_control_de_asistencia/core/di/injection.dart';
import 'package:sistema_control_de_asistencia/core/utils/csv_parser.dart';
import 'package:sistema_control_de_asistencia/features/auth/presentation/pages/login_page.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/entities/talk.dart';

void main() {
  test('CsvParser parses talks CSV rows with quotes properly', () {
    const sampleCsv = '''
id,titulo,ponente,area,duracion_horas
CH-001,"IA Generativa, Agentes y LLMs",Dr. Quispe,Inteligencia Artificial,2.0
CH-002,Clean Architecture en Flutter,Ing. Huaman,Ingeniería de Software,1.5
''';
    final rows = CsvParser.parseToMaps(sampleCsv);
    expect(rows.length, 2);
    expect(rows[0]['titulo'], 'IA Generativa, Agentes y LLMs');
    expect(rows[1]['area'], 'Ingeniería de Software');
  });

  test('Talk generates expected QR payload format', () {
    const talk = Talk(
      id: 'CH-001',
      titulo: 'Charla Test',
      ponente: 'Ponente',
      area: 'IA',
      fecha: '2026-12-02',
      horaInicio: '09:00',
      horaFin: '11:00',
      lugar: 'Paraninfo',
      duracionHoras: 2.0,
      descripcion: 'Desc',
      estado: 'programada',
      qrToken: 'ABCD1234',
    );
    expect(talk.qrPayload, 'UNSAAC_ASISTENCIA|CH-001|ABCD1234');
  });

  testWidgets('LoginPage renders institutional title and quick demo buttons', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const MaterialApp(
          home: LoginPage(),
        ),
      ),
    );

    expect(find.text('Control de Asistencia UNSAAC'), findsOneWidget);
    expect(find.text('Iniciar Sesión'), findsOneWidget);
    expect(find.text('Docente / Admin'), findsOneWidget);
    expect(find.text('Estudiante'), findsOneWidget);
  });
}
