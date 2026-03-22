import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../app/theme.dart';
import '../../../core/models/contact_request.dart';
import '../../../core/providers/contacts_provider.dart';

class ContactsScreen extends ConsumerStatefulWidget {
  const ContactsScreen({super.key});

  @override
  ConsumerState<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends ConsumerState<ContactsScreen> {
  static const _tabs = [
    ('inbox', 'Входящие'),
    ('sent', 'Отправленные'),
  ];

  String _currentTab = 'inbox';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(contactsProvider.notifier).loadInbox();
      ref.read(contactsProvider.notifier).loadSent();
    });
  }

  void _onTabChanged(String tab) {
    setState(() => _currentTab = tab);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(contactsProvider);
    final isInbox = _currentTab == 'inbox';
    final items = isInbox ? state.inbox : state.sent;
    final isLoading = isInbox ? state.isLoadingInbox : state.isLoadingSent;

    return Scaffold(
      backgroundColor: NisColors.surface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Связаться'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: _PillTabBar(
              tabs: _tabs,
              selected: _currentTab,
              onChanged: _onTabChanged,
            ),
          ),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: NisColors.primary),
            )
          : state.error != null
              ? _ErrorView(
                  message: state.error!,
                  onRetry: () {
                    if (isInbox) {
                      ref.read(contactsProvider.notifier).loadInbox();
                    } else {
                      ref.read(contactsProvider.notifier).loadSent();
                    }
                  },
                )
              : items.isEmpty
                  ? _EmptyView(isInbox: isInbox)
                  : RefreshIndicator(
                      color: NisColors.primary,
                      onRefresh: () async {
                        if (isInbox) {
                          await ref
                              .read(contactsProvider.notifier)
                              .loadInbox();
                        } else {
                          await ref
                              .read(contactsProvider.notifier)
                              .loadSent();
                        }
                      },
                      child: ListView.builder(
                        padding: const EdgeInsets.only(top: 8, bottom: 100),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          return _ContactCard(
                            request: items[index],
                            isInbox: isInbox,
                            onAccept: () => ref
                                .read(contactsProvider.notifier)
                                .acceptRequest(items[index].id),
                            onDecline: () => ref
                                .read(contactsProvider.notifier)
                                .declineRequest(items[index].id),
                          );
                        },
                      ),
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/contacts/create'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// Category metadata
class _CategoryInfo {
  final IconData icon;
  final String label;
  final Color color;

  const _CategoryInfo(this.icon, this.label, this.color);
}

const _categories = <String, _CategoryInfo>{
  'career': _CategoryInfo(Icons.work_outlined, 'Карьера', Color(0xFF3B82F6)),
  'project':
      _CategoryInfo(Icons.rocket_launch_outlined, 'Проект', Color(0xFF8B5CF6)),
  'mentoring':
      _CategoryInfo(Icons.school_outlined, 'Менторство', Color(0xFF10B981)),
  'school': _CategoryInfo(Icons.home_outlined, 'Школа', NisColors.secondary),
  'investment':
      _CategoryInfo(Icons.trending_up_outlined, 'Инвестиции', NisColors.accent),
  'other':
      _CategoryInfo(Icons.help_outline, 'Другое', NisColors.textSecondary),
};

/// Status badge color
Color _statusColor(String status) {
  switch (status) {
    case 'pending':
      return NisColors.accent;
    case 'accepted':
      return NisColors.primary;
    case 'declined':
      return NisColors.error;
    default:
      return NisColors.textSecondary;
  }
}

String _statusLabel(String status) {
  switch (status) {
    case 'pending':
      return 'Ожидает';
    case 'accepted':
      return 'Принято';
    case 'declined':
      return 'Отклонено';
    default:
      return status;
  }
}

String _timeAgo(String dateStr) {
  try {
    final date = DateTime.parse(dateStr);
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'только что';
    if (diff.inMinutes < 60) return '${diff.inMinutes} мин';
    if (diff.inHours < 24) return '${diff.inHours} ч';
    if (diff.inDays < 30) return '${diff.inDays} дн';
    return '${(diff.inDays / 30).floor()} мес';
  } catch (_) {
    return '';
  }
}

class _ContactCard extends StatelessWidget {
  final ContactRequest request;
  final bool isInbox;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const _ContactCard({
    required this.request,
    required this.isInbox,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    final cat = _categories[request.category] ?? _categories['other']!;
    final person = isInbox ? request.sender : request.recipient;
    final personName = person?.fullName ?? 'Неизвестный';
    final avatarUrl = person?.avatarUrl;
    final gradYear = person?.graduationYear;
    final isPending = request.status == 'pending';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 0.5, sigmaY: 0.5),
          child: Container(
            decoration: NisDecorations.card(borderRadius: 18),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: avatar, name, time, status
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: NisColors.primaryLight,
                      backgroundImage: avatarUrl != null
                          ? CachedNetworkImageProvider(avatarUrl)
                          : null,
                      child: avatarUrl == null
                          ? const Icon(Icons.person_outlined,
                              size: 22, color: NisColors.primary)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            personName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: NisColors.textPrimary,
                            ),
                          ),
                          if (gradYear != null)
                            Text(
                              'Выпуск $gradYear',
                              style: const TextStyle(
                                fontSize: 12,
                                color: NisColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _timeAgo(request.createdAt),
                          style: const TextStyle(
                            fontSize: 12,
                            color: NisColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: _statusColor(request.status)
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            _statusLabel(request.status),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _statusColor(request.status),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Category badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: cat.color.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(cat.icon, size: 14, color: cat.color),
                      const SizedBox(width: 5),
                      Text(
                        cat.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: cat.color,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                // Subject
                Text(
                  request.subject,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: NisColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                // Message preview
                Text(
                  request.message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: NisColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                // Action buttons for inbox pending
                if (isInbox && isPending) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: onDecline,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: NisColors.error,
                            side: const BorderSide(color: NisColors.error),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          child: const Text('Отклонить',
                              style: TextStyle(fontSize: 13)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: onAccept,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: NisColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          child: const Text('Принять',
                              style: TextStyle(fontSize: 13)),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pill-style segmented tab bar (matching FeedScreen)
class _PillTabBar extends StatelessWidget {
  final List<(String, String)> tabs;
  final String selected;
  final ValueChanged<String> onChanged;

  const _PillTabBar({
    required this.tabs,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: NisColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: tabs.map((tab) {
          final isSelected = tab.$1 == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(tab.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? NisColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  tab.$2,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color:
                        isSelected ? Colors.white : NisColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline,
                size: 48, color: NisColors.textSecondary),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 16, color: NisColors.textSecondary),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onRetry,
              child: const Text('Повторить'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final bool isInbox;

  const _EmptyView({required this.isInbox});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isInbox ? Icons.inbox_outlined : Icons.send_outlined,
              size: 48,
              color: NisColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              isInbox
                  ? 'Нет входящих запросов'
                  : 'Вы ещё не отправляли запросов',
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 16, color: NisColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
