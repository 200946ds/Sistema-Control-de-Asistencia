import 'package:sistema_control_de_asistencia/core/errors/exceptions.dart';

/// Parser CSV ligero y robusto compatible con comillas RFC 4180 y saltos CRLF/LF.
class CsvParser {
  CsvParser._();

  /// Convierte el contenido CSV en una lista de mapas usando la primera fila como encabezados.
  static List<Map<String, String>> parseToMaps(String csvContent) {
    final normalized = csvContent.trim();
    if (normalized.isEmpty) {
      throw const CsvParseException('El archivo CSV está vacío');
    }

    final rows = parseRows(normalized);
    if (rows.length < 2) {
      throw const CsvParseException(
        'El CSV debe contener encabezados y al menos una fila de datos',
      );
    }

    final headers = rows.first.map((h) => h.trim().toLowerCase()).toList();
    final results = <Map<String, String>>[];

    for (var i = 1; i < rows.length; i++) {
      final row = rows[i];
      if (row.every((cell) => cell.trim().isEmpty)) continue;

      final map = <String, String>{};
      for (var j = 0; j < headers.length; j++) {
        final value = j < row.length ? row[j].trim() : '';
        map[headers[j]] = value;
      }
      results.add(map);
    }

    return results;
  }

  /// Parsea texto CSV en filas y columnas respetando campos entrecomillados.
  static List<List<String>> parseRows(String input) {
    final rows = <List<String>>[];
    var currentRow = <String>[];
    final currentField = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < input.length; i++) {
      final char = input[i];

      if (char == '"') {
        if (inQuotes && i + 1 < input.length && input[i + 1] == '"') {
          currentField.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (char == ',' && !inQuotes) {
        currentRow.add(currentField.toString());
        currentField.clear();
      } else if ((char == '\n' || char == '\r') && !inQuotes) {
        if (char == '\r' && i + 1 < input.length && input[i + 1] == '\n') {
          i++;
        }
        currentRow.add(currentField.toString());
        currentField.clear();
        if (currentRow.any((c) => c.isNotEmpty)) {
          rows.add(currentRow);
        }
        currentRow = <String>[];
      } else {
        currentField.write(char);
      }
    }

    if (currentField.isNotEmpty || currentRow.isNotEmpty) {
      currentRow.add(currentField.toString());
      if (currentRow.any((c) => c.isNotEmpty)) {
        rows.add(currentRow);
      }
    }

    return rows;
  }
}
