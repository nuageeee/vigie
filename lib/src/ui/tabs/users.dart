import 'package:commander_ui/tui.dart';
import 'package:vigie/src/state.dart';
import 'package:vigie/src/system/users.dart';
import 'package:vigie/src/ui/components/table.dart';

void renderUsers(RenderContext ctx, VigieState s, Rect area) {
  frame<SysUser>(
    ctx,
    s,
    s.t.usersTitle(s.users.length),
    Table<SysUser>(
      id: Key.symbol(#users),
      items: s.users,
      state: s.usersTable,
      columnSeparator: ' │ ',
      placeholder: s.t.noUsers,
      columns: [
        TableColumn(
          title: s.t.colName,
          width: const TableConstraint.fill(2),
          cellBuilder: (u, c) =>
              cell(u.name, c, style: const Style(bold: true)),
        ),
        TableColumn(
          title: s.t.colUid,
          width: const TableConstraint.length(6),
          cellBuilder: (u, c) => cell('${u.uid}', c),
        ),
        TableColumn(
          title: s.t.colAdmin,
          width: const TableConstraint.length(6),
          cellBuilder: (u, c) => cell(
            u.isAdmin(s.adminGroup) ? s.t.adminYes : '-',
            c,
            style: Style(fg: u.isAdmin(s.adminGroup) ? Color.yellow : null),
          ),
        ),
        TableColumn(
          title: s.t.colState,
          width: const TableConstraint.length(17),
          cellBuilder: (u, c) => switch (u.state) {
            AccountState.locked => cell(
              s.t.accountLocked,
              c,
              style: const Style(fg: Color.red),
            ),
            AccountState.active => cell(
              s.t.accountActive,
              c,
              style: const Style(fg: Color.green),
            ),
            AccountState.withoutPassword => cell(
              s.t.accountNoPassword,
              c,
              style: const Style(fg: Color.magenta),
            ),
            null => cell('?', c, style: const Style(dim: true)),
          },
        ),
        TableColumn(
          title: s.t.colShell,
          width: const TableConstraint.fill(2),
          cellBuilder: (u, c) => cell(u.shell, c),
        ),
        TableColumn(
          title: s.t.colGroups,
          width: const TableConstraint.fill(3),
          cellBuilder: (u, c) =>
              cell(u.groups.join(', '), c, style: const Style(dim: true)),
        ),
      ],
    ),
    s.usersTable,
    s.users.length,
    area,
  );
}
