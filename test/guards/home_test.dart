import 'package:test/test.dart';
import 'package:vigie/src/system/guards.dart';

void main() {
  group('isUnderHome', () {
    test('a home under /home', () {
      expect(isUnderHome('/home/bob'), isTrue);
    });
    test('a nested home under /home', () {
      expect(isUnderHome('/home/staff/bob'), isTrue);
    });
    test('/home itself is not a user home', () {
      expect(isUnderHome('/home'), isFalse);
    });
    test('trailing slash only', () {
      expect(isUnderHome('/home/'), isFalse);
    });
    test('a lookalike prefix', () {
      expect(isUnderHome('/home2/bob'), isFalse);
    });
    test('a service home', () {
      expect(isUnderHome('/var/www'), isFalse);
    });
    test('the root directory', () {
      expect(isUnderHome('/'), isFalse);
    });
    test('escapes with dot dot', () {
      expect(isUnderHome('/home/../etc'), isFalse);
    });
  });
}
