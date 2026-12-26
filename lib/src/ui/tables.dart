import 'package:commander_ui/tui.dart';
import 'package:vigie/src/ui/components/table.dart';
import 'package:vigie/src/ui/components/formatters.dart';

import '../state.dart';
import '../system/processes.dart';
import '../system/services.dart';
import '../system/users.dart';




// ─── Utilisateurs ──────────────────────────────────────────────────────────



// ─── Processus ─────────────────────────────────────────────────────────────


// ─── Services ──────────────────────────────────────────────────────────────

void renderServices(RenderContext ctx, VigieState s, Rect area) {
  Color? stateColor(Service svc) =>
      svc.isFailed ? Color.red : (svc.isRunning ? Color.green : null);

  final placeholder = switch (s.serviceManager) {
    ServiceManager.systemd => s.t.noServices,
    ServiceManager.none => s.t.noServiceManager,
  };

  frame<Service>(
    ctx,
    s,
    s.t.servicesTableTitle(s.services.length),
    Table<Service>(
      id: Key.symbol(#services),
      items: s.services,
      state: s.servicesTable,
      columnSeparator: ' │ ',
      placeholder: placeholder,
      columns: [
        TableColumn(
          title: '',
          width: const TableConstraint.length(1),
          cellBuilder: (svc, c) =>
              cell('●', c, style: Style(fg: stateColor(svc) ?? Color.white)),
        ),
        TableColumn(
          title: s.t.colService,
          width: const TableConstraint.fill(2),
          cellBuilder: (svc, c) =>
              cell(svc.name, c, style: const Style(bold: true)),
        ),
        TableColumn(
          title: s.t.colState,
          width: const TableConstraint.length(18),
          cellBuilder: (svc, c) => cell(
            '${svc.active} (${svc.sub})',
            c,
            style: Style(fg: stateColor(svc), dim: stateColor(svc) == null),
          ),
        ),
        TableColumn(
          title: s.t.colBoot,
          width: const TableConstraint.length(9),
          cellBuilder: (svc, c) => cell(
            svc.enabled,
            c,
            style: Style(
              fg: svc.enabled == 'enabled' ? Color.cyan : null,
              dim: svc.enabled != 'enabled',
            ),
          ),
        ),
        TableColumn(
          title: s.t.colDescription,
          width: const TableConstraint.fill(3),
          cellBuilder: (svc, c) =>
              cell(svc.description, c, style: const Style(dim: true)),
        ),
      ],
    ),
    s.servicesTable,
    s.services.length,
    area,
  );
}
