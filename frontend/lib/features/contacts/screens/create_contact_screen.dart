import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/providers/contacts_provider.dart';

class CreateContactScreen extends ConsumerStatefulWidget {
  final int? toUserId;
  final String? toUserName;

  const CreateContactScreen({
    super.key,
    this.toUserId,
    this.toUserName,
  });

  @override
  ConsumerState<CreateContactScreen> createState() =>
      _CreateContactScreenState();
}

class _CreateContactScreenState extends ConsumerState<CreateContactScreen> {
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  String _selectedCategory = 'career';

  static const _categoryOptions = [
    ('career', 'Карьера', Icons.work_outlined, Color(0xFF3B82F6)),
    ('project', 'Проект', Icons.rocket_launch_outlined, Color(0xFF8B5CF6)),
    ('mentoring', 'Менторство', Icons.school_outlined, Color(0xFF10B981)),
    ('school', 'Школа', Icons.home_outlined, NisColors.secondary),
    ('investment', 'Инвестиции', Icons.trending_up_outlined, NisColors.accent),
    ('other', 'Другое', Icons.help_outline, NisColors.textSecondary),
  ];

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final subject = _subjectController.text.trim();
    final message = _messageController.text.trim();

    if (subject.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заполните все поля')),
      );
      return;
    }

    final success = await ref.read(contactsProvider.notifier).sendRequest(
          toUserId: widget.toUserId,
          category: _selectedCategory,
          subject: subject,
          message: message,
        );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Запрос отправлен')),
      );
      context.pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось отправить запрос')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(contactsProvider);

    return Scaffold(
      backgroundColor: NisColors.surface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Новый запрос'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Recipient info
            if (widget.toUserName != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: NisDecorations.card(borderRadius: 16),
                child: Row(
                  children: [
                    const Icon(Icons.person_outlined,
                        color: NisColors.primary, size: 22),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Получатель',
                          style: TextStyle(
                            fontSize: 12,
                            color: NisColors.textSecondary,
                          ),
                        ),
                        Text(
                          widget.toUserName!,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: NisColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Category selector
            const Text(
              'Категория',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: NisColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categoryOptions.map((opt) {
                final isSelected = opt.$1 == _selectedCategory;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = opt.$1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? opt.$4.withValues(alpha: 0.15)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? opt.$4
                            : Colors.black.withValues(alpha: 0.08),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(opt.$3,
                            size: 16,
                            color: isSelected
                                ? opt.$4
                                : NisColors.textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          opt.$2,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: isSelected
                                ? opt.$4
                                : NisColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Subject
            const Text(
              'Тема',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: NisColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _subjectController,
              decoration: const InputDecoration(
                hintText: 'Укажите тему запроса',
                hintStyle: TextStyle(color: NisColors.textSecondary),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 20),

            // Message
            const Text(
              'Сообщение',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: NisColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _messageController,
              decoration: const InputDecoration(
                hintText: 'Опишите ваш запрос подробнее...',
                hintStyle: TextStyle(color: NisColors.textSecondary),
              ),
              maxLines: 5,
              minLines: 3,
              textInputAction: TextInputAction.newline,
            ),
            const SizedBox(height: 28),

            // Submit
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: state.isSending ? null : _submit,
                child: state.isSending
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Отправить'),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
