import 'package:commander_ui/tui.dart';

Widget cell(
  String text,
  TableCellState c, {
  Style style = Style.none,
  bool highlight = true,
}) => Text(
  text,
  style: highlight && c.isRowActive && c.isFocused
      ? Style(fg: style.fg, bold: true, reverse: true)
      : style,
);
