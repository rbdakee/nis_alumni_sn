import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/api_client.dart';
import '../api/profile_api.dart';
import '../models/user.dart';
import '../models/education.dart';
import '../models/work_experience.dart';

class ProfileState {
  final User? user;
  final List<Education> educations;
  final List<WorkExperience> workExperiences;
  final bool isLoading;
  final String? error;

  const ProfileState({
    this.user,
    this.educations = const [],
    this.workExperiences = const [],
    this.isLoading = false,
    this.error,
  });

  ProfileState copyWith({
    User? user,
    List<Education>? educations,
    List<WorkExperience>? workExperiences,
    bool? isLoading,
    String? error,
  }) {
    return ProfileState(
      user: user ?? this.user,
      educations: educations ?? this.educations,
      workExperiences: workExperiences ?? this.workExperiences,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  final ProfileApi _profileApi;

  ProfileNotifier({ProfileApi? profileApi})
      : _profileApi = profileApi ?? ProfileApi(apiClient: ApiClient()),
        super(const ProfileState());

  Future<void> fetchProfile() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _profileApi.getMe();
      final user = User.fromJson(data);
      final educations = (data['educations'] as List<dynamic>?)
              ?.map((e) => Education.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      final workExperiences = (data['work_experiences'] as List<dynamic>?)
              ?.map((e) => WorkExperience.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      state = state.copyWith(
        user: user,
        educations: educations,
        workExperiences: workExperiences,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Не удалось загрузить профиль',
      );
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _profileApi.updateProfile(data);
      await fetchProfile();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Не удалось обновить профиль',
      );
    }
  }

  Future<void> addEducation(Map<String, dynamic> data) async {
    try {
      await _profileApi.addEducation(data);
      await fetchProfile();
    } catch (e) {
      state = state.copyWith(error: 'Не удалось добавить образование');
    }
  }

  Future<void> updateEducation(int id, Map<String, dynamic> data) async {
    try {
      await _profileApi.updateEducation(id, data);
      await fetchProfile();
    } catch (e) {
      state = state.copyWith(error: 'Не удалось обновить образование');
    }
  }

  Future<void> deleteEducation(int id) async {
    try {
      await _profileApi.deleteEducation(id);
      await fetchProfile();
    } catch (e) {
      state = state.copyWith(error: 'Не удалось удалить образование');
    }
  }

  Future<void> addWorkExperience(Map<String, dynamic> data) async {
    try {
      await _profileApi.addWorkExperience(data);
      await fetchProfile();
    } catch (e) {
      state = state.copyWith(error: 'Не удалось добавить опыт работы');
    }
  }

  Future<void> updateWorkExperience(int id, Map<String, dynamic> data) async {
    try {
      await _profileApi.updateWorkExperience(id, data);
      await fetchProfile();
    } catch (e) {
      state = state.copyWith(error: 'Не удалось обновить опыт работы');
    }
  }

  Future<void> deleteWorkExperience(int id) async {
    try {
      await _profileApi.deleteWorkExperience(id);
      await fetchProfile();
    } catch (e) {
      state = state.copyWith(error: 'Не удалось удалить опыт работы');
    }
  }
}

final profileProvider =
    StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  return ProfileNotifier();
});

/// Provider for viewing another alumni's profile by ID
final alumniProfileProvider =
    FutureProvider.family<Map<String, dynamic>, int>((ref, id) async {
  final api = ProfileApi(apiClient: ApiClient());
  return api.getUserById(id);
});
