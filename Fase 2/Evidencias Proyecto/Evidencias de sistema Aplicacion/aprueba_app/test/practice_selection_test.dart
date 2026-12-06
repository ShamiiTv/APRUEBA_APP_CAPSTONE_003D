import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:aprueba_app/core/theme/app_theme.dart';
import 'package:aprueba_app/data/practice_models.dart';
import 'package:aprueba_app/features/practice/practice_screen.dart';
import 'package:aprueba_app/features/practice/practice_repository.dart';
import 'package:aprueba_app/features/practice/practice_providers.dart';
import 'package:aprueba_app/features/practice/levels_screen.dart';

NextQuestion question(String test, String level) => NextQuestion(
  question: PracticeQuestion.fromJson({
    'id': '$test-$level',
    'testId': test,
    'difficulty': level,
    'statement': 'Pregunta $test $level',
    'options': ['Primera', 'Segunda'],
  }),
  allCompleted: false,
  quota: const QuotaInfo(used: 0, max: null, unlimited: true, nextStep: null),
);

class SelectionRepository extends PracticeRepository {
  final calls = <String>[];
  final pending = <String, Completer<NextQuestion>>{};
  @override
  Future<NextQuestion> nextForTest(String testId, String difficulty) async {
    final key = '$testId/$difficulty';
    calls.add(key);
    return pending[key]?.future ?? question(testId, difficulty);
  }

  @override
  Future<List<PracticeTest>> fetchTests() async => [
    for (final id in ['lectora', 'm1', 'm2'])
      PracticeTest(id: id, label: id, color: Colors.blue, hasQuestions: true),
  ];
}

class SelectionLevels extends LevelsRepository {
  SelectionLevels({this.paid = true});
  final bool paid;
  @override
  Future<List<dynamic>> fetch(String test) async => [
    for (final id in ['d1', 'd2', 'd3'])
      {'id': id, 'available': 10, 'correct': 0, 'unlocked': paid},
  ];
}

Future<GoRouter> start(
  WidgetTester tester,
  SelectionRepository repo, {
  bool paid = true,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final router = GoRouter(
    initialLocation: '/practice?testId=lectora&difficulty=d2',
    routes: [
      GoRoute(
        path: '/practice',
        builder: (_, state) => PracticeScreen(
          initialTest: state.uri.queryParameters['testId'],
          initialDifficulty: state.uri.queryParameters['difficulty'],
        ),
      ),
      GoRoute(
        path: '/levels',
        builder: (_, state) => LevelsScreen(
          initialTest: state.uri.queryParameters['testId'] ?? 'm1',
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        practiceRepositoryProvider.overrideWithValue(repo),
        levelsRepositoryProvider.overrideWithValue(SelectionLevels(paid: paid)),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.dark(),
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  testWidgets(
    'cambiar materia desde niveles sustituye la pregunta sin responder',
    (tester) async {
      final repo = SelectionRepository();
      await start(tester, repo);
      expect(find.text('Pregunta lectora d2'), findsOneWidget);
      await tester.tap(find.byTooltip('Niveles'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<DropdownButtonFormField<String>>(
              find.byType(DropdownButtonFormField<String>),
            )
            .initialValue,
        'lectora',
      );
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('M1').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Básica'));
      await tester.pumpAndSettle();
      expect(find.text('Pregunta m1 d1'), findsOneWidget);
      expect(find.text('Pregunta lectora d2'), findsNothing);
      expect(repo.calls, ['lectora/d2', 'm1/d1']);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'cambiar solo dificultad limpia alternativa y reinicia cronometro',
    (tester) async {
      final repo = SelectionRepository();
      final router = await start(tester, repo);
      await tester.tap(find.text('Primera'));
      await tester.pump(const Duration(seconds: 5));
      router.go('/practice?testId=lectora&difficulty=d3');
      await tester.pumpAndSettle();
      expect(find.text('Pregunta lectora d3'), findsOneWidget);
      expect(find.text('0:00'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Comprobar respuesta'),
            )
            .onPressed,
        isNull,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('una carga atrasada no reemplaza la seleccion mas reciente', (
    tester,
  ) async {
    final repo = SelectionRepository();
    final router = await start(tester, repo);
    final first = Completer<NextQuestion>(), second = Completer<NextQuestion>();
    repo.pending['m1/d1'] = first;
    repo.pending['m2/d3'] = second;
    router.go('/practice?testId=m1&difficulty=d1');
    await tester.pump();
    await tester.pump();
    router.go('/practice?testId=m2&difficulty=d3');
    await tester.pump();
    await tester.pump();
    second.complete(question('m2', 'd3'));
    await tester.pumpAndSettle();
    first.complete(question('m1', 'd1'));
    await tester.pumpAndSettle();
    expect(find.text('Pregunta m2 d3'), findsOneWidget);
    expect(find.text('Pregunta m1 d1'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('gratis permite elegir materia sin desbloquear niveles', (
    tester,
  ) async {
    final repo = SelectionRepository();
    final router = await start(tester, repo, paid: false);
    await tester.tap(find.byTooltip('Niveles'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('M1').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Practicar esta materia'));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.queryParameters, {
      'testId': 'm1',
    });
    expect(find.text('Pregunta m1 d2'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
