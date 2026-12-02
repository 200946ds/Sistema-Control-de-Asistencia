import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sistema_control_de_asistencia/core/constants/app_constants.dart';
import 'package:sistema_control_de_asistencia/core/di/injection.dart';
import 'package:sistema_control_de_asistencia/features/auth/domain/entities/user.dart';
import 'package:sistema_control_de_asistencia/features/auth/domain/repositories/auth_repository.dart';
import 'package:sistema_control_de_asistencia/features/auth/domain/usecases/login_usecase.dart';
import 'package:sistema_control_de_asistencia/features/auth/domain/usecases/register_usecase.dart';

class AuthState {
  final User? user;
  final bool isLoading;
  final String? errorMessage;
  final bool isInitialized;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.errorMessage,
    this.isInitialized = false,
  });

  AuthState copyWith({
    User? user,
    bool clearUser = false,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool? isInitialized,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final AuthRepository _authRepository;

  AuthNotifier({
    required this._loginUseCase,
    required this._registerUseCase,
    required this._authRepository,
  }) : super(const AuthState()) {
    checkSession();
  }

  Future<void> checkSession() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _authRepository.getCurrentUser();
    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        isInitialized: true,
        clearUser: true,
      ),
      (user) => state = state.copyWith(
        isLoading: false,
        isInitialized: true,
        user: user,
        clearUser: user == null,
      ),
    );
  }

  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _loginUseCase(
      identifier: identifier,
      password: password,
    );

    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
        return false;
      },
      (user) {
        state = state.copyWith(
          isLoading: false,
          user: user,
          isInitialized: true,
          clearError: true,
        );
        return true;
      },
    );
  }

  Future<bool> register({
    required String universityCode,
    required String fullName,
    required String email,
    required String password,
    required String career,
    String role = AppConstants.roleStudent,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _registerUseCase(
      universityCode: universityCode,
      fullName: fullName,
      email: email,
      password: password,
      career: career,
      role: role,
    );

    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
        return false;
      },
      (user) {
        state = state.copyWith(
          isLoading: false,
          user: user,
          isInitialized: true,
          clearError: true,
        );
        return true;
      },
    );
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    await _authRepository.logout();
    state = const AuthState(isInitialized: true);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    loginUseCase: ref.watch(loginUseCaseProvider),
    registerUseCase: ref.watch(registerUseCaseProvider),
    authRepository: ref.watch(authRepositoryProvider),
  );
});
