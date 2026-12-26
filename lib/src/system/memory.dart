import 'package:vigie/src/system/shell.dart';

int _meminfo(String text, String key) {
  final m = RegExp('^$key:\\s+(\\d+)', multiLine: true).firstMatch(text);
  return int.tryParse(m?.group(1) ?? '') ?? 0;
}

class Memory {
  final String name;
  final int total;
  final int free;

  Memory(this.name, this.total, this.free);

  int get used => total - free;
  double get memPct => total == 0 ? 0 : used / total * 100;
}

List<Memory> parseMemory(String text) {
  final total = _meminfo(text, 'MemTotal');
  final available = _meminfo(text, 'MemAvailable');
  final swapTotal = _meminfo(text, 'SwapTotal');
  final swapFree = _meminfo(text, 'SwapFree');

  final memory = <Memory>[
    Memory("RAM", total, available),
    Memory("SWAP", swapTotal, swapFree),
  ];

  return memory;
}

List<Memory> getMemory() {
  // Reading the memory for memory panels
  final mem = readFile('/proc/meminfo');
  return parseMemory(mem);
}
