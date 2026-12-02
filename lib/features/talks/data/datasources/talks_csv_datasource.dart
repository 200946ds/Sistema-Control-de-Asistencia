import 'package:flutter/services.dart' show rootBundle;
import 'package:sistema_control_de_asistencia/core/constants/app_constants.dart';
import 'package:sistema_control_de_asistencia/core/errors/exceptions.dart';
import 'package:sistema_control_de_asistencia/core/utils/csv_parser.dart';
import 'package:sistema_control_de_asistencia/features/talks/data/models/talk_model.dart';
import 'package:uuid/uuid.dart';

abstract class TalksCsvDataSource {
  Future<List<TalkModel>> loadFromAsset();
  List<TalkModel> parseCsvString(String csvContent);
}

class TalksCsvDataSourceImpl implements TalksCsvDataSource {
  final Uuid _uuid;

  TalksCsvDataSourceImpl({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  @override
  Future<List<TalkModel>> loadFromAsset() async {
    try {
      final csvString = await rootBundle.loadString(AppConstants.talksCsvAsset);
      return parseCsvString(csvString);
    } on CsvParseException {
      rethrow;
    } catch (e) {
      throw CsvParseException('No se pudo cargar ${AppConstants.talksCsvAsset}: $e');
    }
  }

  @override
  List<TalkModel> parseCsvString(String csvContent) {
    final rows = CsvParser.parseToMaps(csvContent);
    return rows.map((row) {
      final token = _uuid.v4().substring(0, 8).toUpperCase();
      final fallbackId = 'CH-${_uuid.v4().substring(0, 5).toUpperCase()}';
      return TalkModel.fromCsvRow(
        row,
        generatedToken: token,
        fallbackId: fallbackId,
      );
    }).toList();
  }
}
