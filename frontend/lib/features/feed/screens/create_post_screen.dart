import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/providers/feed_provider.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _controller = TextEditingController();
  String _scope = 'school';
  bool _isPosting = false;
  static const _maxChars = 2000;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final charCount = _controller.text.length;
    final canPost = charCount > 0 && charCount <= _maxChars && !_isPosting;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Новый пост'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              onPressed: canPost ? _submit : null,
              style: FilledButton.styleFrom(
                backgroundColor:
                    canPost ? NisColors.primary : NisColors.textSecondary.withValues(alpha: 0.3),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              ),
              child: _isPosting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Опубликовать',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _controller,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                maxLength: _maxChars,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Чем хотите поделиться?',
                  hintStyle: TextStyle(color: NisColors.textSecondary),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  counterText: '',
                ),
                style: const TextStyle(fontSize: 16, height: 1.5),
              ),
            ),
          ),

          // Bottom bar
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(
                  color: Colors.black.withValues(alpha: 0.06),
                ),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: SafeArea(
              child: Row(
                children: [
                  // Scope selector
                  _ScopeChip(
                    label: 'Школа',
                    icon: Icons.school_outlined,
                    selected: _scope == 'school',
                    onTap: () => setState(() => _scope = 'school'),
                  ),
                  const SizedBox(width: 8),
                  _ScopeChip(
                    label: 'Вся сеть',
                    icon: Icons.public_outlined,
                    selected: _scope == 'network',
                    onTap: () => setState(() => _scope = 'network'),
                  ),
                  const Spacer(),
                  // Image attach placeholder
                  IconButton(
                    icon: const Icon(Icons.image_outlined,
                        color: NisColors.textSecondary),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Скоро: прикрепление изображений'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                  // Char counter
                  Text(
                    '$charCount/$_maxChars',
                    style: TextStyle(
                      fontSize: 12,
                      color: charCount > _maxChars
                          ? NisColors.error
                          : NisColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    setState(() => _isPosting = true);
    final success = await ref.read(feedProvider.notifier).createPost(
          content: _controller.text.trim(),
          scope: _scope,
        );
    if (!mounted) return;
    if (success) {
      Navigator.pop(context);
    } else {
      setState(() => _isPosting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Не удалось опубликовать пост'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

class _ScopeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ScopeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? NisColors.primaryLight : NisColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? NisColors.primary
                : Colors.black.withValues(alpha: 0.06),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 16,
                color: selected ? NisColors.primary : NisColors.textSecondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? NisColors.primary : NisColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
