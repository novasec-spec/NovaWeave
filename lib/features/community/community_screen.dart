import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import '../profile/profile_store.dart';
import 'community_store.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  String? _tagFilter;

  Future<void> _newPost() async {
    final profile = context.read<ProfileStore>();
    final store = context.read<CommunityStore>();
    final bodyCtrl = TextEditingController();
    final tagsCtrl = TextEditingController();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Share with AgriCommunity'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: bodyCtrl,
                minLines: 3,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: 'Technique, experience, question or idea',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: tagsCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tags (comma separated)',
                  hintText: 'maize, storage, question',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Post'),
          ),
        ],
      ),
    );

    final body = bodyCtrl.text.trim();
    final tags = tagsCtrl.text
        .split(',')
        .map((t) => t.trim().toLowerCase())
        .where((t) => t.isNotEmpty)
        .toSet()
        .toList();
    bodyCtrl.dispose();
    tagsCtrl.dispose();

    if (submitted == true && body.isNotEmpty) {
      await store.addPost(
        authorName: profile.displayName,
        authorRole: profile.role,
        body: body,
        tags: tags,
      );
    }
  }

  Future<void> _openComments(CommunityPost post) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => _CommentsSheet(postId: post.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CommunityStore>();
    final theme = Theme.of(context);
    final posts = store.postsTagged(_tagFilter);

    return Scaffold(
      appBar: AppBar(title: const Text('AgriCommunity')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _newPost,
        icon: const Icon(Icons.edit_outlined),
        label: const Text('Share'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          if (store.allTags.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _tagFilter == null,
                  onSelected: (_) => setState(() => _tagFilter = null),
                ),
                for (final tag in store.allTags)
                  FilterChip(
                    label: Text('#$tag'),
                    selected: _tagFilter == tag,
                    onSelected: (_) => setState(() => _tagFilter = tag),
                  ),
              ],
            ),
          const SizedBox(height: 12),
          if (posts.isEmpty)
            const EmptyState(
              icon: Icons.forum_outlined,
              message: 'No posts with this tag yet. Be the first to share.',
            ),
          for (final post in posts)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          child: Text(
                            post.authorName.characters.first.toUpperCase(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                post.authorName,
                                style: theme.textTheme.titleSmall,
                              ),
                              Text(
                                '${post.authorRole} · ${_ago(post.createdAt)}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        if (post.isSample)
                          const Chip(
                            label: Text('Sample'),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(post.body),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final tag in post.tags)
                          Text(
                            '#$tag',
                            style: TextStyle(color: theme.colorScheme.primary),
                          ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        TextButton.icon(
                          onPressed: () => store.toggleLike(post.id),
                          icon: Icon(
                            post.likedByMe
                                ? Icons.thumb_up
                                : Icons.thumb_up_outlined,
                            size: 18,
                          ),
                          label: Text('${post.likes}'),
                        ),
                        TextButton.icon(
                          onPressed: () => _openComments(post),
                          icon: const Icon(Icons.chat_bubble_outline, size: 18),
                          label: Text('${post.comments.length}'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  static String _ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'just now';
    if (d.inHours < 1) return '${d.inMinutes}m ago';
    if (d.inDays < 1) return '${d.inHours}h ago';
    return '${d.inDays}d ago';
  }
}

class _CommentsSheet extends StatefulWidget {
  const _CommentsSheet({required this.postId});

  final String postId;

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    await context.read<CommunityStore>().addComment(
      postId: widget.postId,
      authorName: context.read<ProfileStore>().displayName,
      body: text,
    );
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CommunityStore>();
    final post = store.posts.where((p) => p.id == widget.postId).firstOrNull;
    final comments = post?.comments ?? const <CommunityComment>[];
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Comments', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (comments.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('No comments yet.'),
            )
          else
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final c in comments)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(c.authorName),
                      subtitle: Text(c.body),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  decoration: const InputDecoration(hintText: 'Add a comment'),
                  onSubmitted: (_) => _send(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(onPressed: _send, icon: const Icon(Icons.send)),
            ],
          ),
        ],
      ),
    );
  }
}
