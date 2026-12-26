import 'package:vigie/src/system/shell.dart';

final _wholeDisk = RegExp(
  r'^(sd[a-z]+|vd[a-z]+|xvd[a-z]+|nvme\d+n\d+|mmcblk\d+)$',
);
const _sectorSize = 512;

class Disk {
  final String name;
  final int usage;
  final int freeSpace;

  Disk(this.name, this.usage, this.freeSpace);

  double get capacity => usage == 0 ? 0 : usage / (usage + freeSpace) * 100;
}

List<Disk> parseDisks(String text) {
  final disks = <Disk>[];
  final seenDevices = <String>{};

  for (final line in text.split('\n').skip(1)) {
    final cols = line.trim().split(RegExp(r'\s+'));
    if (cols.length < 5) continue;
    if (!cols[0].startsWith('/dev/') || cols[0].startsWith('/dev/loop')) {
      continue;
    }
    if (!seenDevices.add(cols[0])) continue;

    final name = cols[0].split('/').last;

    disks.add(
      Disk(name, int.tryParse(cols[2]) ?? 0, int.tryParse(cols[3]) ?? 0),
    );
  }

  return disks;
}

(int, int) parseDiskStats(String text) {
  int read = 0;
  int write = 0;

  for (final line in text.split('\n')) {
    final cols = line.trim().split(RegExp(r'\s+'));
    if (cols.length < 10) continue;
    final name = cols[2];
    if (!_wholeDisk.hasMatch(name)) continue;

    read += (int.tryParse(cols[5]) ?? 0) * _sectorSize;
    write += (int.tryParse(cols[9]) ?? 0) * _sectorSize;
  }
  return (read, write);
}

Future<List<Disk>> getDisks() async {
  final diskList = await capture('df', [
    '-P',
    '-k',
    '-x',
    'tmpfs',
    '-x',
    'devtmpfs',
    '-x',
    'overlay',
    '-x',
    'squashfs',
  ]);

  return parseDisks(diskList);
}
