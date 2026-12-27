import 'package:commander_ui/tui.dart';
import 'package:vigie/src/state.dart';
import 'package:vigie/src/ui/components/formatters.dart';

Widget cell(
  String text,
  TableCellState c, {
  Style style = Style.none,
  bool highlight = true,
}) => Text(
  sanitize(text),
  style: highlight && c.isRowActive && c.isFocused
      ? Style(fg: style.fg, bold: true, reverse: true)
      : style,
);

/// Frames a table and makes its rows clickable.
///
/// Geometry: border (1) + table header (1) + separator line (1),
/// so the first data row is 3 lines below the top of the frame.
void frame<T>(
  RenderContext ctx,
  VigieState s,
  String title,
  Table<T> table,
  TableState<T> tableState,
  int itemCount,
  Rect area,
) {
  final rows = Rect(area.x + 1, area.y + 3, area.width - 2, area.height - 4);
  s.clickZones.add(
    ClickZone(
      rows,
      onClick: (x, y) {
        final index = tableState.verticalScroll + (y - rows.y);
        if (index >= 0 && index < itemCount) tableState.activeRow = index;
      },
    ),
  );

  ctx.draw(
    Container(
      border: BorderStyle.single,
      title: ' $title ',
      padding: const EdgeInsets(left: 1, right: 1),
      child: table,
    ),
    area,
  );
}
