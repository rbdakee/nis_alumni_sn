import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../api/feed_api.dart';
import '../models/post.dart';

/// Current feed tab type
final feedTypeProvider = StateProvider<String>((ref) => 'school');

/// Feed API singleton
final feedApiProvider = Provider<FeedApi>((ref) {
  return FeedApi(apiClient: ApiClient());
});

/// Feed state
class FeedState {
  final List<Post> posts;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final String? error;

  const FeedState({
    this.posts = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.error,
  });

  FeedState copyWith({
    List<Post>? posts,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    String? error,
  }) {
    return FeedState(
      posts: posts ?? this.posts,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      error: error,
    );
  }
}

class FeedNotifier extends StateNotifier<FeedState> {
  final FeedApi _feedApi;
  final Ref _ref;

  FeedNotifier(this._feedApi, this._ref) : super(const FeedState());

  Future<void> loadPosts() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final feed = _ref.read(feedTypeProvider);
      final page = await _feedApi.getPosts(feed: feed);
      state = FeedState(posts: page.items, hasMore: page.nextCursor != null);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Не удалось загрузить ленту',
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore || state.posts.isEmpty) return;
    state = state.copyWith(isLoadingMore: true);
    try {
      final feed = _ref.read(feedTypeProvider);
      final lastPost = state.posts.last;
      final page = await _feedApi.getPosts(feed: feed, before: lastPost.id);
      state = state.copyWith(
        posts: [...state.posts, ...page.items],
        isLoadingMore: false,
        hasMore: page.nextCursor != null,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false);
    }
  }

  Future<bool> createPost({
    required String content,
    String? imageUrl,
    required String scope,
  }) async {
    try {
      final post = await _feedApi.createPost(
        content: content,
        imageUrl: imageUrl,
        scope: scope,
      );
      state = state.copyWith(posts: [post, ...state.posts]);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> deletePost(int id) async {
    try {
      await _feedApi.deletePost(id);
      state = state.copyWith(
        posts: state.posts.where((p) => p.id != id).toList(),
      );
    } catch (_) {}
  }
}

final feedProvider = StateNotifierProvider<FeedNotifier, FeedState>((ref) {
  final feedApi = ref.watch(feedApiProvider);
  return FeedNotifier(feedApi, ref);
});
