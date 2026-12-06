import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/l10n/l10n.dart';
import '../../core/l10n/system_text.dart';
import '../../core/theme/wf_colors.dart';
import '../../core/widgets/aprueba_symbols.dart';
import '../../core/widgets/avatar_circle.dart';
import '../../core/utils/format_utils.dart';
import '../../data/social_models.dart';

class SocialPostCard extends StatelessWidget {
  const SocialPostCard({
    super.key,
    required this.post,
    required this.onLike,
    required this.onOpen,
  });
  final Post post;
  final Future<void> Function() onLike, onOpen;
  @override
  Widget build(BuildContext context) {
    final c = WfColors.of(context);
    final p = post;

    return Padding(
      padding: const EdgeInsets.only(top: 11),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AvatarCircle(
                    name: systemText(context, p.authorName),
                    color: p.authorColor,
                    size: 40,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          systemText(context, p.authorName),
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          timeAgo(p.createdAt, english: isEnglish(context)),
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: c.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                p.contentDeleted
                    ? tr(context, 'Publicación eliminada', 'Post deleted')
                    : p.text,
                style: GoogleFonts.inter(fontSize: 15, height: 1.55),
              ),
              if (p.questionStatement != null) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: c.bg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: c.line),
                  ),
                  child: Text(
                    p.questionStatement!,
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              const Divider(height: 24),
              Wrap(
                spacing: 14,
                runSpacing: 8,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: onLike,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 4,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            ApruebaSymbols.spark,
                            size: 16,
                            color: p.userLiked ? c.brand : c.muted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${(p.userLiked ? tr(context, 'Quitar Me gusta', 'Unlike') : tr(context, 'Me gusta', 'Like'))} · ${p.likeCount}',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: p.userLiked
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: p.userLiked ? c.brand : c.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: onOpen,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 4,
                      ),
                      child: Text(
                        '${tr(context, 'Comentarios', 'Comments')} · ${p.commentCount}',
                        style: GoogleFonts.inter(fontSize: 12, color: c.muted),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
