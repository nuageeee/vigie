import 'package:test/test.dart';
import 'package:vigie/src/system/guards.dart';
import 'package:vigie/src/system/users.dart';

const env = {'SUDO_USER': 'nuage'};

void main() {
  group('RefusalReason', () {
    test('refuses deleting root', () {
      expect(
        checkUserTarget(
          env: env,
          user: 'root',
          uid: 0,
          action: UserAction.delete,
          isAdmin: false,
          adminCount: 2,
        ),
        RefusalReason.rootTarget,
      );
    });
    test('allows locking root', () {
      expect(
        checkUserTarget(
          env: env,
          user: 'root',
          uid: 0,
          action: UserAction.lock,
          isAdmin: false,
          adminCount: 2,
        ),
        isNull,
      );
    });
    test('allows revoking admin from root', () {
      expect(
        checkUserTarget(
          env: env,
          user: 'root',
          uid: 0,
          action: UserAction.revokeAdmin,
          isAdmin: false,
          adminCount: 2,
        ),
        isNull,
      );
    });
    test('root reason wins when root deletes itself', () {
      final rootEnv = {'SUDO_USER': 'root'};
      expect(
        checkUserTarget(
          env: rootEnv,
          user: 'root',
          uid: 0,
          action: UserAction.delete,
          isAdmin: false,
          adminCount: 2,
        ),
        RefusalReason.rootTarget,
      );
    });
    test('refuses deleting yourself', () {
      expect(
        checkUserTarget(
          env: env,
          user: 'nuage',
          uid: 1000,
          action: UserAction.delete,
          isAdmin: false,
          adminCount: 2,
        ),
        RefusalReason.selfTarget,
      );
    });
    test('refuses locking yourself', () {
      expect(
        checkUserTarget(
          env: env,
          user: 'nuage',
          uid: 1000,
          action: UserAction.lock,
          isAdmin: false,
          adminCount: 2,
        ),
        RefusalReason.selfTarget,
      );
    });
    test('refuses revoking your own admin rights', () {
      expect(
        checkUserTarget(
          env: env,
          user: 'nuage',
          uid: 1000,
          action: UserAction.revokeAdmin,
          isAdmin: false,
          adminCount: 2,
        ),
        RefusalReason.selfTarget,
      );
    });
    test('allows deleting another user', () {
      expect(
        checkUserTarget(
          env: env,
          user: 'bob',
          uid: 1001,
          action: UserAction.delete,
          isAdmin: false,
          adminCount: 2,
        ),
        isNull,
      );
    });
    test('allows actions when not run through sudo', () {
      expect(
        checkUserTarget(
          env: {},
          user: 'bob',
          uid: 1001,
          action: UserAction.delete,
          isAdmin: false,
          adminCount: 2,
        ),
        isNull,
      );
    });
    test('refuses deleting the last admin', () {
      expect(
        checkUserTarget(
          env: env,
          user: 'bob',
          uid: 1001,
          action: UserAction.delete,
          isAdmin: true,
          adminCount: 1,
        ),
        RefusalReason.lastAdmin,
      );
    });
    test('refuses locking the last admin', () {
      expect(
        checkUserTarget(
          env: env,
          user: 'bob',
          uid: 1001,
          action: UserAction.lock,
          isAdmin: true,
          adminCount: 1,
        ),
        RefusalReason.lastAdmin,
      );
    });
    test('refuses revoking the last admin', () {
      expect(
        checkUserTarget(
          env: env,
          user: 'bob',
          uid: 1001,
          action: UserAction.revokeAdmin,
          isAdmin: true,
          adminCount: 1,
        ),
        RefusalReason.lastAdmin,
      );
    });
    test('allows deleting an admin when another remains', () {
      expect(
        checkUserTarget(
          env: env,
          user: 'bob',
          uid: 1001,
          action: UserAction.delete,
          isAdmin: true,
          adminCount: 2,
        ),
        isNull,
      );
    });
    test('allows deleting a non-admin when only one admin exists', () {
      expect(
        checkUserTarget(
          env: env,
          user: 'bob',
          uid: 1001,
          action: UserAction.delete,
          isAdmin: false,
          adminCount: 1,
        ),
        isNull,
      );
    });
    test('last admin reason wins over self-taget', () {
      expect(
        checkUserTarget(
          env: env,
          user: 'nuage',
          uid: 1000,
          action: UserAction.lock,
          isAdmin: true,
          adminCount: 1,
        ),
        RefusalReason.lastAdmin,
      );
    });
    test('root reason wins over last admin', () {
      expect(
        checkUserTarget(
          env: env,
          user: 'root',
          uid: 0,
          action: UserAction.delete,
          isAdmin: true,
          adminCount: 1,
        ),
        RefusalReason.rootTarget,
      );
    });
  });
  group('usableAdminCount', () {
    SysUser user(String name, List<String> groups, AccountState? state) =>
        SysUser(name, 1001, '/home/$name', '/bin/bash', groups, state);

    test('counts active admins', () {
      final users = [
        user('alice', ['sudo'], AccountState.active),
        user('bob', ['sudo'], AccountState.active),
      ];
      expect(usableAdminCount(users, 'sudo'), 2);
    });

    test('ignores locked admins', () {
      final users = [
        user('alice', ['sudo'], AccountState.active),
        user('bob', ['sudo'], AccountState.locked),
      ];
      expect(usableAdminCount(users, 'sudo'), 1);
    });

    test('ignores admins without password', () {
      final users = [
        user('alice', ['sudo'], AccountState.active),
        user('bob', ['sudo'], AccountState.withoutPassword),
      ];
      expect(usableAdminCount(users, 'sudo'), 1);
    });

    test('ignores non-admins', () {
      final users = [
        user('alice', ['sudo'], AccountState.active),
        user('bob', ['users'], AccountState.active),
      ];
      expect(usableAdminCount(users, 'sudo'), 1);
    });

    test('ignores admins with unknown state', () {
      final users = [
        user('alice', ['sudo'], AccountState.active),
        user('bob', ['sudo'], null),
      ];
      expect(usableAdminCount(users, 'sudo'), 1);
    });
  });
  group('parseLoginUid', () {
    test('reads a login uid', () {
      expect(parseLoginUid('1000\n'), 1000);
    });
    test('unset login uid is null', () {
      expect(parseLoginUid('4294967295'), isNull);
    });
    test('garbage is null', () {
      expect(parseLoginUid('abc'), isNull);
    });
    test('empty is null', () {
      expect(parseLoginUid(''), isNull);
    });
  });

  group('self target witnesses', () {
    test('refuses self through doas', () {
      expect(
        checkUserTarget(
          env: {'DOAS_USER': 'nuage'},
          user: 'nuage',
          uid: 1000,
          action: UserAction.lock,
          isAdmin: false,
          adminCount: 2,
        ),
        RefusalReason.selfTarget,
      );
    });
    test('refuses self after su', () {
      expect(
        checkUserTarget(
          env: {},
          loginUser: 'nuage',
          user: 'nuage',
          uid: 1000,
          action: UserAction.lock,
          isAdmin: false,
          adminCount: 2,
        ),
        RefusalReason.selfTarget,
      );
    });
    test('allows another user with a login user', () {
      expect(
        checkUserTarget(
          env: {},
          loginUser: 'nuage',
          user: 'bob',
          uid: 1001,
          action: UserAction.lock,
          isAdmin: false,
          adminCount: 2,
        ),
        isNull,
      );
    });
    test('no witness allows the action', () {
      expect(
        checkUserTarget(
          env: {},
          user: 'nuage',
          uid: 1000,
          action: UserAction.lock,
          isAdmin: false,
          adminCount: 2,
        ),
        isNull,
      );
    });
  });
}
