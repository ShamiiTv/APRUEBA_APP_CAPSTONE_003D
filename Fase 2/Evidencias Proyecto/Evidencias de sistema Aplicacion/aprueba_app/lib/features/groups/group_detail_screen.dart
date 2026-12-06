import '../../core/widgets/section_header.dart';
import '../../core/widgets/social_composer.dart';
import '../community/social_post_card.dart';
import '../community/community_providers.dart';
import 'group_invitation_card.dart';
import 'group_practice_statistics.dart';
import '../../core/widgets/aprueba_symbols.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/wf_colors.dart';
import '../../core/utils/tier_names.dart';
import '../../core/widgets/content_skeleton.dart';
import '../../data/social_models.dart';
import 'groups_providers.dart';
import 'groups_screen.dart' show publicGroupsProvider;
import '../community/post_comments_sheet.dart';

class GroupDetailScreen extends ConsumerStatefulWidget {
  const GroupDetailScreen({super.key, required this.group});
  final StudyGroup group;
  @override
  ConsumerState<GroupDetailScreen> createState() => _GroupDetailState();
}

class _GroupDetailState extends ConsumerState<GroupDetailScreen> {
  Map<String, dynamic>? details;
  List<Post> posts = [];
  String? _nextCursor;
  bool _loadingMore = false;
  String? error;
  bool loading = true;
  bool _refreshingStats = false;
  final _postText = TextEditingController();
  bool _posting = false;
  final Set<String> _liking = {};
  @override
  void dispose() {
    _postText.dispose();
    super.dispose();
  }

