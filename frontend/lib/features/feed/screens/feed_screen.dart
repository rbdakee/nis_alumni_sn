import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/providers/feed_provider.dart';
import '../widgets/post_card.dart';
import 'create_post_screen.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  final _scrollController = ScrollController();

  static const _tabs = [
    ('subscriptions', 'Подписки'),
    ('school', 'Школа'),
    ('network', 'Сеть'),
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // Load initial feed
    Future.microtask(() => ref.read(feedProvider.notifier).loadPosts());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      ref.read(feedProvider.notifier).loadMore();
    }
  }

  void _onTabChanged(String feed) {
    ref.read(feedTypeProvider.notifier).state = feed;
    ref.read(feedProvider.notifier).loadPosts();
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final feedState = ref.watch(feedProvider);
    final currentFeed = ref.watch(feedTypeProvider);

    return Scaffold(
      backgroundColor: NisColors.surface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Лента'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: _PillTabBar(
              tabs: _tabs,
              selected: currentFeed,
              onChanged: _onTabChanged,
            ),
          ),
        ),
      ),
      body: feedState.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: NisColors.primary),
            )
          : feedState.error != null
              ? _ErrorView(
                  message: feedState.error!,
                  onRetry: () =>
                      ref.read(feedProvider.notifier).loadPosts(),
                )
              : feedState.posts.isEmpty
                  ? _EmptyView(feed: currentFeed)
                  : RefreshIndicator(
                      color: NisColors.primary,
                      onRefresh: () =>
                          ref.read(feedProvider.notifier).loadPosts(),
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.only(top: 8, bottom: 100),
                        itemCount: feedState.posts.length +
                            (feedState.isLoadingMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == feedState.posts.length) {
                            return const Padding(
                              padding: EdgeInsets.all(24),
                              child: Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: NisColors.primary,
                                ),
                              ),
                            );
                          }
                          return PostCard(post: feedState.posts[index]);
                        },
                      ),
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CreatePostScreen(),
            ),
          );
        },
        child: const Icon(Icons.edit_outlined),
      ),
    );
  }
}

/// Pill-style segmented tab bar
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
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected ? Colors.white : NisColors.textSecondary,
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
              style: const TextStyle(
                  fontSize: 16, color: NisColors.textSecondary),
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
  final String feed;

  const _EmptyView({required this.feed});

  @override
  Widget build(BuildContext context) {
    final messages = {
      'subscriptions': 'Подпишитесь на выпускников, чтобы видеть их посты',
      'school': 'Пока нет постов от вашей школы',
      'network': 'Пока нет постов в сети',
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.article_outlined,
                size: 48, color: NisColors.textSecondary),
            const SizedBox(height: 16),
            Text(
              messages[feed] ?? 'Нет постов',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 16, color: NisColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
