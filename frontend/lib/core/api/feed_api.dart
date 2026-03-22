import '../models/post.dart';
import 'api_client.dart';

class FeedPage {
  final List<Post> items;
  final int? nextCursor;

  const FeedPage({required this.items, required this.nextCursor});
}

class FeedApi {
  final ApiClient _apiClient;

  FeedApi({required ApiClient apiClient}) : _apiClient = apiClient;

  /// GET /posts?feed=X&before=Y&limit=Z
  Future<FeedPage> getPosts({
    required String feed,
    int? before,
    int limit = 20,
  }) async {
    final queryParams = <String, dynamic>{'feed': feed, 'limit': limit};
    if (before != null) {
      queryParams['before'] = before;
    }
    final response = await _apiClient.dio.get(
      '/posts',
      queryParameters: queryParams,
    );

    final data = response.data;
    if (data is List) {
      return FeedPage(
        items: data
            .map((e) => Post.fromJson(e as Map<String, dynamic>))
            .toList(),
        nextCursor: null,
      );
    }

    final map = data as Map<String, dynamic>;
    final list = map['items'] as List<dynamic>? ?? [];
    return FeedPage(
      items: list.map((e) => Post.fromJson(e as Map<String, dynamic>)).toList(),
      nextCursor: map['next_cursor'] as int?,
    );
  }

  /// POST /posts
  Future<Post> createPost({
    required String content,
    String? imageUrl,
    required String scope,
  }) async {
    final data = <String, dynamic>{'content': content, 'scope': scope};
    if (imageUrl != null) {
      data['image_url'] = imageUrl;
    }
    final response = await _apiClient.dio.post('/posts', data: data);
    return Post.fromJson(response.data as Map<String, dynamic>);
  }

  /// DELETE /posts/{id}
  Future<void> deletePost(int id) async {
    await _apiClient.dio.delete('/posts/$id');
  }

  /// POST /users/{id}/follow
  Future<void> followUser(int id) async {
    await _apiClient.dio.post('/users/$id/follow');
  }

  /// DELETE /users/{id}/follow
  Future<void> unfollowUser(int id) async {
    await _apiClient.dio.delete('/users/$id/follow');
  }

  /// GET /users/{id}/follow-status
  Future<bool> getFollowStatus(int id) async {
    final response = await _apiClient.dio.get('/users/$id/follow-status');
    return (response.data as Map<String, dynamic>)['is_following'] as bool;
  }
}