  Future<void> _publishGroupPost() async {
    if (_posting || _postText.text.trim().isEmpty) return;
    setState(() => _posting = true);
    try {
      final post = await ref
          .read(communityRepositoryProvider)
          .createPost(_postText.text.trim(), groupId: widget.group.id);
      if (mounted) {
        setState(() {
          posts = [post, ...posts];
          _postText.clear();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  Future<void> _like(Post post) async {
    if (_liking.contains(post.id)) return;
    setState(() => _liking.add(post.id));
    try {
      final result = await ref
          .read(communityRepositoryProvider)
          .toggleLike(post.id, liked: !post.userLiked);
      if (mounted) {
        setState(
          () => posts = [
            for (final p in posts)
              p.id == post.id
                  ? p.copyWith(
                      userLiked: result.liked,
                      likeCount: result.likeCount,
                    )
                  : p,
          ],
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _liking.remove(post.id));
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final repo = ref.read(groupsRepositoryProvider);
      final result = await repo.details(widget.group.id);
      final feed = await repo.groupPostsPage(widget.group.id);
      if (mounted) {
        setState(() {
          details = result;
          posts = feed.posts;
          _nextCursor = feed.nextCursor;
          error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _leave() async {
    final c = WfColors.of(context);
    final isOwner =
        widget.group.ownerId.isNotEmpty && (details?['role'] == 'owner');
    final alone =
        ((details?['memberCount'] as num?)?.toInt() ??
            widget.group.memberCount) <=
        1;

    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr(ctx, '¿Salir del grupo?', 'Leave this group?'),
                style: GoogleFonts.montserrat(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: c.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                alone
                    ? tr(
                        ctx,
                        'Eres el único integrante: al salir, el grupo quedará archivado.',
                        'You are the only member: if you leave, the group will be archived.',
                      )
                    : isOwner
                    ? tr(
                        ctx,
                        'Eres el dueño: al salir, la propiedad pasará a otro integrante.',
                        'You are the owner: if you leave, ownership will pass to another member.',
                      )
                    : tr(
                        ctx,
                        'Dejarás de ver este grupo y su muro. Puedes volver a unirte con el código.',
                        'You will no longer see this group or its wall. You can rejoin with the code.',
                      ),
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: c.muted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: c.danger,
                    foregroundColor: WfColors.readableForeground(
                      Colors.white,
                      c.danger,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: GoogleFonts.montserrat(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(tr(ctx, 'Salir', 'Leave')),
                ),
              ),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(
                    tr(ctx, 'Cancelar', 'Cancel'),
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w800,
                      color: c.brand,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (yes != true) return;
    try {
      await ref
          .read(groupsRepositoryProvider)
          .removeMember(widget.group.id, '');
      ref.invalidate(groupsProvider);
      ref.invalidate(publicGroupsProvider);
      if (mounted) context.go('/groups');
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  Future<void> _comments(Post post) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => PostCommentsSheet(
        postId: post.id,
        onCountChanged: (count) {
          if (mounted) {
            setState(
              () => posts = [
                for (final p in posts)
                  p.id == post.id ? p.copyWith(commentCount: count) : p,
              ],
            );
          }
        },
      ),
    );
  }

  Future<void> _morePosts() async {
    if (_nextCursor == null || _loadingMore) return;
    setState(() => _loadingMore = true);
    try {
      final page = await ref
          .read(groupsRepositoryProvider)
          .groupPostsPage(widget.group.id, cursor: _nextCursor);
      if (mounted) {
        setState(() {
          posts = {
            for (final p in [...posts, ...page.posts]) p.id: p,
          }.values.toList();
          _nextCursor = page.nextCursor;
        });
      }
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _refreshStats() async {
    if (_refreshingStats) return;
    setState(() => _refreshingStats = true);
    try {
      final result = await ref
          .read(groupsRepositoryProvider)
          .details(widget.group.id);
      if (mounted) setState(() => details = result);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _refreshingStats = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = WfColors.of(context);
    final g = widget.group;
    const subjects = {
      'm1': 'Matemática M1',
      'm2': 'Matemática M2',
      'lectora': 'Competencia Lectora',
      'cien': 'Ciencias',
      'hist': 'Historia',
    };
    final subject = testName(
      context,
      g.subjectTestId,
      subjects[g.subjectTestId] ?? g.subject,
    );
    final members = (details?['members'] as List? ?? [])
        .map((m) => Map<String, dynamic>.from(m as Map))
        .toList();
    final count = (details?['memberCount'] as num?)?.toInt() ?? g.memberCount;
    final privacy = details?['visibility'] == 'public'
        ? tr(context, 'Grupo público', 'Public group')
        : tr(context, 'Grupo privado', 'Private group');
    return Scaffold(
      appBar: AppBar(
        title: Text(tr(context, 'Grupo de estudio', 'Study group')),
        actions: [
          IconButton(
            onPressed: loading || _refreshingStats ? null : _refreshStats,
            tooltip: tr(
              context,
              'Actualizar estadísticas del grupo',
              'Refresh group statistics',
            ),
            icon: _refreshingStats
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: loading
          ? const ContentSkeleton(kind: 'cards')
          : error != null
          ? Center(
              child: TextButton(
                onPressed: _load,
                child: Text('$error · ${tr(context, 'Reintentar', 'Retry')}'),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                SectionHeader(
                  details?['name']?.toString() ?? g.name,
                  Icons.groups_outlined,
                  subtitle:
                      '${tr(context, '$subject · $count miembros', '$subject · $count members')}\n$privacy',
                ),
                if ((details?['description'] ?? '').toString().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    details!['description'].toString(),
                    style: TextStyle(color: c.muted, height: 1.5),
                  ),
                ],
                const SizedBox(height: 20),
                GroupInvitationCard(
                  code: details?['inviteCode']?.toString() ?? g.id,
                  onLeave: _leave,
                ),
                const SizedBox(height: 20),
                GroupPracticeStatistics(
                  statistics: details?['statistics'] is Map
                      ? Map<String, dynamic>.from(details!['statistics'] as Map)
                      : null,
                  members: members,
                ),
                const SizedBox(height: 26),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(ApruebaSymbols.chat, color: c.brand, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        tr(
                          context,
                          'Preguntas compartidas y conversación',
                          'Shared questions and discussion',
                        ),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SocialComposer(
                  controller: _postText,
                  title: tr(
                    context,
                    'Comparte una pregunta o duda con tu grupo',
                    'Share a question with your group',
                  ),
                  hint: tr(
                    context,
                    'Publicar en el grupo',
                    'Post in the group',
                  ),
                  visibility: tr(
                    context,
                    'Solo los miembros de este grupo pueden ver esta publicación.',
                    'Only members of this group can see this post.',
                  ),
                  posting: _posting,
                  onPublish: _publishGroupPost,
                ),
                SocialFeedHeading(onRefresh: _load),
                if (posts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      tr(
                        context,
                        'Todavía no hay publicaciones.',
                        'No posts yet.',
                      ),
                      style: TextStyle(color: c.muted),
                    ),
                  ),
                for (final post in posts)
                  SocialPostCard(
                    key: ValueKey(post.id),
                    post: post,
                    onLike: () => _like(post),
                    onOpen: () => _comments(post),
                  ),
                if (_nextCursor != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: OutlinedButton(
                      onPressed: _loadingMore ? null : _morePosts,
                      child: Text(
                        tr(
                          context,
                          'Ver publicaciones anteriores',
                          'Older posts',
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
