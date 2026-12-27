import 'shell.dart';

class SysUser {
  final String name;
  final int uid;
  final String home;
  final String shell;
  final List<String> groups;
  final AccountState? state;

  const SysUser(
    this.name,
    this.uid,
    this.home,
    this.shell,
    this.groups,
    this.state,
  );

  bool isAdmin(String adminGroup) => uid == 0 || groups.contains(adminGroup);
}

enum AccountState { withoutPassword, locked, active }

/// Groupe qui donne les droits sudo : `sudo` (Debian/Ubuntu) ou `wheel` (Arch, Fedora).
String detectAdminGroup() {
  final groups = readFile('/etc/group');
  return RegExp(r'^sudo:', multiLine: true).hasMatch(groups) ? 'sudo' : 'wheel';
}

final usernamePattern = RegExp(r'^[a-z_][a-z0-9_-]{0,31}$');

Future<List<SysUser>> loadUsers() async {
  final shadow = readFile('/etc/shadow');
  final stateByName = <String, AccountState>{};
  final today =
      DateTime.now().millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
  for (final line in shadow.split('\n')) {
    final p = line.split(':');
    if (p.length > 1) {
      final expire = p.length > 7 ? p[7] : '';
      stateByName[p[0]] = accountState(p[1], expire, today);
    }
  }

  final groupsByUser = <String, List<String>>{};
  final primaryGroupByGid = <String, String>{};
  for (final line in readFile('/etc/group').split('\n')) {
    final p = line.split(':');
    if (p.length < 4) continue;
    primaryGroupByGid[p[2]] = p[0];
    for (final member in p[3].split(',')) {
      if (member.isNotEmpty) (groupsByUser[member] ??= []).add(p[0]);
    }
  }

  final list = <SysUser>[];
  for (final line in readFile('/etc/passwd').split('\n')) {
    final p = line.split(':');
    if (p.length < 7) continue;
    final uid = int.tryParse(p[2]) ?? -1;
    if (!(uid == 0 || (uid >= 1000 && uid < 65534))) continue;
    final primary = primaryGroupByGid[p[3]];
    final groups = [?primary, ...?groupsByUser[p[0]]];
    list.add(
      SysUser(
        p[0],
        uid,
        p[5],
        p[6],
        groups,
        shadow.isEmpty ? null : stateByName[p[0]] ?? AccountState.active,
      ),
    );
  }
  list.sort((a, b) => a.uid.compareTo(b.uid));
  return list;
}

Future<CmdResult> addUser(String name) =>
    run('useradd', ['-m', '-s', '/bin/bash', '--', name]);

Future<CmdResult> deleteUser(SysUser u, {required bool removeHome}) {
  return removeHome
      ? run('userdel', ['-r', '--', u.name])
      : run('userdel', ['--', u.name]);
}

Future<CmdResult> setPassword(SysUser u, String password) =>
    run('chpasswd', [], stdinData: '${u.name}:$password\n');

Future<CmdResult> toggleLock(SysUser u) => u.state == AccountState.locked
    ? run('usermod', ['-U', '-e', '', '--', u.name])
    : run('usermod', ['-L', '-e', '1', '--', u.name]);

Future<CmdResult> toggleAdmin(SysUser u, String adminGroup) =>
    u.groups.contains(adminGroup)
    ? run('gpasswd', ['-d', u.name, '--', adminGroup])
    : run('gpasswd', ['-a', u.name, '--', adminGroup]);

const _noPassword = {'!', '!!', '*', ''};

AccountState accountState(String password, String expire, int today) {
  final expireNum = int.tryParse(expire);
  if (expireNum != null && expireNum <= today) return AccountState.locked;

  if (password.startsWith(r'!$')) return AccountState.locked;

  if (_noPassword.contains(password)) return AccountState.withoutPassword;

  return AccountState.active;
}
