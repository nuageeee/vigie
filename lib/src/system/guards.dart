import 'package:vigie/src/system/users.dart';

enum RefusalReason {
  selfTarget,
  rootTarget,
  initTarget,
  vigieTarget,
  lastAdmin,
  ancestorTarget,
}

enum UserAction { lock, delete, revokeAdmin }

const rootUid = 0;
const systemdPid = 1;

const _criticalServices = {
  'ssh',
  'sshd',
  'NetworkManager',
  'systemd-networkd',
  'networking',
  'ufw',
  'firewalld',
  'nftables',
};

bool isCriticalService(String name) {
  if (name.startsWith('ssh@')) return true;

  final i = name.lastIndexOf('.');
  final base = i == -1 ? name : name.substring(0, i);

  return _criticalServices.contains(base);
}

RefusalReason? checkUserTarget({
  required Map<String, String> env,
  required String user,
  required int uid,
  required UserAction action,
  required bool isAdmin,
  required int adminCount,
  String? loginUser,
}) {
  if (uid == rootUid && UserAction.delete == action) {
    return RefusalReason.rootTarget;
  }
  if (isAdmin && adminCount <= 1) return RefusalReason.lastAdmin;
  if (env['SUDO_USER'] == user ||
      env['DOAS_USER'] == user ||
      loginUser == user) {
    return RefusalReason.selfTarget;
  }
  return null;
}

RefusalReason? checkProcessTarget(
  int targetPid,
  int vigiePid,
  List<int> ancestors,
) {
  if (targetPid == systemdPid) return RefusalReason.initTarget;
  if (targetPid == vigiePid) return RefusalReason.vigieTarget;
  if (ancestors.contains(targetPid)) return RefusalReason.ancestorTarget;
  return null;
}

int usableAdminCount(List<SysUser> users, String adminGroup) => users
    .where(
      (x) => x.groups.contains(adminGroup) && x.state == AccountState.active,
    )
    .length;

const _unsetLoginUid = 4294967295;

int? parseLoginUid(String text) {
  final value = int.tryParse(text.trim());
  if (value == null || value == _unsetLoginUid) return null;
  return value;
}

bool hasControlChars(String text) =>
    text.codeUnits.any((c) => c < 32 || c == 127);

bool isUnderHome(String home) {
  final splitHome = home.split('/');
  if (!home.startsWith('/home/')) return false;
  if (home.length == '/home/'.length) return false;
  if (splitHome.contains('..')) return false;
  return true;
}
