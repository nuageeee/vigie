import 'dart:math';

import 'package:commander_ui/tui.dart';
import 'package:vigie/src/system/samplers.dart';
import 'package:vigie/src/ui/components/formatters.dart';
import 'package:vigie/src/ui/strings.dart';

const rateLinesHeight = 3;
const huitiemesVertical = ['▁', '▂', '▃', '▄', '▅', '▆', '▇', '█'];

String formatHistory(List<double> history, int width, {double? maxValue}) {
  final recentValues = history.skip(
    (history.length - width).clamp(0, history.length),
  );
  final top =
      maxValue ?? recentValues.fold<double>(0, (m, value) => max(m, value));
  if (top == 0) return huitiemesVertical[0] * recentValues.length;
  return recentValues.map((value) {
    final index = (huitiemesVertical.length - 1) * value / top;
    return huitiemesVertical[index.floor().clamp(
      0,
      huitiemesVertical.length - 1,
    )];
  }).join();
}

void historyLine(
  RenderContext ctx,
  Rect area,
  String label,
  List<double> values,
  String value, {
  int? labelWidth,
  int? valueWidth,
  double? maxValue,
}) {
  const space = 1;
  final labelCol = labelWidth ?? label.length;
  final valueCol = valueWidth ?? value.length;
  final sparkWidth = area.width - labelCol - space - valueCol - space;

  const dim = Style(dim: true);
  ctx.draw(Text(label, style: dim), Rect(area.x, area.y, labelCol, 1));

  final right = area.x + area.width - value.length;
  ctx.draw(Text(value), Rect(right, area.y, value.length, 1));

  if (sparkWidth <= 0) return;
  final sparkX = area.x + labelCol + space;
  ctx.draw(
    Text(formatHistory(values, sparkWidth, maxValue: maxValue)),
    Rect(sparkX, area.y, sparkWidth, 1),
  );
}

void rateLines(
  RenderContext ctx,
  Strings t,
  Rect area,
  RateSampler sampler,
  String labelIn,
  String labelOut,
) {
  if (area.height < rateLinesHeight) return;

  final yIn = area.y;
  final yOut = area.y + rateLinesHeight - 1;

  final valueIn = formatOc(sampler.rateIn.toInt(), t);
  final valueOut = formatOc(sampler.rateOut.toInt(), t);

  final labelWidth = max(labelIn.length, labelOut.length);
  final valueWidth = max(valueIn.length, valueOut.length);

  historyLine(
    ctx,
    Rect(area.x, yIn, area.width, 1),
    labelIn,
    sampler.historyIn.values,
    valueIn,
    labelWidth: labelWidth,
    valueWidth: valueWidth,
  );
  historyLine(
    ctx,
    Rect(area.x, yOut, area.width, 1),
    labelOut,
    sampler.historyOut.values,
    valueIn,
    labelWidth: labelWidth,
    valueWidth: valueWidth,
  );
}
