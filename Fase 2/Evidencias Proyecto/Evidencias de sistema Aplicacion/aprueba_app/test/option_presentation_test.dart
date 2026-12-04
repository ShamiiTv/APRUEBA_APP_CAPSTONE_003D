import 'package:flutter_test/flutter_test.dart';
import 'package:aprueba_app/data/practice_models.dart';

void main() {
  test('visible letters are independent of answer identities', () {
    final question = PracticeQuestion.fromJson({
      'id': 'fixture',
      'testId': 'm1',
      'difficulty': 'd1',
      'statement': '2 + 2',
      'options': [
        {'id': 'B', 'label': 'A', 'text': '4'},
        {'id': 'A', 'label': 'B', 'text': '3'},
        {'id': 'C', 'label': 'C', 'text': '5'},
        {'id': 'D', 'label': 'D', 'text': '6'},
      ],
    });
    expect(question.options.first.label, 'A');
    expect(question.options.first.id, 'B');
    expect(question.options.first.text, '4');
    final legacy = PracticeQuestion.fromJson({
      'id': 'legacy',
      'options': [
        {'id': 'A', 'text': '4'},
      ],
    });
    expect(legacy.options.first.label ?? legacy.options.first.id, 'A');
  });
}
