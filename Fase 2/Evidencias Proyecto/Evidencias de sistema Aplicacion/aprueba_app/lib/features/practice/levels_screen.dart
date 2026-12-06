import '../../core/widgets/content_skeleton.dart';
import '../../core/theme/wf_colors.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/l10n.dart';
import '../../core/network/api_client.dart';

class LevelsRepository {
  Future<List<dynamic>> fetch(String test) async =>
      (await ApiClient.dio.get(
            '/practice/levels',
            queryParameters: {'testId': test},
          )).data['data']
          as List;
}

final levelsRepositoryProvider = Provider((ref) => LevelsRepository());

class LevelsScreen extends ConsumerStatefulWidget {
  const LevelsScreen({super.key, this.initialTest = 'm1'});
  final String initialTest;
  @override
  ConsumerState<LevelsScreen> createState() => _LevelsState();
}

class _LevelsState extends ConsumerState<LevelsScreen> {
  String test = 'm1';
  late Future<List<dynamic>> levels;
  Future<List<dynamic>> load() =>
      ref.read(levelsRepositoryProvider).fetch(test);

  @override
  void initState() {
    super.initState();
    test = widget.initialTest;
    levels = load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(tr(context, 'Dificultad de práctica', 'Difficulty levels')),
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          tr(
            context,
            'Tu plan permite elegir el nivel en las pruebas con acceso ilimitado. En las demás se combinan los tres niveles.',
            'Choose a level for subjects with unlimited access. Other subjects mix all three levels.',
          ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          decoration: InputDecoration(labelText: tr(context, 'Prueba', 'Test')),
          initialValue: test,
          items: [
            DropdownMenuItem(value: 'm1', child: Text('M1')),
            DropdownMenuItem(value: 'm2', child: Text('M2')),
            DropdownMenuItem(
              value: 'lectora',
              child: Text(tr(context, 'Competencia Lectora', 'Reading')),
            ),
            DropdownMenuItem(
              value: 'cien',
              child: Text(tr(context, 'Ciencias', 'Science')),
            ),
            DropdownMenuItem(
              value: 'hist',
              child: Text(tr(context, 'Historia', 'History')),
            ),
          ],
          onChanged: (value) => setState(() {
            test = value!;
            levels = load();
          }),
        ),
        FutureBuilder<List<dynamic>>(
          future: levels,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text(
                tr(
                  context,
                  'No se pudieron cargar los niveles.',
                  'Could not load levels.',
                ),
              );
            }
            if (snapshot.connectionState == ConnectionState.waiting ||
                !snapshot.hasData) {
              return const ContentSkeleton(kind: 'levels', inline: true);
            }
            return Column(
              children: [
                if (snapshot.data!.any(
                      (level) => (level['available'] as num) > 0,
                    ) &&
                    !snapshot.data!.any(
                      (level) => level['unlocked'] == true,
                    )) ...[
                  const SizedBox(height: 16),
                  Text(
                    tr(
                      context,
                      'En esta materia practicas con dificultad aleatoria: básica, intermedia y avanzada.',
                      'This subject mixes basic, intermediate and advanced questions.',
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => context.go('/practice?testId=$test'),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      tr(
                        context,
                        'Practicar esta materia',
                        'Practice this subject',
                      ),
                    ),
                  ),
                ],
                for (final level in snapshot.data!)
                  Card(
                    margin: const EdgeInsets.only(top: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(color: WfColors.of(context).line),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      trailing:
                          level['unlocked'] == true &&
                              (level['available'] as num) > 0
                          ? const Icon(Icons.arrow_forward_rounded)
                          : null,
                      leading: Icon(
                        (level['available'] as num) == 0
                            ? Icons.inventory_2_outlined
                            : level['unlocked'] == true
                            ? Icons.play_circle_outline
                            : Icons.lock,
                      ),
                      title: Text(
                        level['id'] == 'd1'
                            ? tr(context, 'Básica', 'Basic')
                            : level['id'] == 'd2'
                            ? tr(context, 'Intermedia', 'Intermediate')
                            : tr(context, 'Avanzada', 'Advanced'),
                      ),
                      subtitle: Text(
                        tr(
                          context,
                          (level['available'] as num) == 0
                              ? 'Sin preguntas disponibles'
                              : "${level['correct']} ${level['correct'] == 1 ? 'acierto' : 'aciertos'} · ${level['available']} preguntas",
                          (level['available'] as num) == 0
                              ? 'No questions available'
                              : "${level['correct']} correct · ${level['available']} questions",
                        ),
                      ),
                      onTap:
                          level['unlocked'] == true &&
                              (level['available'] as num) > 0
                          ? () => context.go(
                              '/practice?testId=$test&difficulty=${level['id']}',
                            )
                          : null,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    ),
  );
}
