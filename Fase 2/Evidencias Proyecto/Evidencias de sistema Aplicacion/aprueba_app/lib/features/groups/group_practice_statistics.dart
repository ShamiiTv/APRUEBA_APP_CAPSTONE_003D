import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/wf_colors.dart';
import '../../core/widgets/aprueba_symbols.dart';
import '../../core/widgets/avatar_circle.dart';

class GroupPracticeStatistics extends StatelessWidget {
  const GroupPracticeStatistics({
    super.key,
    required this.statistics,
    required this.members,
  });
  final Map<String, dynamic>? statistics;
  final List<Map<String, dynamic>> members;

  num? _number(dynamic value) => value is num && value.isFinite ? value : null;
  String _accuracy(
    BuildContext context,
    dynamic value, {
    bool available = true,
  }) {
    final number = _number(value);
    if (number == null) {
      return available
          ? tr(context, 'Sin práctica registrada', 'No practice yet')
          : '—';
    }
    return '${number.toStringAsFixed(number % 1 == 0 ? 0 : 1)}%';
  }

  Widget _metric(
    BuildContext context, {
    required String label,
    required String value,
    required String hint,
    required Color accent,
  }) {
    final c = WfColors.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color.lerp(c.bg, accent, .06),
        border: Border(
          top: BorderSide(color: accent, width: 3),
          left: BorderSide(color: c.line),
          right: BorderSide(color: c.line),
          bottom: BorderSide(color: c.line),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: c.muted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: value.length > 12 ? 16 : 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            hint,
            style: TextStyle(color: c.muted, fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = WfColors.of(context);
    final answered = _number(statistics?['answered']);
    final correct = _number(statistics?['correct']);
    final cards = [
      _metric(
        context,
        label: tr(context, 'Aciertos del grupo', 'Group accuracy'),
        value: _accuracy(
          context,
          statistics?['accuracy'],
          available: statistics != null,
        ),
        hint: tr(
          context,
          'Respuestas correctas: ${correct?.toInt() ?? '—'}',
          'Correct answers: ${correct?.toInt() ?? '—'}',
        ),
        accent: c.brand,
      ),
      _metric(
        context,
        label: tr(context, 'Tu resultado', 'Your result'),
        value: _accuracy(
          context,
          statistics?['myAccuracy'],
          available: statistics != null,
        ),
        hint: tr(context, 'En la materia del grupo', 'In this group’s subject'),
        accent: c.success,
      ),
      _metric(
        context,
        label: tr(context, 'Respuestas del equipo', 'Team answers'),
        value: answered?.toInt().toString() ?? '—',
        hint: tr(
          context,
          'Primeras respuestas en esta materia',
          'First answers in this subject',
        ),
        accent: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xffa78bfa)
            : const Color(0xff7c3aed),
      ),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(ApruebaSymbols.chart, color: c.brand, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      tr(
                        context,
                        'Estadísticas de práctica',
                        'Practice statistics',
                      ),
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              tr(
                context,
                'Una vista compartida de la práctica en esta materia.',
                'A shared view of practice in this subject.',
              ),
              style: TextStyle(color: c.muted, fontSize: 12, height: 1.5),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) => constraints.maxWidth >= 640
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < cards.length; i++) ...[
                          if (i > 0) const SizedBox(width: 12),
                          Expanded(child: cards[i]),
                        ],
                      ],
                    )
                  : Column(
                      children: [
                        for (var i = 0; i < cards.length; i++) ...[
                          if (i > 0) const SizedBox(height: 12),
                          cards[i],
                        ],
                      ],
                    ),
            ),
            const SizedBox(height: 14),
            Text(
              tr(
                context,
                'Incluye práctica anterior al ingreso al grupo. Estas estadísticas no equivalen a un puntaje PAES.',
                'Includes practice before joining the group. These statistics are not a PAES score.',
              ),
              style: TextStyle(color: c.muted, fontSize: 11, height: 1.6),
            ),
            const SizedBox(height: 22),
            Text(
              tr(context, 'Miembros', 'Members'),
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            for (final member in members)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: c.line),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AvatarCircle(
                          name:
                              member['name']?.toString() ??
                              tr(context, 'Estudiante', 'Student'),
                          color: c.brand,
                          size: 34,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            member['name']?.toString() ??
                                tr(context, 'Estudiante', 'Student'),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: member['role'] == 'owner'
                                ? const Color(0xfff5af41)
                                : c.soft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            member['role'] == 'owner'
                                ? tr(context, 'Líder', 'Leader')
                                : tr(context, 'Miembro', 'Member'),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: member['role'] == 'owner'
                                  ? const Color(0xff1a365d)
                                  : c.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        Text(
                          tr(
                            context,
                            'Respuestas: ${_number(member['answered'])?.toInt() ?? '—'}',
                            'Answers: ${_number(member['answered'])?.toInt() ?? '—'}',
                          ),
                          style: TextStyle(fontSize: 12, color: c.muted),
                        ),
                        Text(
                          tr(
                            context,
                            'Correctas: ${_accuracy(context, member['accuracy'])}',
                            'Correct: ${_accuracy(context, member['accuracy'])}',
                          ),
                          style: TextStyle(fontSize: 12, color: c.muted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
