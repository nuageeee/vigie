import 'package:test/test.dart';
import 'package:vigie/src/system/users.dart';

const today = 20000;

void main() {
  group('accountState', () {
    test('active account', () {
      expect(accountState(r'$6$abc', '', today), AccountState.active);
    });
    test('locked password', () {
      expect(accountState(r'!$6$abc', '', today), AccountState.locked);
    });
    test('expired account is locked', () {
      expect(accountState(r'$6$abc', '1', today), AccountState.locked);
    });
    test('expires today is locked', () {
      expect(accountState(r'$6$abc', '20000', today), AccountState.locked);
    });
    test('future expiry stays active', () {
      expect(accountState(r'$6$abc', '20001', today), AccountState.active);
    });
    test('new account has no password', () {
      expect(accountState('!', '', today), AccountState.withoutPassword);
    });
    test('double bang has no password', () {
      expect(accountState('!!', '', today), AccountState.withoutPassword);
    });
    test('star has no password', () {
      expect(accountState('*', '', today), AccountState.withoutPassword);
    });
  });
}
