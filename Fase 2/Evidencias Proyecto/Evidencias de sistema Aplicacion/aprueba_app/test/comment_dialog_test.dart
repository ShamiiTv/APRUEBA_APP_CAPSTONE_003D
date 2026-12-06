import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:aprueba_app/core/theme/app_theme.dart';
import 'package:aprueba_app/features/community/post_comments_sheet.dart';
import 'package:aprueba_app/features/community/community_repository.dart';
import 'package:aprueba_app/data/social_models.dart';

import 'review_ux_regression_test.dart' show capture;

class EditComments extends CommunityRepository {
  int changes = 0;
  @override
  Future<CommentsPage> fetchCommentsPage(
    String postId, {
    String? cursor,
  }) async => CommentsPage(
    comments: [
      PostComment.fromJson({
        'id': 'own',
        'canManage': true,
        'author': {'name': 'Cuenta de prueba'},
        'text': 'Comentario original',
      }),
    ],
    nextCursor: null,
  );
  @override
  Future<int> changeComment(
    String postId,
    String commentId,
    String? text,
  ) async {
    changes++;
    return 1;
  }
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  for (final dark in [false, true]) {
    testWidgets(
      'cancelar edicion es accesible con teclado y no guarda dark=$dark',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repo = EditComments();
        await tester.pumpWidget(
          RepaintBoundary(
            key: const ValueKey('review-capture'),
            child: MaterialApp(
              theme: dark ? AppTheme.dark() : AppTheme.light(),
              locale: const Locale('es'),
              supportedLocales: const [Locale('es')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              home: Scaffold(
                body: PostCommentsSheet(
                  postId: 'fixture',
                  repository: repo,
                  onCountChanged: (_) {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byType(PopupMenuButton<bool>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Editar'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byType(TextFormField),
          'Cambio sin guardar',
        );
        tester.view.viewInsets = const FakeViewPadding(bottom: 280);
        addTearDown(tester.view.resetViewInsets);
        await tester.pumpAndSettle();
        final cancel = find.widgetWithText(OutlinedButton, 'Cancelar');
        expect(tester.getSize(cancel).height, greaterThanOrEqualTo(48));
        expect(tester.getSize(cancel).width, greaterThan(200));
        expect(
          tester.getSize(cancel).width,
          tester.getSize(find.widgetWithText(FilledButton, 'Guardar')).width,
        );
        await capture(tester, 'comment-cancel-${dark ? 'dark' : 'light'}');
        await tester.ensureVisible(cancel);
        await tester.tap(cancel);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
        expect(repo.changes, 0);
        expect(find.text('Comentario original'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
