import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user.dart';
import '../api/api_client.dart';
import '../api/auth_api.dart';
import '../api/token_service.dart';

class AuthState {
  final bool isLoggedIn;
  final bool isLoading;
  final User? user;
  final String? error;
  final bool mustChangePassword;

  const AuthState({
    this.isLoggedIn = false,
    this.isLoading = false,
    this.user,
    this.error,
    this.mustChangePassword = false,
  });

  AuthState copyWith({
    bool? isLoggedIn,
    bool? isLoading,
    User? user,
    String? error,
    bool? mustChangePassword,
  }) {
    return AuthState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      error: error,
      mustChangePassword: mustChangePassword ?? this.mustChangePassword,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final TokenService _tokenService;
  final AuthApi _authApi;

  AuthNotifier({
    TokenService? tokenService,
    AuthApi? authApi,
  })  : _tokenService = tokenService ?? TokenService(),
        _authApi = authApi ??
            AuthApi(apiClient: ApiClient(tokenService: tokenService ?? TokenService())),
        super(const AuthState());

  Future<void> checkAuth() async {
    final hasTokens = await _tokenService.hasTokens();
    if (hasTokens) {
      try {
        final userData = await _authApi.getMe();
        final user = User.fromJson(userData);
        state = state.copyWith(isLoggedIn: true, user: user);
      } catch (_) {
        await _tokenService.clearTokens();
        state = const AuthState();
      }
    }
  }

  Future<void> login(String iin, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _authApi.login(iin, password);

      await _tokenService.saveTokens(
        accessToken: data['access_token'] as String,
        refreshToken: data['refresh_token'] as String,
      );

      final mustChange = data['must_change_password'] as bool? ?? false;

      User? user;
      if (data.containsKey('user') && data['user'] != null) {
        user = User.fromJson(data['user'] as Map<String, dynamic>);
      }

      state = state.copyWith(
        isLoggedIn: true,
        isLoading: false,
        mustChangePassword: mustChange,
        user: user,
      );
    } on DioException catch (e) {
      final message = _extractErrorMessage(e);
      state = state.copyWith(isLoading: false, error: message);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Произошла ошибка. Попробуйте снова.');
    }
  }

  Future<void> changePassword(String oldPassword, String newPassword) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _authApi.changePassword(oldPassword, newPassword);
      state = state.copyWith(
        isLoading: false,
        mustChangePassword: false,
      );
    } on DioException catch (e) {
      final message = _extractErrorMessage(e);
      state = state.copyWith(isLoading: false, error: message);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Произошла ошибка. Попробуйте снова.');
    }
  }

  Future<void> logout() async {
    await _tokenService.clearTokens();
    state = const AuthState();
  }

  String _extractErrorMessage(DioException e) {
    if (e.response?.data is Map<String, dynamic>) {
      final detail = (e.response!.data as Map<String, dynamic>)['detail'];
      if (detail is String) return detail;
    }
    if (e.response?.statusCode == 401) {
      return 'Неверный ИИН или пароль';
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.connectionError) {
      return 'Нет соединения с сервером';
    }
    return 'Произошла ошибка. Попробуйте снова.';
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);
