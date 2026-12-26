import 'package:commander_ui/tui.dart';
import 'package:vigie/src/state.dart';
import 'package:vigie/src/system/processes.dart';
import 'package:vigie/src/ui/components/formatters.dart';
import 'package:vigie/src/ui/components/table.dart';

List<TableColumn<Proc>> processColumns(VigieState s, {bool highlight = true}) {
  Color? heat(double v) =>
      v >= 50 ? Color.red : (v >= 15 ? Color.yellow : null);
  return [
    TableColumn(
      title: s.t.colPid,
      width: const TableConstraint.length(7),
      headerAlign: TextAlign.right,
      cellBuilder: (p, c) =>
          cell('${p.pid}'.padLeft(7), c, highlight: highlight),
    ),
    TableColumn(
      title: s.t.colUser,
      width: const TableConstraint.length(12),
      cellBuilder: (p, c) =>
          cell(p.user, c, style: const Style(dim: true), highlight: highlight),
    ),
    TableColumn(
      title: s.t.colCpu,
      width: const TableConstraint.length(6),
      headerAlign: TextAlign.right,
      cellBuilder: (p, c) => cell(
        p.cpu.toStringAsFixed(1).padLeft(6),
        c,
        highlight: highlight,
        style: Style(fg: heat(p.cpu)),
      ),
    ),
    TableColumn(
      title: s.t.colRam,
      width: const TableConstraint.length(6),
      headerAlign: TextAlign.right,
      cellBuilder: (p, c) => cell(
        p.mem.toStringAsFixed(1).padLeft(6),
        c,
        highlight: highlight,
        style: Style(fg: heat(p.mem)),
      ),
    ),
    TableColumn(
      title: s.t.colMemory,
      width: const TableConstraint.length(9),
      headerAlign: TextAlign.right,
      cellBuilder: (p, c) =>
          cell(formatKb(p.rssKb, s.t).padLeft(9), c, highlight: highlight),
    ),
    TableColumn(
      title: s.t.colCommand,
      width: const TableConstraint.fill(1),
      cellBuilder: (p, c) => cell(
        p.command,
        c,
        style: const Style(bold: true),
        highlight: highlight,
      ),
    ),
  ];
}

void renderProcesses(RenderContext ctx, VigieState s, Rect area) {
  frame<Proc>(
    ctx,
    s,
    s.t.processesTitle(s.processes.length),
    Table<Proc>(
      id: Key.symbol(#processes),
      items: s.processes,
      state: s.processesTable,
      columnSeparator: ' │ ',
      placeholder: s.t.noProcesses,
      columns: processColumns(s),
    ),
    s.processesTable,
    s.processes.length,
    area,
  );
}

void renderTopProcesses(RenderContext ctx, VigieState s, Rect area) {
  final inner = Rect(area.x + 2, area.y + 1, area.width - 4, area.height - 2);

  ctx.draw(
    Container(border: BorderStyle.single, title: s.t.topProcesses),
    area,
  );
  if (inner.height <= 2) return;
  s.topProcessesTable.verticalScroll = 0;
  s.topProcessesTable.activeRow = -1;
  s.topProcessesTable.activeColumn = -1;
  ctx.draw(
    Table<Proc>(
      id: Key.symbol(#topProcesses),
      items: s.processes.take(inner.height - 1).toList(),
      state: s.topProcessesTable,
      columnSeparator: ' │ ',
      placeholder: s.t.noProcesses,
      columns: processColumns(s, highlight: false),
    ),
    inner,
  );
}
