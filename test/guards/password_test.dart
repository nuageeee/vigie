import 'package:test/test.dart';
import 'package:vigie/src/system/guards.dart';

void main() {
  group('hasControlChars', () {
    test('plain password is fine', () {
      expect(hasControlChars('correct horse'), isFalse);
    });
    test('rejects a newline', () {
      expect(hasControlChars('abc\nroot:1234'), isTrue);
    });
    test('rejects a tab', () {
      expect(hasControlChars('abc\tdef'), isTrue);
    });
    test('rejects escape', () {
      expect(hasControlChars('abc\x1b[31m'), isTrue);
    });
    test('rejects delete', () {
      expect(hasControlChars('abc\x7f'), isTrue);
    });
    test('accepts accents and symbols', () {
      expect(hasControlChars('é:à€!'), isFalse);
    });
  });
}
