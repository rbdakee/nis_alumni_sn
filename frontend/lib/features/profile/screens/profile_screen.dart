import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../app/theme.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/profile_api.dart';
import '../../../core/models/education.dart';
import '../../../core/models/work_experience.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/profile_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  String? _qrToken;
  Timer? _qrTimer;
  int _qrSecondsLeft = 0;
  static const int _qrTtlSeconds = 5 * 60; // 5 minutes

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(profileProvider.notifier).fetchProfile();
      _fetchQr();
    });
  }

  @override
  void dispose() {
    _qrTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchQr() async {
    try {
      final api = ProfileApi(apiClient: ApiClient());
      final data = await api.getMyQr();
      if (!mounted) return;
      setState(() {
        _qrToken = data['qr_token'] as String?;
        _qrSecondsLeft = _qrTtlSeconds;
      });
      _startQrTimer();
    } catch (_) {
      // QR not available
    }
  }

  void _startQrTimer() {
    _qrTimer?.cancel();
    _qrTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _qrSecondsLeft--;
      });
      if (_qrSecondsLeft <= 0) {
        _qrTimer?.cancel();
        _fetchQr();
      }
    });
  }

  String _formatCountdown(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileProvider);
    final user = state.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Профиль'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push('/profile/edit'),
          ),
        ],
      ),
      body: state.isLoading && user == null
          ? const Center(child: CircularProgressIndicator())
          : state.error != null && user == null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.error!,
                          style:
                              const TextStyle(color: NisColors.textSecondary)),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () =>
                            ref.read(profileProvider.notifier).fetchProfile(),
                        child: const Text('Повторить'),
                      ),
                    ],
                  ),
                )
              : user == null
                  ? const SizedBox.shrink()
                  : RefreshIndicator(
                      onRefresh: () async {
                        await ref.read(profileProvider.notifier).fetchProfile();
                        await _fetchQr();
                      },
                      child: ListView(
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
                          _buildQrSection(),
                          const SizedBox(height: 16),
                          _buildEducationSection(state.educations),
                          const SizedBox(height: 16),
                          _buildWorkSection(state.workExperiences),
                          const SizedBox(height: 24),
                          _buildLogoutButton(),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
    );
  }

  Widget _buildHeader(user) {
    return Container(
      decoration: NisDecorations.card(),
      child: Padding(
        padding: const EdgeInsets.all(24),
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
              Text(
                user.middleName!,
                style: const TextStyle(
                    fontSize: 14, color: NisColors.textSecondary),
              ),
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
    return Container(
      decoration: NisDecorations.card(),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'О себе',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: NisColors.secondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(bio, style: const TextStyle(fontSize: 14, height: 1.5)),
          ],
        ),
      ),
    );
  }

  Widget _buildContactInfo(user) {
    final items = <Widget>[];

    void addItem(IconData icon, String? value, String label) {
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
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ));
      }
    }

    addItem(Icons.email_outlined, user.email, 'Email');
    addItem(Icons.phone_outlined, user.phone, 'Телефон');
    addItem(Icons.chat_outlined, user.whatsapp, 'WhatsApp');
    addItem(Icons.send_outlined, user.telegram, 'Telegram');
    addItem(Icons.camera_alt_outlined, user.instagram, 'Instagram');
    addItem(Icons.link_outlined, user.linkedinUrl, 'LinkedIn');

    if (items.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: NisDecorations.card(),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Контакты',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: NisColors.secondary,
              ),
            ),
            const SizedBox(height: 8),
            ...items,
          ],
        ),
      ),
    );
  }

  Widget _buildQrSection() {
    return Container(
      decoration: NisDecorations.card(),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'QR-пропуск в школу',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: NisColors.secondary,
              ),
            ),
            const SizedBox(height: 12),
            if (_qrToken != null) ...[
              QrImageView(
                data: _qrToken!,
                version: QrVersions.auto,
                size: 200,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: NisColors.textPrimary,
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: NisColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _qrSecondsLeft > 0
                    ? 'Действителен: ${_formatCountdown(_qrSecondsLeft)}'
                    : 'Обновление...',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color:
                      _qrSecondsLeft > 60 ? NisColors.primary : NisColors.error,
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _fetchQr,
                icon: const Icon(Icons.refresh_outlined, size: 18),
                label: const Text('Обновить'),
              ),
            ] else
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'QR-код недоступен',
                  style: TextStyle(color: NisColors.textSecondary),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEducationSection(List<Education> educations) {
    return Container(
      decoration: NisDecorations.card(),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Образование',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: NisColors.secondary,
              ),
            ),
            if (educations.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Не указано',
                    style: TextStyle(color: NisColors.textSecondary)),
              )
            else
              ...educations.map((e) => _buildEducationTile(e)),
          ],
        ),
      ),
    );
  }

  Widget _buildEducationTile(Education edu) {
    final degreeLabels = {
      'bachelor': 'Бакалавриат',
      'master': 'Магистратура',
      'phd': 'Докторантура',
      'other': 'Другое',
    };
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
          const Icon(Icons.school_outlined, size: 24, color: NisColors.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(edu.university,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14)),
                if (edu.major != null && edu.major!.isNotEmpty)
                  Text(edu.major!,
                      style: const TextStyle(
                          fontSize: 13, color: NisColors.textSecondary)),
                Text(
                  '${degreeLabels[edu.degree] ?? edu.degree}${years.isNotEmpty ? '  |  $years' : ''}${edu.country != null ? '  |  ${edu.country}' : ''}',
                  style: const TextStyle(
                      fontSize: 12, color: NisColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkSection(List<WorkExperience> works) {
    return Container(
      decoration: NisDecorations.card(),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Опыт работы',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: NisColors.secondary,
              ),
            ),
            if (works.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Не указан',
                    style: TextStyle(color: NisColors.textSecondary)),
              )
            else
              ...works.map((w) => _buildWorkTile(w)),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkTile(WorkExperience work) {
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
          const Icon(Icons.work_outlined, size: 24, color: NisColors.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(work.jobTitle,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14)),
                Text(work.company,
                    style: const TextStyle(
                        fontSize: 13, color: NisColors.textSecondary)),
                if (dates.isNotEmpty || work.country != null)
                  Text(
                    [dates, work.country]
                        .where((e) => e != null && e.isNotEmpty)
                        .join('  |  '),
                    style: const TextStyle(
                        fontSize: 12, color: NisColors.textSecondary),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return OutlinedButton.icon(
      onPressed: () {
        ref.read(authProvider.notifier).logout();
        context.go('/login');
      },
      icon: const Icon(Icons.logout_outlined, color: NisColors.error),
      label: const Text('Выйти', style: TextStyle(color: NisColors.error)),
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: NisColors.error),
      ),
    );
  }
}
