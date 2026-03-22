import 'package:dio/dio.dart';
import 'api_client.dart';

class AuthApi {
  final ApiClient _apiClient;

  AuthApi({required ApiClient apiClient}) : _apiClient = apiClient;

  /// POST /auth/login — returns {access_token, refresh_token, must_change_password, user}
  Future<Map<String, dynamic>> login(String iin, String password) async {
    final response = await _apiClient.dio.post(
      '/auth/login',
      data: {'iin': iin, 'password': password},
    );
    return response.data as Map<String, dynamic>;
  }

  /// POST /auth/refresh — returns {access_token}
  Future<Map<String, dynamic>> refresh(String refreshToken) async {
    final response = await Dio().post(
      '${_apiClient.dio.options.baseUrl}/auth/refresh',
      data: {'refresh_token': refreshToken},
    );
    return response.data as Map<String, dynamic>;
  }

  /// POST /auth/change-password
  Future<void> changePassword(String oldPassword, String newPassword) async {
    await _apiClient.dio.post(
      '/auth/change-password',
      data: {
        'old_password': oldPassword,
        'new_password': newPassword,
      },
    );
  }

  /// GET /users/me — returns user profile
  Future<Map<String, dynamic>> getMe() async {
    final response = await _apiClient.dio.get('/users/me');
    return response.data as Map<String, dynamic>;
  }
}
