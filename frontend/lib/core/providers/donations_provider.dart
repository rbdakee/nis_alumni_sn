import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../api/donations_api.dart';
import '../models/donation.dart';

/// Filter by campaign type (null = all)
final campaignTypeProvider = StateProvider<String?>((ref) => null);

/// Donations API singleton
final donationsApiProvider = Provider<DonationsApi>((ref) {
  return DonationsApi(apiClient: ApiClient());
});

/// Donations state
class DonationsState {
  final List<DonationCampaign> campaigns;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final DonationCampaign? selectedCampaign;
  final Map<String, dynamic>? selectedCampaignStats;
  final List<Donation> myDonations;
  final bool isLoadingDetail;
  final bool isSubmitting;
  final String? error;

  const DonationsState({
    this.campaigns = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.selectedCampaign,
    this.selectedCampaignStats,
    this.myDonations = const [],
    this.isLoadingDetail = false,
    this.isSubmitting = false,
    this.error,
  });

  DonationsState copyWith({
    List<DonationCampaign>? campaigns,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    DonationCampaign? selectedCampaign,
    Map<String, dynamic>? selectedCampaignStats,
    List<Donation>? myDonations,
    bool? isLoadingDetail,
    bool? isSubmitting,
    String? error,
    bool clearSelected = false,
  }) {
    return DonationsState(
      campaigns: campaigns ?? this.campaigns,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      selectedCampaign:
          clearSelected ? null : (selectedCampaign ?? this.selectedCampaign),
      selectedCampaignStats: clearSelected
          ? null
          : (selectedCampaignStats ?? this.selectedCampaignStats),
      myDonations: myDonations ?? this.myDonations,
      isLoadingDetail: isLoadingDetail ?? this.isLoadingDetail,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error,
    );
  }
}

class DonationsNotifier extends StateNotifier<DonationsState> {
  final DonationsApi _api;
  final Ref _ref;

  DonationsNotifier(this._api, this._ref) : super(const DonationsState());

  Future<void> loadCampaigns({String? type}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final campaigns = await _api.getCampaigns(type: type);
      state = DonationsState(
        campaigns: campaigns,
        hasMore: campaigns.length >= 20,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Не удалось загрузить кампании',
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore) return;
    state = state.copyWith(isLoadingMore: true);
    try {
      final type = _ref.read(campaignTypeProvider);
      final more = await _api.getCampaigns(
        type: type,
        skip: state.campaigns.length,
      );
      state = state.copyWith(
        campaigns: [...state.campaigns, ...more],
        isLoadingMore: false,
        hasMore: more.length >= 20,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false);
    }
  }

  Future<void> loadCampaign(int id) async {
    state = state.copyWith(isLoadingDetail: true, clearSelected: true);
    try {
      final results = await Future.wait([
        _api.getCampaign(id),
        _api.getCampaignStats(id),
      ]);
      state = state.copyWith(
        selectedCampaign: results[0] as DonationCampaign,
        selectedCampaignStats: results[1] as Map<String, dynamic>,
        isLoadingDetail: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingDetail: false,
        error: 'Не удалось загрузить кампанию',
      );
    }
  }

  Future<bool> createCampaign({
    required String type,
    required String title,
    required String description,
    required int goalAmount,
    String? kaspiQrUrl,
    String? bankRequisites,
  }) async {
    state = state.copyWith(isSubmitting: true);
    try {
      final campaign = await _api.createCampaign(
        type: type,
        title: title,
        description: description,
        goalAmount: goalAmount,
        kaspiQrUrl: kaspiQrUrl,
        bankRequisites: bankRequisites,
      );
      state = state.copyWith(
        campaigns: [campaign, ...state.campaigns],
        isSubmitting: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isSubmitting: false);
      return false;
    }
  }

  Future<bool> donate({
    required int campaignId,
    required int amount,
    String? receiptUrl,
  }) async {
    state = state.copyWith(isSubmitting: true);
    try {
      await _api.createDonation(
        campaignId: campaignId,
        amount: amount,
        receiptUrl: receiptUrl,
      );
      // Reload campaign to update collected amount
      await loadCampaign(campaignId);
      state = state.copyWith(isSubmitting: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSubmitting: false);
      return false;
    }
  }

  Future<void> loadMyDonations() async {
    state = state.copyWith(isLoading: true);
    try {
      final donations = await _api.getMyDonations();
      state = state.copyWith(
        myDonations: donations,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Не удалось загрузить историю',
      );
    }
  }
}

final donationsProvider =
    StateNotifierProvider<DonationsNotifier, DonationsState>((ref) {
  final api = ref.watch(donationsApiProvider);
  return DonationsNotifier(api, ref);
});
