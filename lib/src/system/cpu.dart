import 'package:vigie/src/system/samplers.dart';
import 'package:vigie/src/system/shell.dart';

/// Parses a text from /proc/stat into a map keyed by CPU name (cpu for the whole machine, cpu0, cpu1... for each one).
///
/// Expect lines like:
/// ```
/// cpu  2627260 15530 3606508 683539755 17686 0 150147 48289 0 0
/// ```
/// Return `name -> (idle, sum)`.
/// Both values (idle, sum) are cumulative counters since boot, in ticks: idle is the time spent (idle + iowait), sum is the total of all columns.
/// Line with fewer than 5 fields are skipped.

Map<String, (int, int)> parseCpu(String text) {
  final cpu = <String, (int, int)>{};

  for (final line in text.split('\n')) {
    if (!line.startsWith('cpu')) break;
    final parts = line.split(RegExp(r'\s+'));
    final name = parts.first;

    final v = parts.map(int.tryParse).skip(1).whereType<int>().toList();
    if (v.length < 5) continue;
    final idle = v[3] + v[4];
    final sum = v.fold<int>(0, (a, b) => a + b);

    cpu[name] = (idle, sum);
  }
  return cpu;
}

double cpuUsagePercent(int dIdle, int dTotal) =>
    dTotal <= 0 ? 0 : (1 - dIdle / dTotal) * 100;

class CpuSampler {
  /// Dernières valeurs mesurées, en %.
  double total = 0;
  List<double> cores = [];

  final historyTotal = History();
  final _lastIdle = <String, int>{};
  final _lastTotal = <String, int>{};

  void sample() {
    final newCores = <double>[];
    final lines = readFile('/proc/stat');

    final cpu = parseCpu(lines);
    for (final MapEntry(key: name, value: (idle, sum)) in cpu.entries) {
      final usage = _usage(name, idle, sum);
      if (name == 'cpu') {
        total = usage;
      } else {
        newCores.add(usage);
      }
    }
    cores = newCores;
    historyTotal.push(total);
  }

  double _usage(String name, int idle, int sum) {
    final dIdle = idle - (_lastIdle[name] ?? idle);
    final dTotal = sum - (_lastTotal[name] ?? sum);
    _lastIdle[name] = idle;
    _lastTotal[name] = sum;

    return cpuUsagePercent(dIdle, dTotal);
  }
}

String parseCpuModel(String text) {
  return _cpuModel(text, 'model name') ?? _cpuModel(text, 'Model') ?? '-';
}

String? _cpuModel(String text, String key) {
  final m = RegExp('^$key\\s*:\\s+(.+)', multiLine: true).firstMatch(text);
  return m?.group(1)?.trim();
}
