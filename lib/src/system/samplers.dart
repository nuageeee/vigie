import 'package:vigie/src/system/shell.dart';

class History {
  final int max;
  final values = <double>[];

  History({this.max = 90});

  void push(double value) {
    values.add(value);
    if (values.length > max) values.removeAt(0);
  }
}

class RateSampler {
  final String path;
  final (int, int) Function(String) parse;

  RateSampler(this.path, this.parse);

  int? _lastTotalIn;
  int? _lastTotalOut;
  DateTime? _lastTime;
  double rateIn = 0;
  double rateOut = 0;

  final historyIn = History();
  final historyOut = History();

  void sample() {
    final text = readFile(path);
    final now = DateTime.now();

    final (totalIn, totalOut) = parse(text);

    final lastTotalIn = _lastTotalIn;
    final lastSentOut = _lastTotalOut;
    final lastTime = _lastTime;

    if (lastTotalIn != null && lastSentOut != null && lastTime != null) {
      final seconds = now.difference(lastTime).inMilliseconds / 1000;

      if (seconds > 0) {
        final gapIn = totalIn - lastTotalIn;
        final gapOut = totalOut - lastSentOut;

        if (gapIn >= 0) rateIn = gapIn / seconds;
        if (gapOut >= 0) rateOut = gapOut / seconds;
        historyIn.push(rateIn);
        historyOut.push(rateOut);
      }
    }

    _lastTotalIn = totalIn;
    _lastTotalOut = totalOut;
    _lastTime = now;
  }
}
