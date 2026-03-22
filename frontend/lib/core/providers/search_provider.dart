import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/api_client.dart';
import '../api/search_api.dart';
import '../models/user.dart';

class SearchFilters {
  final int? graduationYear;
  final String? currentCity;
  final String? currentCountry;
  final String? university;
  final String? company;

  const SearchFilters({
    this.graduationYear,
    this.currentCity,
    this.currentCountry,
    this.university,
    this.company,
  });

  SearchFilters copyWith({
    int? graduationYear,
    String? currentCity,
    String? currentCountry,
    String? university,
    String? company,
    bool clearGraduationYear = false,
    bool clearCity = false,
    bool clearCountry = false,
    bool clearUniversity = false,
    bool clearCompany = false,
  }) {
    return SearchFilters(
      graduationYear:
          clearGraduationYear ? null : (graduationYear ?? this.graduationYear),
      currentCity: clearCity ? null : (currentCity ?? this.currentCity),
      currentCountry:
          clearCountry ? null : (currentCountry ?? this.currentCountry),
      university: clearUniversity ? null : (university ?? this.university),
      company: clearCompany ? null : (company ?? this.company),
    );
  }

  bool get hasAny =>
      graduationYear != null ||
      (currentCity != null && currentCity!.isNotEmpty) ||
      (currentCountry != null && currentCountry!.isNotEmpty) ||
      (university != null && university!.isNotEmpty) ||
      (company != null && company!.isNotEmpty);

  int get activeCount {
    int count = 0;
    if (graduationYear != null) count++;
    if (currentCity != null && currentCity!.isNotEmpty) count++;
    if (currentCountry != null && currentCountry!.isNotEmpty) count++;
    if (university != null && university!.isNotEmpty) count++;
    if (company != null && company!.isNotEmpty) count++;
    return count;
  }
}

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchFiltersProvider =
    StateProvider<SearchFilters>((ref) => const SearchFilters());

final searchResultsProvider = FutureProvider<List<User>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  final filters = ref.watch(searchFiltersProvider);

  if (query.isEmpty && !filters.hasAny) {
    return [];
  }

  final api = SearchApi(apiClient: ApiClient());

  return api.searchAlumni(
    q: query.isNotEmpty ? query : null,
    graduationYear: filters.graduationYear,
    currentCity: filters.currentCity,
    currentCountry: filters.currentCountry,
    university: filters.university,
    company: filters.company,
  );
});
