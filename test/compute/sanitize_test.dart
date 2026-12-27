import 'package:test/test.dart';
import 'package:vigie/src/ui/components/formatters.dart';

void main() {
  group('sanitize', () {
    test('plain text is unchanged', () {
      expect(sanitize('nginx: worker'), 'nginx: worker');
    });
    test('replaces escape', () {
      expect(sanitize('evil\x1b[2J'), 'evil?[2J');
    });
    test('replaces newline and carriage return', () {
      expect(sanitize('a\nb\rc'), 'a?b?c');
    });
    test('replaces bell and delete', () {
      expect(sanitize('a\x07b\x7f'), 'a?b?');
    });
    test('replaces C1 controls', () {
      expect(sanitize('a\x9bb'), 'a?b');
    });
    test('keeps accents and symbols', () {
      expect(sanitize('café €'), 'café €');
    });
  });
}
