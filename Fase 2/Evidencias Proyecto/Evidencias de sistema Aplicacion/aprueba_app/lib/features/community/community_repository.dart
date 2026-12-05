import 'package:dio/dio.dart';

import '../../core/storage/pending_operation.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_error.dart';
import '../../data/social_models.dart';

class FeedPage {
  final List<Post> posts;
  final String? nextCursor;

  const FeedPage({required this.posts, required this.nextCursor});
}

class CommentsPage {
  const CommentsPage({required this.comments, required this.nextCursor});
  final List<PostComment> comments;
  final String? nextCursor;
}

class CommunityRepository {
  Future<CommentsPage> fetchCommentsPage(
    String postId, {
    String? cursor,
  }) async {
    try {
      final res = await ApiClient.dio.get(
        '/posts/$postId/comments',
        queryParameters: {'cursor': ?cursor},
      );
      return CommentsPage(
        comments: [
          for (final row in res.data['data'] as List)
            PostComment.fromJson(Map<String, dynamic>.from(row)),
        ],
        nextCursor: res.data['meta']?['nextCursor']?.toString(),
      );
    } on DioException catch (e) {
      throw apiFailureFrom(e, 'No se pudieron cargar los comentarios.');
    }
  }

  Future<({PostComment comment, int count})> addCommentWithCount(
    String postId,
    String text,
  ) async {
    try {
      final res = await ApiClient.dio.post(
        '/posts/$postId/comments',
        data: {
          'text': text,
          'requestId': await PendingOperation.id('comment:$postId', text),
        },
      );
      await PendingOperation.complete('comment:$postId');
      return (
        comment: PostComment.fromJson(
          Map<String, dynamic>.from(res.data['data']),
        ),
        count: (res.data['meta']['commentCount'] as num).toInt(),
      );
    } on DioException catch (e) {
      if (PendingOperation.definitiveRejection(e)) {
        await PendingOperation.complete('comment:$postId');
      }
      throw apiFailureFrom(e, 'No se pudo comentar.');
    }
  }

  /// GET /feed paginado por cursor.
  Future<FeedPage> fetchFeed({String? cursor, int limit = 20}) async {
    try {
      final res = await ApiClient.dio.get(
        '/posts',
        queryParameters: {'limit': limit, 'cursor': ?cursor},
      );
      final list = (res.data['data'] as List?) ?? const [];
      final meta = res.data['meta'];
      final next = meta is Map ? meta['nextCursor']?.toString() : null;
      return FeedPage(
        posts: list
            .map((p) => Post.fromJson(Map<String, dynamic>.from(p as Map)))
            .toList(),
        nextCursor: next,
      );
    } on DioException catch (e) {
      throw apiFailureFrom(e, 'No se pudo cargar el muro.');
    }
  }

  Future<Post> createPost(
    String text, {
    String? groupId,
    String? questionId,
  }) async {
    try {
      final res = await ApiClient.dio.post(
        '/posts',
        data: {
          'text': text,
          'groupId': ?groupId,
          'questionId': ?questionId,
          'requestId': await PendingOperation.id(
            'post:${groupId ?? 'public'}',
            questionId == null ? text : '$questionId:$text',
          ),
        },
      );
      await PendingOperation.complete('post:${groupId ?? 'public'}');
      return Post.fromJson(Map<String, dynamic>.from(res.data['data']));
    } on DioException catch (e) {
      if (PendingOperation.definitiveRejection(e)) {
        await PendingOperation.complete('post:${groupId ?? 'public'}');
      }
      throw apiFailureFrom(e, 'No se pudo publicar.');
    }
  }

  Future<({bool liked, int likeCount})> toggleLike(
    String postId, {
    required bool liked,
  }) async {
    try {
      final res = await ApiClient.dio.post(
        '/posts/$postId/like',
        data: {'liked': liked},
      );
      final d = Map<String, dynamic>.from(res.data['data']);
      return (
        liked: d['liked'] == true,
        likeCount: (d['likeCount'] as num?)?.toInt() ?? 0,
      );
    } on DioException catch (e) {
      throw apiFailureFrom(e, 'No se pudo registrar tu me gusta.');
    }
  }

  Future<int> changeComment(String postId, String id, String? text) async {
    final url = '/posts/$postId/comments/$id';
    try {
      final response = text == null
          ? await ApiClient.dio.delete(url)
          : await ApiClient.dio.patch(url, data: {'text': text});
      return response.data['data']['commentCount'] as int;
    } on DioException catch (e) {
      throw apiFailureFrom(e, 'No se pudo actualizar el comentario.');
    }
  }

  Future<List<PostComment>> fetchComments(String postId) async {
    try {
      final res = await ApiClient.dio.get('/posts/$postId/comments');
      final list = (res.data['data'] as List?) ?? const [];
      return list
          .map((c) => PostComment.fromJson(Map<String, dynamic>.from(c as Map)))
          .toList();
    } on DioException catch (e) {
      throw apiFailureFrom(e, 'No se pudieron cargar los comentarios.');
    }
  }

  Future<PostComment> addComment(String postId, String text) async {
    try {
      final res = await ApiClient.dio.post(
        '/posts/$postId/comments',
        data: {
          'text': text,
          'requestId': await PendingOperation.id('comment:$postId', text),
        },
      );
      await PendingOperation.complete('comment:$postId');
      return PostComment.fromJson(Map<String, dynamic>.from(res.data['data']));
    } on DioException catch (e) {
      throw apiFailureFrom(e, 'No se pudo comentar.');
    }
  }
}
