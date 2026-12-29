import 'package:test/test.dart';
import 'package:vigie/src/ui/strings.dart';

void main() {
  const options = [
    '--lang',
    '--section',
    '--no-mouse',
    '--no-session',
    '--help',
    '--version',
  ];

  for (final (name, t) in [('fr', fr), ('en', en)]) {
    group('helpText ($name)', () {
      test('shows the version', () {
        expect(t.helpText('1.2.3'), contains('1.2.3'));
      });
      test('documents every option', () {
        final help = t.helpText('1.2.3');
        for (final option in options) {
          expect(help, contains(option), reason: '$option is missing');
        }
      });
    });
  }
}
