import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/wf_colors.dart';

class GroupInvitationCard extends StatefulWidget {
  const GroupInvitationCard({
    super.key,
    required this.code,
    required this.onLeave,
  });
  final String code;
  final VoidCallback onLeave;
  @override
  State<GroupInvitationCard> createState() => _GroupInvitationCardState();
}

class _GroupInvitationCardState extends State<GroupInvitationCard> {
  bool _showCode = false;
  Future<void> _copy(bool link) async {
    final value = link
        ? Uri.https('aprueba.shamiiplay.com', '/invitacion', {
            'codigo': widget.code,
          }).toString()
        : widget.code;
    try {
      await Clipboard.setData(ClipboardData(text: value));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            link
                ? tr(
                    context,
                    'Enlace de invitación copiado.',
                    'Invitation link copied.',
                  )
                : tr(
                    context,
                    'Código de invitación copiado.',
                    'Invitation code copied.',
                  ),
          ),
        ),
      );
    } on PlatformException {
      if (!mounted) return;
      setState(() => _showCode = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              context,
              'No se pudo copiar. Puedes seleccionar el código completo.',
              'Could not copy. You can select the full code.',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = WfColors.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xfff5af41), width: 3)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                tr(context, 'Invita a tu equipo', 'Invite your study team'),
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                tr(
                  context,
                  'Comparte el enlace para que tus compañeros puedan unirse a este grupo.',
                  'Share the invitation link so your classmates can join this group.',
                ),
                style: TextStyle(color: c.muted, height: 1.5),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => _copy(true),
                icon: const Icon(Icons.link_rounded),
                label: Text(
                  tr(
                    context,
                    'Copiar enlace de invitación',
                    'Copy invitation link',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => _copy(false),
                icon: const Icon(Icons.copy_rounded),
                label: Text(
                  tr(
                    context,
                    'Copiar código completo',
                    'Copy full invitation code',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: widget.onLeave,
                style: OutlinedButton.styleFrom(
                  foregroundColor: c.danger,
                  side: BorderSide(color: c.danger, width: 1.5),
                ),
                icon: const Icon(Icons.logout_rounded),
                label: Text(tr(context, 'Salir del grupo', 'Leave group')),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() => _showCode = !_showCode),
                  icon: Icon(
                    _showCode
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                  ),
                  label: Text(
                    _showCode
                        ? tr(context, 'Ocultar código', 'Hide code')
                        : tr(
                            context,
                            'Ver código de invitación',
                            'View invitation code',
                          ),
                  ),
                ),
              ),
              if (_showCode)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.soft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SelectableText(
                    widget.code,
                    style: TextStyle(color: c.ink, fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
