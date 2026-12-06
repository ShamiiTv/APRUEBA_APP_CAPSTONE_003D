import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/wf_colors.dart';
import 'aprueba_symbols.dart';

class SocialComposer extends StatelessWidget {
  const SocialComposer({
    super.key,
    required this.controller,
    required this.title,
    required this.hint,
    required this.visibility,
    required this.posting,
    required this.onPublish,
  });
  final TextEditingController controller;
  final String title, hint, visibility;
  final bool posting;
  final VoidCallback onPublish;

  @override
  Widget build(BuildContext context) {
    final c = WfColors.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xff9875df), width: 3)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    ApruebaSymbols.chat,
                    color: Color(0xff9875df),
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                enabled: !posting,
                minLines: 2,
                maxLines: 5,
                maxLength: 3000,
                decoration: InputDecoration(hintText: hint),
              ),
              const SizedBox(height: 4),
              Text(
                visibility,
                style: TextStyle(fontSize: 12, height: 1.5, color: c.muted),
              ),
              const SizedBox(height: 14),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) => FilledButton(
                  onPressed: posting || value.text.trim().isEmpty
                      ? null
                      : onPublish,
                  child: posting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(tr(context, 'Publicar', 'Post')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SocialFeedHeading extends StatelessWidget {
  const SocialFeedHeading({super.key, this.onRefresh});
  final VoidCallback? onRefresh;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 10),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              tr(context, 'Publicaciones', 'Posts'),
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        if (onRefresh != null)
          IconButton(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: tr(context, 'Actualizar publicaciones', 'Refresh posts'),
          ),
      ],
    ),
  );
}
