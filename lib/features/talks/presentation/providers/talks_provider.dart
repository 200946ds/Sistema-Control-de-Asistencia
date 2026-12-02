import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sistema_control_de_asistencia/core/di/injection.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/entities/talk.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/repositories/talks_repository.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/usecases/create_talk_usecase.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/usecases/get_talks_usecase.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/usecases/load_csv_talks_usecase.dart';

class TalksState {
  final List<Talk> talks;
  final bool isLoading;
  final String selectedArea;
  final String? selectedDate;
  final String searchQuery;
  final String? errorMessage;

  const TalksState({
    this.talks = const [],
    this.isLoading = false,
    this.selectedArea = 'Todas',
    this.selectedDate,
    this.searchQuery = '',
    this.errorMessage,
  });

  TalksState copyWith({
    List<Talk>? talks,
    bool? isLoading,
    String? selectedArea,
    String? selectedDate,
    bool clearDate = false,
    String? searchQuery,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TalksState(
      talks: talks ?? this.talks,
      isLoading: isLoading ?? this.isLoading,
      selectedArea: selectedArea ?? this.selectedArea,
      selectedDate: clearDate ? null : (selectedDate ?? this.selectedDate),
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class TalksNotifier extends StateNotifier<TalksState> {
  final GetTalksUseCase _getTalksUseCase;
  final CreateTalkUseCase _createTalkUseCase;
  final LoadCsvTalksUseCase _loadCsvTalksUseCase;
  final TalksRepository _talksRepository;

  TalksNotifier({
    required this._getTalksUseCase,
    required this._createTalkUseCase,
    required this._loadCsvTalksUseCase,
    required this._talksRepository,
  }) : super(const TalksState()) {
    initializeTalks();
  }

  Future<void> initializeTalks() async {
    state = state.copyWith(isLoading: true, clearError: true);
    await _loadCsvTalksUseCase(forceReload: false);
    await fetchTalks();
  }

  Future<void> fetchTalks() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _getTalksUseCase(
      area: state.selectedArea,
      date: state.selectedDate,
      query: state.searchQuery,
    );

    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
      ),
      (talks) => state = state.copyWith(
        isLoading: false,
        talks: talks,
      ),
    );
  }

  Future<void> setAreaFilter(String area) async {
    state = state.copyWith(selectedArea: area);
    await fetchTalks();
  }

  Future<void> setDateFilter(String? date) async {
    state = state.copyWith(
      selectedDate: date,
      clearDate: date == null || date.isEmpty,
    );
    await fetchTalks();
  }

  Future<void> setSearchQuery(String query) async {
    state = state.copyWith(searchQuery: query);
    await fetchTalks();
  }

  Future<bool> saveTalk(Talk talk, {bool isEdit = false}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _createTalkUseCase(talk, isEdit: isEdit);
    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
        return false;
      },
      (_) async {
        await fetchTalks();
        return true;
      },
    );
  }

  Future<int?> reloadCsvFromAsset() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _loadCsvTalksUseCase(forceReload: true);
    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
        return null;
      },
      (count) async {
        await fetchTalks();
        return count;
      },
    );
  }

  Future<int?> importCsvContent(String csvContent) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _loadCsvTalksUseCase.importFromContent(csvContent);
    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
        return null;
      },
      (count) async {
        await fetchTalks();
        return count;
      },
    );
  }

  Future<Talk?> regenerateQrToken(String talkId) async {
    final result = await _talksRepository.regenerateQrToken(talkId);
    return result.fold(
      (failure) {
        state = state.copyWith(errorMessage: failure.message);
        return null;
      },
      (updated) {
        final updatedList = state.talks
            .map((t) => t.id == updated.id ? updated : t)
            .toList();
        state = state.copyWith(talks: updatedList);
        return updated;
      },
    );
  }

  Future<Talk?> toggleBluetoothBroadcast({
    required String talkId,
    required bool active,
  }) async {
    final result = await _talksRepository.toggleBluetoothBroadcast(
      talkId: talkId,
      active: active,
    );
    return result.fold(
      (failure) {
        state = state.copyWith(errorMessage: failure.message);
        return null;
      },
      (updated) {
        final updatedList = state.talks
            .map((t) => t.id == updated.id ? updated : t)
            .toList();
        state = state.copyWith(talks: updatedList);
        return updated;
      },
    );
  }
}

final talksProvider = StateNotifierProvider<TalksNotifier, TalksState>((ref) {
  return TalksNotifier(
    getTalksUseCase: ref.watch(getTalksUseCaseProvider),
    createTalkUseCase: ref.watch(createTalkUseCaseProvider),
    loadCsvTalksUseCase: ref.watch(loadCsvTalksUseCaseProvider),
    talksRepository: ref.watch(talksRepositoryProvider),
  );
});
