import '../models/donation.dart';
import 'api_client.dart';

class DonationsApi {
  final ApiClient _apiClient;

  DonationsApi({required ApiClient apiClient}) : _apiClient = apiClient;

  /// GET /donations/campaigns?type=X&skip=N&limit=N
  Future<List<DonationCampaign>> getCampaigns({
    String? type,
    int skip = 0,
    int limit = 20,
  }) async {
    final queryParams = <String, dynamic>{'skip': skip, 'limit': limit};
    if (type != null) {
      queryParams['type'] = type;
    }
    final response = await _apiClient.dio.get(
      '/donations/campaigns',
      queryParameters: queryParams,
    );
    final data = response.data;
    final list = data is List
        ? data
        : (data as Map<String, dynamic>)['items'] as List<dynamic>? ?? [];
    return list
        .map((e) => DonationCampaign.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET /donations/campaigns/{id}
  Future<DonationCampaign> getCampaign(int id) async {
    final response = await _apiClient.dio.get('/donations/campaigns/$id');
    return DonationCampaign.fromJson(response.data as Map<String, dynamic>);
  }

  /// GET /donations/campaigns/{id}/stats
  Future<Map<String, dynamic>> getCampaignStats(int id) async {
    final response = await _apiClient.dio.get('/donations/campaigns/$id/stats');
    return response.data as Map<String, dynamic>;
  }

  /// POST /donations/campaigns
  Future<DonationCampaign> createCampaign({
    required String type,
    required String title,
    required String description,
    required int goalAmount,
    String? kaspiQrUrl,
    String? bankRequisites,
  }) async {
    final data = <String, dynamic>{
      'type': type,
      'title': title,
      'description': description,
      'goal_amount': goalAmount,
    };
    if (kaspiQrUrl != null) data['kaspi_qr_url'] = kaspiQrUrl;
    if (bankRequisites != null) data['bank_requisites'] = bankRequisites;

    final response = await _apiClient.dio.post(
      '/donations/campaigns',
      data: data,
    );
    return DonationCampaign.fromJson(response.data as Map<String, dynamic>);
  }

  /// POST /donations
  Future<Donation> createDonation({
    required int campaignId,
    required int amount,
    String? receiptUrl,
  }) async {
    final data = <String, dynamic>{'campaign_id': campaignId, 'amount': amount};
    if (receiptUrl != null) data['receipt_url'] = receiptUrl;

    final response = await _apiClient.dio.post('/donations', data: data);
    return Donation.fromJson(response.data as Map<String, dynamic>);
  }

  /// GET /donations/my?skip=N&limit=N
  Future<List<Donation>> getMyDonations({int skip = 0, int limit = 20}) async {
    final response = await _apiClient.dio.get(
      '/donations/my',
      queryParameters: {'skip': skip, 'limit': limit},
    );
    final data = response.data;
    final list = data is List
        ? data
        : (data as Map<String, dynamic>)['items'] as List<dynamic>? ?? [];
    return list
        .map((e) => Donation.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
