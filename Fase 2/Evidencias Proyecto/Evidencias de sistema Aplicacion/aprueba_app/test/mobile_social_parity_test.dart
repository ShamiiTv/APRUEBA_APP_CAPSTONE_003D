import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aprueba_app/features/groups/group_detail_screen.dart';
import 'package:aprueba_app/features/groups/groups_providers.dart';

import 'review_ux_regression_test.dart' show GroupsFixture, group;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart' hide group;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:aprueba_app/core/theme/app_theme.dart';
import 'package:aprueba_app/core/widgets/social_composer.dart';
import 'package:aprueba_app/features/groups/group_invitation_card.dart';
import 'package:aprueba_app/features/groups/group_practice_statistics.dart';

import 'review_ux_regression_test.dart' show capture;

Widget shell(Widget child, {bool dark = false}) => RepaintBoundary(
  key: const ValueKey('review-capture'),
  child: MaterialApp(
    locale: const Locale('es'),
    supportedLocales: const [Locale('es'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: dark ? AppTheme.dark() : AppTheme.light(),
    home: child is GroupDetailScreen
        ? child
        : Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

class StatisticsFixture extends GroupsFixture {
  int loads = 0;
  @override
  Future<Map<String, dynamic>> details(String id) async {
    loads++;
    return {
      'name': 'Grupo de demostración',
      'visibility': 'public',
      'inviteCode': 'fixture-code',
      'memberCount': 1,
      'members': [
        {
          'name': 'Estudiante de demostración',
          'role': 'owner',
          'answered': loads,
          'accuracy': 100,
        },
      ],
      'statistics': {
        'accuracy': 100,
        'myAccuracy': 100,
        'answered': loads,
        'correct': loads,
      },
    };
  }
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  testWidgets(
    'group screen refreshes server statistics and separates publication sections at 320px',
    (tester) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = StatisticsFixture();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [groupsRepositoryProvider.overrideWithValue(repo)],
          child: shell(GroupDetailScreen(group: group), dark: true),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Grupo de demostración'), findsOneWidget);
      await tester.tap(find.byTooltip('Actualizar estadísticas del grupo'));
      await tester.pumpAndSettle();
      expect(repo.loads, 2);
      await capture(tester, 'group-detail-top');
      await tester.scrollUntilVisible(
        find.text('Respuestas del equipo'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      expect(find.text('2'), findsOneWidget);
      await capture(tester, 'group-detail-statistics');
      await tester.scrollUntilVisible(
        find.byType(SocialFeedHeading),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      expect(find.text('Publicaciones'), findsOneWidget);
      expect(find.byType(SocialComposer), findsOneWidget);
      expect(tester.takeException(), isNull);
      await capture(tester, 'group-detail-publications');
    },
  );
  for (final dark in [false, true]) {
    testWidgets(
      'group statistics preserve missing versus zero accuracy; dark=$dark',
      (tester) async {
        tester.view.physicalSize = const Size(390, 1300);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          shell(
            const GroupPracticeStatistics(
              statistics: {
                'accuracy': 0,
                'myAccuracy': null,
                'answered': 4,
                'correct': 0,
              },
              members: [
                {
                  'name': 'Estudiante de demostración',
                  'role': 'owner',
                  'answered': 4,
                  'accuracy': 0,
                },
              ],
            ),
            dark: dark,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('0%'), findsOneWidget);
        expect(find.text('Sin práctica registrada'), findsOneWidget);
        expect(find.text('Correctas: 0%'), findsOneWidget);
        expect(find.text('4'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await capture(
          tester,
          dark ? 'group-statistics-dark' : 'group-statistics-light',
        );
      },
    );
  }
  testWidgets(
    'invitation copies complete values without exposing them by default',
    (tester) async {
      const code = 'complete-test-invitation-code';
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add(call.arguments['text'] as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.pumpWidget(
        shell(GroupInvitationCard(code: code, onLeave: () {})),
      );
      await tester.pumpAndSettle();
      expect(find.text(code), findsNothing);
      await tester.tap(find.text('Copiar enlace de invitación'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copiar código completo'));
      await tester.pumpAndSettle();
      expect(Uri.parse(copied.first).queryParameters['codigo'], code);
      expect(copied.last, code);
      expect(find.text(code), findsNothing);
      await tester.tap(find.text('Ver código de invitación'));
      await tester.pumpAndSettle();
      expect(find.text(code), findsOneWidget);
      expect(tester.takeException(), isNull);
      await capture(tester, 'group-invitation');
    },
  );
  testWidgets(
    'composer enables publication only with content and separates feed',
    (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      var published = 0;
      await tester.pumpWidget(
        shell(
          Column(
            children: [
              SocialComposer(
                controller: controller,
                title: 'Comparte una pregunta o duda',
                hint: 'Escribe aquí',
                visibility: 'Visible para el grupo',
                posting: false,
                onPublish: () => published++,
              ),
              const SocialFeedHeading(),
            ],
          ),
        ),
      );
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      await tester.enterText(find.byType(TextField), 'Mi consulta');
      await tester.pump();
      await tester.tap(find.text('Publicar'));
      expect(published, 1);
      expect(find.text('Publicaciones'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Publicaciones')).dy,
        greaterThan(tester.getBottomLeft(find.byType(SocialComposer)).dy),
      );
      expect(tester.takeException(), isNull);
      await capture(tester, 'community-composer');
    },
  );
}
