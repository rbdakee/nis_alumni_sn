import 'api_client.dart';

class ProfileApi {
  final ApiClient _apiClient;

  ProfileApi({required ApiClient apiClient}) : _apiClient = apiClient;

  /// GET /users/me
  Future<Map<String, dynamic>> getMe() async {
    final response = await _apiClient.dio.get('/users/me');
    return response.data as Map<String, dynamic>;
  }

  /// PATCH /users/me
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final response = await _apiClient.dio.patch('/users/me', data: data);
    return response.data as Map<String, dynamic>;
  }

  /// GET /users/{id}
  Future<Map<String, dynamic>> getUserById(int id) async {
    final response = await _apiClient.dio.get('/users/$id');
    return response.data as Map<String, dynamic>;
  }

  // --- Educations ---

  /// POST /users/me/educations
  Future<Map<String, dynamic>> addEducation(Map<String, dynamic> data) async {
    final response =
        await _apiClient.dio.post('/users/me/educations', data: data);
    return response.data as Map<String, dynamic>;
  }

  /// PATCH /users/me/educations/{id}
  Future<Map<String, dynamic>> updateEducation(
      int id, Map<String, dynamic> data) async {
    final response =
        await _apiClient.dio.patch('/users/me/educations/$id', data: data);
    return response.data as Map<String, dynamic>;
  }

  /// DELETE /users/me/educations/{id}
  Future<void> deleteEducation(int id) async {
    await _apiClient.dio.delete('/users/me/educations/$id');
  }

  // --- Work Experiences ---

  /// POST /users/me/work-experiences
  Future<Map<String, dynamic>> addWorkExperience(
      Map<String, dynamic> data) async {
    final response =
        await _apiClient.dio.post('/users/me/work-experiences', data: data);
    return response.data as Map<String, dynamic>;
  }

  /// PATCH /users/me/work-experiences/{id}
  Future<Map<String, dynamic>> updateWorkExperience(
      int id, Map<String, dynamic> data) async {
    final response = await _apiClient.dio
        .patch('/users/me/work-experiences/$id', data: data);
    return response.data as Map<String, dynamic>;
  }

  /// DELETE /users/me/work-experiences/{id}
  Future<void> deleteWorkExperience(int id) async {
    await _apiClient.dio.delete('/users/me/work-experiences/$id');
  }

  // --- QR ---

  /// GET /qr/my
  Future<Map<String, dynamic>> getMyQr() async {
    final response = await _apiClient.dio.get('/qr/my');
    return response.data as Map<String, dynamic>;
  }
}
