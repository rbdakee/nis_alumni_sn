import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/models/education.dart';
import '../../../core/models/work_experience.dart';
import '../../../core/providers/profile_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameCtrl;
  late final TextEditingController _lastNameCtrl;
  late final TextEditingController _middleNameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _whatsappCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _countryCtrl;
  late final TextEditingController _bioCtrl;
  late final TextEditingController _telegramCtrl;
  late final TextEditingController _instagramCtrl;
  late final TextEditingController _linkedinCtrl;
  late final TextEditingController _salaryMinCtrl;
  late final TextEditingController _salaryMaxCtrl;

  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _firstNameCtrl = TextEditingController();
    _lastNameCtrl = TextEditingController();
    _middleNameCtrl = TextEditingController();
    _emailCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    _whatsappCtrl = TextEditingController();
    _cityCtrl = TextEditingController();
    _countryCtrl = TextEditingController();
    _bioCtrl = TextEditingController();
    _telegramCtrl = TextEditingController();
    _instagramCtrl = TextEditingController();
    _linkedinCtrl = TextEditingController();
    _salaryMinCtrl = TextEditingController();
    _salaryMaxCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _middleNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _whatsappCtrl.dispose();
    _cityCtrl.dispose();
    _countryCtrl.dispose();
    _bioCtrl.dispose();
    _telegramCtrl.dispose();
    _instagramCtrl.dispose();
    _linkedinCtrl.dispose();
    _salaryMinCtrl.dispose();
    _salaryMaxCtrl.dispose();
    super.dispose();
  }

  void _initFromProfile(ProfileState state) {
    if (_initialized || state.user == null) return;
    _initialized = true;
    final u = state.user!;
    _firstNameCtrl.text = u.firstName;
    _lastNameCtrl.text = u.lastName;
    _middleNameCtrl.text = u.middleName ?? '';
    _emailCtrl.text = u.email ?? '';
    _phoneCtrl.text = u.phone ?? '';
    _whatsappCtrl.text = u.whatsapp ?? '';
    _cityCtrl.text = u.currentCity ?? '';
    _countryCtrl.text = u.currentCountry ?? '';
    _bioCtrl.text = u.bio ?? '';
    _telegramCtrl.text = u.telegram ?? '';
    _instagramCtrl.text = u.instagram ?? '';
    _linkedinCtrl.text = u.linkedinUrl ?? '';
    _salaryMinCtrl.text = u.salaryRangeMin?.toString() ?? '';
    _salaryMaxCtrl.text = u.salaryRangeMax?.toString() ?? '';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final data = <String, dynamic>{
      'first_name': _firstNameCtrl.text.trim(),
      'last_name': _lastNameCtrl.text.trim(),
      'middle_name': _middleNameCtrl.text.trim().isEmpty
          ? null
          : _middleNameCtrl.text.trim(),
      'email': _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      'phone': _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
      'whatsapp':
          _whatsappCtrl.text.trim().isEmpty ? null : _whatsappCtrl.text.trim(),
      'current_city':
          _cityCtrl.text.trim().isEmpty ? null : _cityCtrl.text.trim(),
      'current_country':
          _countryCtrl.text.trim().isEmpty ? null : _countryCtrl.text.trim(),
      'bio': _bioCtrl.text.trim().isEmpty ? null : _bioCtrl.text.trim(),
      'telegram':
          _telegramCtrl.text.trim().isEmpty ? null : _telegramCtrl.text.trim(),
      'instagram': _instagramCtrl.text.trim().isEmpty
          ? null
          : _instagramCtrl.text.trim(),
      'linkedin_url':
          _linkedinCtrl.text.trim().isEmpty ? null : _linkedinCtrl.text.trim(),
      'salary_range_min': _salaryMinCtrl.text.trim().isEmpty
          ? null
          : int.tryParse(_salaryMinCtrl.text.trim()),
      'salary_range_max': _salaryMaxCtrl.text.trim().isEmpty
          ? null
          : int.tryParse(_salaryMaxCtrl.text.trim()),
    };
    await ref.read(profileProvider.notifier).updateProfile(data);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileProvider);
    _initFromProfile(state);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Редактировать профиль'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: state.isLoading ? null : _save,
          ),
        ],
      ),
      body: state.isLoading && state.user == null
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _sectionHeader('Основная информация'),
                  const SizedBox(height: 8),
                  _field(_firstNameCtrl, 'Имя', required: true),
                  _field(_lastNameCtrl, 'Фамилия', required: true),
                  _field(_middleNameCtrl, 'Отчество'),
                  _field(_bioCtrl, 'О себе', maxLines: 3),
                  const SizedBox(height: 20),
                  _sectionHeader('Местоположение'),
                  const SizedBox(height: 8),
                  _field(_cityCtrl, 'Текущий город'),
                  _field(_countryCtrl, 'Текущая страна'),
                  const SizedBox(height: 20),
                  _sectionHeader('Контакты'),
                  const SizedBox(height: 8),
                  _field(_emailCtrl, 'Email',
                      keyboardType: TextInputType.emailAddress),
                  _field(_phoneCtrl, 'Телефон',
                      keyboardType: TextInputType.phone),
                  _field(_whatsappCtrl, 'WhatsApp',
                      keyboardType: TextInputType.phone),
                  _field(_telegramCtrl, 'Telegram'),
                  _field(_instagramCtrl, 'Instagram'),
                  _field(_linkedinCtrl, 'LinkedIn URL',
                      keyboardType: TextInputType.url),
                  const SizedBox(height: 20),
                  _sectionHeader('Зарплата (тенге)'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                          child: _field(_salaryMinCtrl, 'От',
                              keyboardType: TextInputType.number)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: _field(_salaryMaxCtrl, 'До',
                              keyboardType: TextInputType.number)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _sectionHeader('Образование'),
                  const SizedBox(height: 8),
                  ...state.educations.map((e) => _educationCard(e)),
                  _addButton('Добавить образование', () => _showEducationDialog()),
                  const SizedBox(height: 24),
                  _sectionHeader('Опыт работы'),
                  const SizedBox(height: 8),
                  ...state.workExperiences.map((w) => _workCard(w)),
                  _addButton(
                      'Добавить опыт работы', () => _showWorkDialog()),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  Widget _sectionHeader(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: NisColors.secondary,
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String label,
      {bool required = false,
      int maxLines = 1,
      TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        decoration: InputDecoration(labelText: label),
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: required
            ? (v) =>
                v == null || v.trim().isEmpty ? 'Обязательное поле' : null
            : null,
      ),
    );
  }

  Widget _addButton(String text, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.add, size: 18),
        label: Text(text),
      ),
    );
  }

  Widget _educationCard(Education edu) {
    final degreeLabels = {
      'bachelor': 'Бакалавриат',
      'master': 'Магистратура',
      'phd': 'Докторантура',
      'other': 'Другое',
    };
    return Card(
      child: ListTile(
        leading: const Icon(Icons.school_outlined, color: NisColors.accent),
        title: Text(edu.university),
        subtitle: Text(
          '${degreeLabels[edu.degree] ?? edu.degree}${edu.major != null ? ' - ${edu.major}' : ''}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20),
              onPressed: () => _showEducationDialog(education: edu),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outlined,
                  size: 20, color: NisColors.error),
              onPressed: () => _confirmDeleteEducation(edu.id),
            ),
          ],
        ),
      ),
    );
  }

  Widget _workCard(WorkExperience work) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.work_outlined, color: NisColors.accent),
        title: Text(work.jobTitle),
        subtitle: Text(work.company),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20),
              onPressed: () => _showWorkDialog(work: work),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outlined,
                  size: 20, color: NisColors.error),
              onPressed: () => _confirmDeleteWork(work.id),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteEducation(int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить образование?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Отмена')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(profileProvider.notifier).deleteEducation(id);
            },
            child: const Text('Удалить',
                style: TextStyle(color: NisColors.error)),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteWork(int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить опыт работы?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Отмена')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(profileProvider.notifier).deleteWorkExperience(id);
            },
            child: const Text('Удалить',
                style: TextStyle(color: NisColors.error)),
          ),
        ],
      ),
    );
  }

  void _showEducationDialog({Education? education}) {
    final uniCtrl = TextEditingController(text: education?.university ?? '');
    final majorCtrl = TextEditingController(text: education?.major ?? '');
    final countryCtrl = TextEditingController(text: education?.country ?? '');
    final startCtrl =
        TextEditingController(text: education?.startYear?.toString() ?? '');
    final endCtrl =
        TextEditingController(text: education?.endYear?.toString() ?? '');
    String degree = education?.degree ?? 'bachelor';
    bool isCurrent = education?.isCurrent ?? false;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
              education == null ? 'Добавить образование' : 'Редактировать'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: degree,
                    decoration:
                        const InputDecoration(labelText: 'Степень'),
                    items: const [
                      DropdownMenuItem(
                          value: 'bachelor', child: Text('Бакалавриат')),
                      DropdownMenuItem(
                          value: 'master', child: Text('Магистратура')),
                      DropdownMenuItem(
                          value: 'phd', child: Text('Докторантура')),
                      DropdownMenuItem(
                          value: 'other', child: Text('Другое')),
                    ],
                    onChanged: (v) {
                      if (v != null) degree = v;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: uniCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Университет'),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Обязательное поле'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: majorCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Специальность'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: countryCtrl,
                    decoration: const InputDecoration(labelText: 'Страна'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: startCtrl,
                          decoration:
                              const InputDecoration(labelText: 'Год начала'),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: endCtrl,
                          decoration: const InputDecoration(
                              labelText: 'Год окончания'),
                          keyboardType: TextInputType.number,
                          enabled: !isCurrent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    value: isCurrent,
                    title: const Text('Учусь сейчас'),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (v) {
                      setDialogState(() => isCurrent = v ?? false);
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Отмена')),
            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final data = {
                  'degree': degree,
                  'university': uniCtrl.text.trim(),
                  'major': majorCtrl.text.trim().isEmpty
                      ? null
                      : majorCtrl.text.trim(),
                  'country': countryCtrl.text.trim().isEmpty
                      ? null
                      : countryCtrl.text.trim(),
                  'start_year': int.tryParse(startCtrl.text.trim()),
                  'end_year':
                      isCurrent ? null : int.tryParse(endCtrl.text.trim()),
                  'is_current': isCurrent,
                };
                Navigator.pop(ctx);
                if (education == null) {
                  ref.read(profileProvider.notifier).addEducation(data);
                } else {
                  ref
                      .read(profileProvider.notifier)
                      .updateEducation(education.id, data);
                }
              },
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }

  void _showWorkDialog({WorkExperience? work}) {
    final companyCtrl = TextEditingController(text: work?.company ?? '');
    final titleCtrl = TextEditingController(text: work?.jobTitle ?? '');
    final countryCtrl = TextEditingController(text: work?.country ?? '');
    final startCtrl = TextEditingController(text: work?.startDate ?? '');
    final endCtrl = TextEditingController(text: work?.endDate ?? '');
    bool isCurrent = work?.isCurrent ?? false;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title:
              Text(work == null ? 'Добавить опыт работы' : 'Редактировать'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: companyCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Компания'),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Обязательное поле'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: titleCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Должность'),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Обязательное поле'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: countryCtrl,
                    decoration: const InputDecoration(labelText: 'Страна'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: startCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Дата начала (YYYY-MM-DD)'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: endCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Дата окончания (YYYY-MM-DD)'),
                    enabled: !isCurrent,
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    value: isCurrent,
                    title: const Text('Работаю сейчас'),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (v) {
                      setDialogState(() => isCurrent = v ?? false);
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Отмена')),
            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final data = {
                  'company': companyCtrl.text.trim(),
                  'job_title': titleCtrl.text.trim(),
                  'country': countryCtrl.text.trim().isEmpty
                      ? null
                      : countryCtrl.text.trim(),
                  'start_date': startCtrl.text.trim().isEmpty
                      ? null
                      : startCtrl.text.trim(),
                  'end_date': isCurrent
                      ? null
                      : (endCtrl.text.trim().isEmpty
                          ? null
                          : endCtrl.text.trim()),
                  'is_current': isCurrent,
                };
                Navigator.pop(ctx);
                if (work == null) {
                  ref.read(profileProvider.notifier).addWorkExperience(data);
                } else {
                  ref
                      .read(profileProvider.notifier)
                      .updateWorkExperience(work.id, data);
                }
              },
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }
}
