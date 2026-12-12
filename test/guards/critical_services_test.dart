import 'package:test/test.dart';
import 'package:vigie/src/system/guards.dart';

void main() {
  group('isCriticalService', () {
    test('flags ssh with or without suffix', () {
      expect(isCriticalService('ssh'), isTrue);
      expect(isCriticalService('ssh.service'), isTrue);
      expect(isCriticalService('sshd.socket'), isTrue);
    });

    test('flags per-connection ssh instances', () {
      expect(
        isCriticalService('ssh@3-10.0.0.1:22-203.0.113.7:51234.service'),
        isTrue,
      );
    });

    test('flags network services', () {
      expect(isCriticalService('NetworkManager.service'), isTrue);
      expect(isCriticalService('systemd-networkd'), isTrue);
      expect(isCriticalService('networking.service'), isTrue);
    });

    test('flags firewalls', () {
      expect(isCriticalService('ufw.service'), isTrue);
      expect(isCriticalService('firewalld'), isTrue);
      expect(isCriticalService('nftables.service'), isTrue);
    });

    test('does not flag ordinary services', () {
      expect(isCriticalService('nginx.service'), isFalse);
      expect(isCriticalService('cron'), isFalse);
      expect(isCriticalService('docker.service'), isFalse);
    });

    test('does not match on a prefix', () {
      expect(isCriticalService('sshguard.service'), isFalse);
      expect(isCriticalService('ufw-extra'), isFalse);
    });
  });
}
