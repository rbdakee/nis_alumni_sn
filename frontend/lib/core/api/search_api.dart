import 'api_client.dart';
import '../models/user.dart';

class SearchApi {
  final ApiClient _apiClient;

  SearchApi({required ApiClient apiClient}) : _apiClient = apiClient;

  /// GET /users/search — search alumni with filters
  Future<List<User>> searchAlumni({
    String? q,
    int? graduationYear,
    String? currentCity,
    String? currentCountry,
    String? university,
    String? company,
    int skip = 0,
    int limit = 20,
  }) async {
    final queryParams = <String, dynamic>{'skip': skip, 'limit': limit};
    if (q != null && q.isNotEmpty) queryParams['q'] = q;
    if (graduationYear != null) queryParams['graduation_year'] = graduationYear;
    if (currentCity != null && currentCity.isNotEmpty) {
      queryParams['current_city'] = currentCity;
    }
    if (currentCountry != null && currentCountry.isNotEmpty) {
      queryParams['current_country'] = currentCountry;
    }
    if (university != null && university.isNotEmpty) {
      queryParams['university'] = university;
    }
    if (company != null && company.isNotEmpty) {
      queryParams['company'] = company;
    }

    final response = await _apiClient.dio.get(
      '/users/search',
      queryParameters: queryParams,
    );

    final List<dynamic> data = response.data is List
        ? response.data as List<dynamic>
        : (response.data as Map<String, dynamic>)['items'] as List<dynamic>? ??
              [];

    return data.map((json) {
      final item = Map<String, dynamic>.from(json as Map<String, dynamic>);
      // /users/search returns UserBrief; fill fields required by User model.
      item.putIfAbsent('iin', () => '');
      item.putIfAbsent('role', () => 'alumni');
      item.putIfAbsent('is_active', () => true);
      item.putIfAbsent('middle_name', () => null);
      item.putIfAbsent('class_letter', () => null);
      item.putIfAbsent('email', () => null);
      item.putIfAbsent('phone', () => null);
      item.putIfAbsent('whatsapp', () => null);
      item.putIfAbsent('avatar_url', () => null);
      item.putIfAbsent('current_city', () => null);
      item.putIfAbsent('current_country', () => null);
      item.putIfAbsent('bio', () => null);
      item.putIfAbsent('salary_range_min', () => null);
      item.putIfAbsent('salary_range_max', () => null);
      item.putIfAbsent('linkedin_url', () => null);
      item.putIfAbsent('telegram', () => null);
      item.putIfAbsent('instagram', () => null);
      return User.fromJson(item);
    }).toList();
  }
}
