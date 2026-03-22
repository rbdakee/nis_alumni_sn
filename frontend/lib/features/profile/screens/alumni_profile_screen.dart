import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../app/theme.dart';
import '../../../core/models/user.dart';
import '../../../core/models/education.dart';
import '../../../core/models/work_experience.dart';
import '../../../core/providers/profile_provider.dart';
import 'package:go_router/go_router.dart';

class AlumniProfileScreen extends ConsumerWidget {
  final String userId;

  const AlumniProfileScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = int.tryParse(userId);
    if (id == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Профиль выпускника')),
        body: const Center(child: Text('Неверный ID')),
      );
    }

    final asyncProfile = ref.watch(alumniProfileProvider(id));

    return Scaffold(
      appBar: AppBar(title: const Text('Профиль выпускника')),
      body: asyncProfile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Не удалось загрузить профиль',
                  style: TextStyle(color: NisColors.textSecondary)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(alumniProfileProvider(id)),
                child: const Text('Повторить'),
              ),
            ],
          ),
        ),
        data: (data) {
          final user = User.fromJson(data);
          final educations = (data['educations'] as List<dynamic>?)
                  ?.map(
                      (e) => Education.fromJson(e as Map<String, dynamic>))
                  .toList() ??
              [];
          final workExperiences = (data['work_experiences'] as List<dynamic>?)
                  ?.map((e) =>
                      WorkExperience.fromJson(e as Map<String, dynamic>))
                  .toList() ??
              [];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildHeader(user),
              if (user.bio != null && user.bio!.isNotEmpty) ...[
                const SizedBox(height: 16),
                _buildBioSection(user.bio!),
              ],
              const SizedBox(height: 16),
              _buildContactInfo(user),
              const SizedBox(height: 16),
              _buildEducationSection(educations),
              const SizedBox(height: 16),
              _buildWorkSection(workExperiences),
              const SizedBox(height: 24),
              _buildActionButtons(context),
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(User user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 48,
              backgroundColor: NisColors.primaryLight,
              backgroundImage: user.avatarUrl != null
                  ? CachedNetworkImageProvider(user.avatarUrl!)
                  : null,
              child: user.avatarUrl == null
                  ? const Icon(Icons.person_outlined,
                      size: 48, color: NisColors.primary)
                  : null,
            ),
            const SizedBox(height: 12),
            Text(
              '${user.firstName} ${user.lastName}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: NisColors.textPrimary,
              ),
            ),
            if (user.middleName != null && user.middleName!.isNotEmpty)
              Text(user.middleName!,
                  style: const TextStyle(
                      fontSize: 14, color: NisColors.textSecondary)),
            const SizedBox(height: 4),
            Text(
              'Выпуск ${user.graduationYear}${user.classLetter != null ? ' ${user.classLetter}' : ''}',
              style: const TextStyle(
                fontSize: 15,
                color: NisColors.secondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (user.currentCity != null || user.currentCountry != null) ...[
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.location_on_outlined,
                      size: 16, color: NisColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    [user.currentCity, user.currentCountry]
                        .where((e) => e != null && e.isNotEmpty)
                        .join(', '),
                    style: const TextStyle(
                        fontSize: 14, color: NisColors.textSecondary),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBioSection(String bio) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('О себе',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: NisColors.secondary)),
            const SizedBox(height: 8),
            Text(bio, style: const TextStyle(fontSize: 14, height: 1.5)),
          ],
        ),
      ),
    );
  }

  Widget _buildContactInfo(User user) {
    final items = <Widget>[];

    void addItem(IconData icon, String? value) {
      if (value != null && value.isNotEmpty) {
        items.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Icon(icon, size: 20, color: NisColors.textSecondary),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(value,
                      style: const TextStyle(fontSize: 14),
                      overflow: TextOverflow.ellipsis)),
            ],
          ),
        ));
      }
    }

    addItem(Icons.email_outlined, user.email);
    addItem(Icons.phone_outlined, user.phone);
    addItem(Icons.chat_outlined, user.whatsapp);
    addItem(Icons.send_outlined, user.telegram);
    addItem(Icons.camera_alt_outlined, user.instagram);
    addItem(Icons.link_outlined, user.linkedinUrl);

    if (items.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Контакты',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: NisColors.secondary)),
            const SizedBox(height: 8),
            ...items,
          ],
        ),
      ),
    );
  }

  Widget _buildEducationSection(List<Education> educations) {
    final degreeLabels = {
      'bachelor': 'Бакалавриат',
      'master': 'Магистратура',
      'phd': 'Докторантура',
      'other': 'Другое',
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Образование',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: NisColors.secondary)),
            if (educations.isEmpty)
              const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Не указано',
                      style: TextStyle(color: NisColors.textSecondary)))
            else
              ...educations.map((edu) {
                final years = [
                  if (edu.startYear != null) '${edu.startYear}',
                  if (edu.endYear != null)
                    '${edu.endYear}'
                  else if (edu.isCurrent)
                    'н.в.',
                ].join(' - ');
                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.school_outlined,
                          size: 24, color: NisColors.accent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(edu.university,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14)),
                            if (edu.major != null && edu.major!.isNotEmpty)
                              Text(edu.major!,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      color: NisColors.textSecondary)),
                            Text(
                              '${degreeLabels[edu.degree] ?? edu.degree}${years.isNotEmpty ? '  |  $years' : ''}${edu.country != null ? '  |  ${edu.country}' : ''}',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: NisColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkSection(List<WorkExperience> works) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Опыт работы',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: NisColors.secondary)),
            if (works.isEmpty)
              const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Не указан',
                      style: TextStyle(color: NisColors.textSecondary)))
            else
              ...works.map((work) {
                final dates = [
                  if (work.startDate != null) work.startDate!,
                  if (work.endDate != null)
                    work.endDate!
                  else if (work.isCurrent)
                    'н.в.',
                ].join(' - ');
                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.work_outlined,
                          size: 24, color: NisColors.accent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(work.jobTitle,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14)),
                            Text(work.company,
                                style: const TextStyle(
                                    fontSize: 13,
                                    color: NisColors.textSecondary)),
                            if (dates.isNotEmpty || work.country != null)
                              Text(
                                [dates, work.country]
                                    .where(
                                        (e) => e != null && e.isNotEmpty)
                                    .join('  |  '),
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: NisColors.textSecondary),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              // Need user data to build name; we re-watch from the provider
              final data = ProviderScope.containerOf(context)
                  .read(alumniProfileProvider(int.parse(userId)));
              String? name;
              if (data.hasValue && data.value != null) {
                final u = data.value!;
                name =
                    '${u['first_name'] ?? ''} ${u['last_name'] ?? ''}'.trim();
              }
              final nameParam =
                  name != null ? '&name=${Uri.encodeComponent(name)}' : '';
              context.push('/contacts/create?to_user_id=$userId$nameParam');
            },
            icon: const Icon(Icons.mail_outlined),
            label: const Text('Связаться'),
            style: ElevatedButton.styleFrom(
              backgroundColor: NisColors.accent,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Coming soon')),
              );
            },
            icon: const Icon(Icons.person_add_outlined),
            label: const Text('Подписаться'),
          ),
        ),
      ],
    );
  }
}
