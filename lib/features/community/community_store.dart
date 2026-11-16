import 'package:flutter/foundation.dart';

import '../../core/storage/local_store.dart';

class CommunityComment {
  const CommunityComment({
    required this.id,
    required this.authorName,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String authorName;
  final String body;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'authorName': authorName,
    'body': body,
    'createdAt': createdAt.toIso8601String(),
  };

  factory CommunityComment.fromJson(Map<String, dynamic> j) => CommunityComment(
    id: j['id'] as String,
    authorName: j['authorName'] as String,
    body: j['body'] as String,
    createdAt: DateTime.parse(j['createdAt'] as String),
  );
}

class CommunityPost {
  CommunityPost({
    required this.id,
    required this.authorName,
    required this.authorRole,
    required this.body,
    required this.tags,
    required this.createdAt,
    this.likes = 0,
    this.likedByMe = false,
    this.isSample = false,
    List<CommunityComment>? comments,
  }) : comments = comments ?? [];

  final String id;
  final String authorName;
  final String authorRole;
  final String body;
  final List<String> tags;
  final DateTime createdAt;
  final bool isSample;
  int likes;
  bool likedByMe;
  final List<CommunityComment> comments;

  Map<String, dynamic> toJson() => {
    'id': id,
    'authorName': authorName,
    'authorRole': authorRole,
    'body': body,
    'tags': tags,
    'createdAt': createdAt.toIso8601String(),
    'likes': likes,
    'likedByMe': likedByMe,
    'isSample': isSample,
    'comments': comments.map((c) => c.toJson()).toList(),
  };

  factory CommunityPost.fromJson(Map<String, dynamic> j) => CommunityPost(
    id: j['id'] as String,
    authorName: j['authorName'] as String,
    authorRole: j['authorRole'] as String,
    body: j['body'] as String,
    tags: (j['tags'] as List).cast<String>(),
    createdAt: DateTime.parse(j['createdAt'] as String),
    likes: j['likes'] as int? ?? 0,
    likedByMe: j['likedByMe'] as bool? ?? false,
    isSample: j['isSample'] as bool? ?? false,
    comments: [
      for (final c in (j['comments'] as List? ?? const []))
        CommunityComment.fromJson((c as Map).cast<String, dynamic>()),
    ],
  );
}

/// Community feed state. Posts persist on-device; a server sync can replace
/// the storage layer without changing the UI.
class CommunityStore extends ChangeNotifier {
  CommunityStore(this._local);

  static const _key = 'community.posts.v1';
  final LocalStore _local;
  final List<CommunityPost> _posts = [];

  List<CommunityPost> get posts => List.unmodifiable(_posts);

  List<String> get allTags {
    final tags = <String>{for (final p in _posts) ...p.tags};
    return tags.toList()..sort();
  }

  List<CommunityPost> postsTagged(String? tag) {
    final list = tag == null
        ? _posts
        : _posts.where((p) => p.tags.contains(tag));
    return list.toList();
  }

  Future<void> load() async {
    final raw = _local.readJson(_key);
    _posts.clear();
    if (raw is List) {
      for (final item in raw) {
        try {
          _posts.add(
            CommunityPost.fromJson((item as Map).cast<String, dynamic>()),
          );
        } catch (_) {
          // Skip corrupt entries instead of failing the whole feed.
        }
      }
    }
    if (_posts.isEmpty) {
      _posts.addAll(_seedPosts());
      await _save();
    }
    notifyListeners();
  }

  Future<void> addPost({
    required String authorName,
    required String authorRole,
    required String body,
    required List<String> tags,
  }) async {
    _posts.insert(
      0,
      CommunityPost(
        id: _newId(),
        authorName: authorName,
        authorRole: authorRole,
        body: body.trim(),
        tags: tags,
        createdAt: DateTime.now(),
      ),
    );
    await _save();
    notifyListeners();
  }

  Future<void> toggleLike(String postId) async {
    final post = _find(postId);
    if (post == null) return;
    post.likedByMe = !post.likedByMe;
    post.likes += post.likedByMe ? 1 : -1;
    await _save();
    notifyListeners();
  }

  Future<void> addComment({
    required String postId,
    required String authorName,
    required String body,
  }) async {
    final post = _find(postId);
    if (post == null) return;
    post.comments.add(
      CommunityComment(
        id: _newId(),
        authorName: authorName,
        body: body.trim(),
        createdAt: DateTime.now(),
      ),
    );
    await _save();
    notifyListeners();
  }

  CommunityPost? _find(String id) {
    for (final p in _posts) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> _save() =>
      _local.writeJson(_key, _posts.map((p) => p.toJson()).toList());

  static String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

  static List<CommunityPost> _seedPosts() {
    final now = DateTime.now();
    return [
      CommunityPost(
        id: 'sample-1',
        authorName: 'NovaWeave Demo',
        authorRole: 'Farmer',
        body:
            'Sample post: 8 cm of dry grass mulch around tomato beds cut my watering '
            'in half and reduced soil splash that spreads early blight.',
        tags: const ['tomato', 'water', 'practice'],
        createdAt: now.subtract(const Duration(days: 2)),
        likes: 12,
        isSample: true,
      ),
      CommunityPost(
        id: 'sample-2',
        authorName: 'NovaWeave Demo',
        authorRole: 'Student',
        body:
            'Sample question: what moisture level do you aim for before sealing '
            'shelled groundnuts in jute bags?',
        tags: const ['groundnut', 'storage', 'question'],
        createdAt: now.subtract(const Duration(days: 1)),
        likes: 4,
        isSample: true,
      ),
      CommunityPost(
        id: 'sample-3',
        authorName: 'NovaWeave Demo',
        authorRole: 'Innovator',
        body:
            'Sample tutorial idea: a cabinet solar dryer with a black absorber plate '
            'and screened trays can dry mango slices without a motor.',
        tags: const ['mango', 'processing', 'innovation'],
        createdAt: now.subtract(const Duration(hours: 6)),
        likes: 9,
        isSample: true,
      ),
    ];
  }
}
