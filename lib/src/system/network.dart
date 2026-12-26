import 'dart:io';

final _virtualIfaces = RegExp(r'^(lo|docker|br-|veth|virbr|tun|wg)');

(int, int) parseNetwork(String text) {
  int totalReceived = 0;
  int totalSent = 0;

  for (final line in text.split('\n').skip(2)) {
    final lineCut = line.split(':');
    if (lineCut.length < 2) continue;
    final name = lineCut[0].trim();
    if (_virtualIfaces.hasMatch(name)) continue;
    final facesReceived = lineCut[1].trim().split(RegExp(r'\s+'));
    if (facesReceived.length < 9) continue;

    totalReceived += int.tryParse(facesReceived[0]) ?? 0;
    totalSent += int.tryParse(facesReceived[8]) ?? 0;
  }
  return (totalReceived, totalSent);
}

Future<String> mainIp() async {
  try {
    final ifaces = await NetworkInterface.list(type: InternetAddressType.IPv4);
    for (final iface in ifaces) {
      if (_virtualIfaces.hasMatch(iface.name)) continue;
      for (final addr in iface.addresses) {
        if (!addr.isLoopback) return addr.address;
      }
    }
  } catch (_) {}
  return '-';
}
