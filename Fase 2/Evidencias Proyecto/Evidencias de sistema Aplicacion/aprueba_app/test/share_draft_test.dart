import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:aprueba_app/core/storage/pending_operation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final payload = base64Url.encode(
    utf8.encode(jsonEncode({'sub': 'share-fixture'})),
  );
  setUp(
    () => FlutterSecureStorage.setMockInitialValues({
      'access_token': 'header.$payload.signature',
    }),
  );
  test(
    'a changed question or comment does not block another share draft',
    () async {
      final first = await PendingOperation.draftId(
        'share:group',
        'question-1:help',
      );
      final second = await PendingOperation.draftId(
        'share:group',
        'question-2:help',
      );
      expect(second, isNot(first));
      expect(
        await PendingOperation.draftId('share:group', 'question-1:help'),
        first,
      );
    },
  );
  test(
    'retry uses the legacy request ID when the original body matches',
    () async {
      final original = await PendingOperation.id(
        'share:group',
        'question:help',
      );
      expect(
        await PendingOperation.draftId('share:group', 'question:help'),
        original,
      );
      await PendingOperation.completeDraft('share:group', 'question:help');
      expect(
        await PendingOperation.draftId('share:group', 'question:help'),
        isNot(original),
      );
    },
  );
  test('a stale legacy draft does not block a different question', () async {
    final original = await PendingOperation.id('share:group', 'old:comment');
    final next = await PendingOperation.draftId('share:group', 'new:comment');
    await PendingOperation.completeDraft('share:group', 'new:comment');
    expect(
      await PendingOperation.draftId('share:group', 'old:comment'),
      original,
    );
    expect(
      await PendingOperation.draftId('share:group', 'new:comment'),
      isNot(next),
    );
  });
}
