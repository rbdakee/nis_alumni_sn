import '../models/contact_request.dart';
import 'api_client.dart';

class ContactsApi {
  final ApiClient _apiClient;

  ContactsApi({required ApiClient apiClient}) : _apiClient = apiClient;

  /// GET /contacts/inbox
  Future<List<ContactRequest>> getInbox({int skip = 0, int limit = 20}) async {
    final response = await _apiClient.dio.get(
      '/contacts/inbox',
      queryParameters: {'skip': skip, 'limit': limit},
    );
    final data = response.data;
    final list = data is List
        ? data
        : (data as Map<String, dynamic>)['items'] as List<dynamic>? ?? [];
    return list
        .map((e) => ContactRequest.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET /contacts/sent
  Future<List<ContactRequest>> getSent({int skip = 0, int limit = 20}) async {
    final response = await _apiClient.dio.get(
      '/contacts/sent',
      queryParameters: {'skip': skip, 'limit': limit},
    );
    final data = response.data;
    final list = data is List
        ? data
        : (data as Map<String, dynamic>)['items'] as List<dynamic>? ?? [];
    return list
        .map((e) => ContactRequest.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// POST /contacts
  Future<ContactRequest> createContact({
    int? toUserId,
    required String category,
    required String subject,
    required String message,
  }) async {
    final data = <String, dynamic>{
      'category': category,
      'subject': subject,
      'message': message,
    };
    if (toUserId != null) {
      data['to_user_id'] = toUserId;
    }
    final response = await _apiClient.dio.post('/contacts', data: data);
    return ContactRequest.fromJson(response.data as Map<String, dynamic>);
  }

  /// PATCH /contacts/{id}
  Future<void> updateStatus(int id, String status) async {
    await _apiClient.dio.patch('/contacts/$id', data: {'status': status});
  }
}
