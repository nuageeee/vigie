import 'dart:math';

import 'package:commander_ui/tui.dart';

Color colorFor(double pct) =>
    pct >= 90 ? Color.red : (pct >= 50 ? Color.yellow : Color.green);

int longestName(List<String> names) =>
    names.fold(0, (longest, name) => max(longest, name.length));

const maxBarWidth = 40;
const percentWidth = 5;
const huitiemes = [' ', '▏', '▎', '▍', '▌', '▋', '▊', '▉'];

void drawBars(
  List<String> names,
  List<double> pcts,
  RenderContext ctx,
  Rect area,
) {
  final longName = longestName(names);

  final inner = Rect(area.x + 2, area.y + 1, area.width - 4, area.height - 2);
  if (inner.height <= 0 || inner.width <= 0) return;

  final perColumn = inner.height;
  final columns = (names.length / perColumn).ceil();
  final colWidth = inner.width ~/ columns;

  for (var i = 0; i < names.length; i++) {
    final x = inner.x + (i ~/ perColumn) * colWidth;
    final y = inner.y + (i % perColumn);
    final w = colWidth - 1;
    final pct = pcts[i];
    final barWidth = (w - longName - 7).clamp(1, maxBarWidth);

    final exact = barWidth * pct / 100;
    var full = exact.floor();
    var rest = ((exact - full) * 8).round();
    if (rest == 8) {
      full++;
      rest = 0;
    }

    final partial = rest > 0 ? 1 : 0;

    ctx.draw(
      Text(names[i], style: const Style(dim: true)),
      Rect(x, y, longName, 1),
    );

    ctx.draw(
      Text(
        '█' * full + (rest > 0 ? huitiemes[rest] : ''),
        style: Style(fg: colorFor(pct)),
      ),
      Rect(x + longName + 1, y, barWidth, 1),
    );

    final track = barWidth - full - partial;

    ctx.draw(
      Text('░' * track, style: const Style(dim: true)),
      Rect(x + longName + 1 + full + partial, y, track, 1),
    );
    ctx.draw(
      Text('${pct.toStringAsFixed(0)}%'.padLeft(percentWidth)),
      Rect(x + longName + barWidth + 1, y, percentWidth, 1),
    );
  }
}
