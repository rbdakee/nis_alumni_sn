import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/providers/donations_provider.dart';

class CreateCampaignScreen extends ConsumerStatefulWidget {
  const CreateCampaignScreen({super.key});

  @override
  ConsumerState<CreateCampaignScreen> createState() =>
      _CreateCampaignScreenState();
}

class _CreateCampaignScreenState extends ConsumerState<CreateCampaignScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _goalController = TextEditingController();
  final _kaspiController = TextEditingController();
  final _requisitesController = TextEditingController();
  String _selectedType = 'startup';

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _goalController.dispose();
    _kaspiController.dispose();
    _requisitesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(donationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Новая кампания')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Type selector
              const Text(
                'Тип кампании',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: NisColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _TypeChip(
                    label: 'Стартап',
                    value: 'startup',
                    color: NisColors.accent,
                    selected: _selectedType == 'startup',
                    onTap: () => setState(() => _selectedType = 'startup'),
                  ),
                  const SizedBox(width: 8),
                  _TypeChip(
                    label: 'Проект',
                    value: 'project',
                    color: const Color(0xFF3B82F6),
                    selected: _selectedType == 'project',
                    onTap: () => setState(() => _selectedType = 'project'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Title
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Название',
                  hintText: 'Название кампании',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Введите название' : null,
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Описание',
                  hintText: 'Подробное описание кампании',
                ),
                maxLines: 4,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Введите описание' : null,
              ),
              const SizedBox(height: 16),

              // Goal amount
              TextFormField(
                controller: _goalController,
                decoration: const InputDecoration(
                  labelText: 'Цель (тенге)',
                  hintText: '500 000',
                  suffixText: '\u20B8',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  _ThousandsSeparatorFormatter(),
                ],
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Введите сумму';
                  final parsed = int.tryParse(v.replaceAll(' ', ''));
                  if (parsed == null || parsed <= 0) {
                    return 'Введите корректную сумму';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Kaspi QR URL
              TextFormField(
                controller: _kaspiController,
                decoration: const InputDecoration(
                  labelText: 'Kaspi QR ссылка (необязательно)',
                  hintText: 'https://...',
                ),
              ),
              const SizedBox(height: 16),

              // Bank requisites
              TextFormField(
                controller: _requisitesController,
                decoration: const InputDecoration(
                  labelText: 'Банковские реквизиты (необязательно)',
                  hintText: 'ИИН, номер счёта, банк...',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),

              // Note
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: NisColors.accent.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: NisColors.accent, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Стартап/проект-кампании проходят модерацию',
                        style: TextStyle(
                          fontSize: 13,
                          color: NisColors.accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Submit
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: state.isSubmitting ? null : _submit,
                  child: state.isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Создать кампанию'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final goalAmount =
        int.parse(_goalController.text.trim().replaceAll(' ', ''));
    final kaspi = _kaspiController.text.trim();
    final requisites = _requisitesController.text.trim();

    final ok = await ref.read(donationsProvider.notifier).createCampaign(
          type: _selectedType,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          goalAmount: goalAmount,
          kaspiQrUrl: kaspi.isEmpty ? null : kaspi,
          bankRequisites: requisites.isEmpty ? null : requisites,
        );

    if (mounted && ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Кампания отправлена на модерацию')),
      );
      context.pop();
    }
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    required this.value,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.15) : NisColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? color : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? color : NisColors.textSecondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _ThousandsSeparatorFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(' ', '');
    if (digits.isEmpty) return newValue.copyWith(text: '');

    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
