import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/models/post.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/feed_provider.dart';

class PostCard extends ConsumerWidget {
  final Post post;

  const PostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(authProvider).user;
    final isOwn = currentUser != null && currentUser.id == post.userId;
    final author = post.author;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: NisDecorations.card(),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Author row
            Row(
              children: [
                GestureDetector(
                  onTap: () => context.push('/profile/${post.userId}'),
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: NisColors.primaryLight,
                    backgroundImage: author?.avatarUrl != null
                        ? CachedNetworkImageProvider(author!.avatarUrl!)
                        : null,
                    child: author?.avatarUrl == null
                        ? Text(
                            _initials(author),
                            style: const TextStyle(
                              color: NisColors.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => context.push('/profile/${post.userId}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          author != null
                              ? '${author.firstName} ${author.lastName}'
                              : 'Выпускник',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            color: NisColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _subtitle(author),
                          style: const TextStyle(
                            fontSize: 13,
                            color: NisColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (isOwn)
                  PopupMenuButton<String>(
                    icon: const Icon(
                      Icons.more_horiz,
                      color: NisColors.textSecondary,
                      size: 20,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (value) {
                      if (value == 'delete') {
                        _confirmDelete(context, ref);
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline,
                                size: 18, color: NisColors.error),
                            SizedBox(width: 8),
                            Text('Удалить',
                                style: TextStyle(color: NisColors.error)),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),

            const SizedBox(height: 12),

            // Content
            _ContentText(text: post.content),

            // Image
            if (post.imageUrl != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: post.imageUrl!,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    height: 200,
                    color: NisColors.surface,
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  errorWidget: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ],

            const SizedBox(height: 12),

            // Bottom row: time + scope badge
            Row(
              children: [
                Icon(Icons.access_time,
                    size: 14, color: NisColors.textSecondary.withValues(alpha: 0.6)),
                const SizedBox(width: 4),
                Text(
                  _formatTimeAgo(post.createdAt),
                  style: TextStyle(
                    fontSize: 12,
                    color: NisColors.textSecondary.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: post.scope == 'school'
                        ? NisColors.primaryLight
                        : NisColors.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    post.scope == 'school' ? 'Школа' : 'Сеть',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: post.scope == 'school'
                          ? NisColors.primaryDark
                          : NisColors.accent,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _initials(PostAuthor? author) {
    if (author == null) return '?';
    final f = author.firstName.isNotEmpty ? author.firstName[0] : '';
    final l = author.lastName.isNotEmpty ? author.lastName[0] : '';
    return '$f$l'.toUpperCase();
  }

  String _subtitle(PostAuthor? author) {
    if (author == null) return '';
    final timeAgo = _formatTimeAgo(post.createdAt);
    return 'Выпуск ${author.graduationYear} · $timeAgo';
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Удалить пост?'),
        content: const Text('Это действие нельзя отменить.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(feedProvider.notifier).deletePost(post.id);
            },
            child: const Text('Удалить',
                style: TextStyle(color: NisColors.error)),
          ),
        ],
      ),
    );
  }

  static String _formatTimeAgo(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final diff = now.difference(date);

      if (diff.inSeconds < 60) return 'только что';
      if (diff.inMinutes < 60) return '${diff.inMinutes} мин назад';
      if (diff.inHours < 24) return '${diff.inHours} ч назад';
      if (diff.inDays == 1) return 'вчера';
      if (diff.inDays < 7) return '${diff.inDays} дн назад';
      if (diff.inDays < 30) return '${(diff.inDays / 7).floor()} нед назад';
      if (diff.inDays < 365) return '${(diff.inDays / 30).floor()} мес назад';
      return '${(diff.inDays / 365).floor()} г назад';
    } catch (_) {
      return '';
    }
  }
}

/// Expandable text widget for long content
class _ContentText extends StatefulWidget {
  final String text;
  const _ContentText({required this.text});

  @override
  State<_ContentText> createState() => _ContentTextState();
}

class _ContentTextState extends State<_ContentText> {
  bool _expanded = false;
  static const _maxLength = 300;

  @override
  Widget build(BuildContext context) {
    final isLong = widget.text.length > _maxLength;
    final displayText =
        !_expanded && isLong ? '${widget.text.substring(0, _maxLength)}...' : widget.text;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          displayText,
          style: const TextStyle(
            fontSize: 15,
            height: 1.45,
            color: NisColors.textPrimary,
          ),
        ),
        if (isLong)
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _expanded ? 'Свернуть' : 'Читать далее',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: NisColors.primary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
