import 'dart:async';

import 'package:commander_ui/tui.dart';
import 'package:vigie/src/system/cpu.dart';
import 'package:vigie/src/system/disks.dart';
import 'package:vigie/src/system/journal.dart';
import 'package:vigie/src/system/network.dart';
import 'package:vigie/src/system/overview.dart';
import 'package:vigie/src/system/processes.dart';
import 'package:vigie/src/system/samplers.dart';
import 'package:vigie/src/system/services.dart';
import 'package:vigie/src/system/shell.dart';
import 'package:vigie/src/system/users.dart';
import 'package:vigie/src/ui/strings.dart';

enum Section { table, users, process, services, logs }

class PendingAction {
  final String question;
  final Future<CmdResult> Function() run;
  final String done;
  const PendingAction(this.question, this.run, this.done);
}

class TextPrompt {
  final String title;
  final String label;
  final bool obscure;
  final String? Function(String value)? validate;
  final Future<CmdResult> Function(String value) onSubmit;
  final String Function(String value) done;
  final String? confirmLabel;
  String value = '';
  String? error;
  String? first;

  TextPrompt({
    required this.title,
    required this.label,
    required this.onSubmit,
    required this.done,
    this.obscure = false,
    this.validate,
    this.confirmLabel,
  });
}

const scrollBottom = 1 << 30;

class LogView {
  final LogSource source;
  List<LogEntry> entries = [];
  bool loading = true;
  int scroll = scrollBottom;
  int page = 20;

  LogView(this.source);
}

class ClickZone {
  final Rect rect;
  final KeyEvent? key;
  final void Function(int x, int y)? onClick;
  const ClickZone(this.rect, {this.key, this.onClick});
}

class VigieState {
  final bool isRoot;
  final String adminGroup;
  final ServiceManager serviceManager;
  final Strings t;

  final cpu = CpuSampler();
  final net = RateSampler('/proc/net/dev', parseNetwork);
  final diskIo = RateSampler('/proc/diskstats', parseDiskStats);
  final procSampler = ProcSampler();
  final ramHistory = History();

  bool openShell = false;

  Section section = Section.table;

  Overview? overview;
  List<SysUser> users = [];
  List<Proc> processes = [];
  List<Service> services = [];

  final usersTable = TableState<SysUser>();
  final processesTable = TableState<Proc>();
  final topProcessesTable = TableState<Proc>()..activeRow = -1;
  final servicesTable = TableState<Service>();

  late String status = t.ready;
  bool statusError = false;
  PendingAction? pending;
  TextPrompt? prompt;
  LogView? logs;

  bool _refreshing = false;
  bool _refreshAgain = false;

  final clickZones = <ClickZone>[];

  VigieState({
    required this.isRoot,
    required this.adminGroup,
    required this.t,
    required this.serviceManager,
  });

  final events = StreamController<Event>();

  void setMessage(String message, {bool error = false}) {
    status = message;
    statusError = error;
  }

  /// Affiche [done] si la commande a réussi, sinon la raison de l'échec.
  void setResult(CmdResult r, String done) =>
      setMessage(r.ok ? done : t.failure(r), error: !r.ok);

  T? _selected<T>(List<T> items, TableState<T> table) {
    if (items.isEmpty) return null;
    return items[table.activeRow.clamp(0, items.length - 1)];
  }

  void _keepSelection<T>(
    T? before,
    List<T> items,
    TableState<T> table,
    Object Function(T) id,
  ) {
    if (before == null) return;
    final newPos = items.indexWhere((x) => id(x) == id(before));
    if (newPos == -1) return;
    table.activeRow = newPos;
  }

  SysUser? get selectedUser => _selected(users, usersTable);
  Proc? get selectedProcess => _selected(processes, processesTable);
  Service? get selectedService => _selected(services, servicesTable);

  void refreshInBackground({bool all = false}) {
    if (_refreshing) {
      _refreshAgain = true;
      return;
    }
    _refreshing = true;
    refresh(all: all).whenComplete(() {
      _refreshing = false;
      events.add(const CustomEvent('refreshed'));
      if (_refreshAgain) {
        _refreshAgain = false;
        refreshInBackground();
      }
    });
  }

  Future<void> refresh({bool all = false}) async {
    overview = await loadOverview(cpu, net, diskIo);
    ramHistory.push(overview!.memory.first.memPct);
    if (all || section == Section.users) {
      final before = selectedUser;
      users = await loadUsers();
      _keepSelection(before, users, usersTable, (u) => u.uid);
    }
    if (all || section == Section.process || section == Section.table) {
      final before = selectedProcess;
      processes = await procSampler.sample();
      _keepSelection(before, processes, processesTable, (p) => p.pid);
    }
    if ((all || section == Section.services || section == Section.table) &&
        serviceManager == ServiceManager.systemd) {
      final before = selectedService;
      services = await loadServices();
      _keepSelection(before, services, servicesTable, (s) => s.name);
    }
  }
}
