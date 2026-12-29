import 'dart:io';

import 'package:vigie/src/state.dart';
import 'package:vigie/src/system/guards.dart';
import 'package:vigie/src/system/shell.dart';

String errorObject(Object error) {
  if (error is ProcessException) {
    return error.message;
  }
  return error.toString().split('\n').first;
}

/// UI texts, one instance per language (see [stringsFor]).
class Strings {
  // --- Startup and status bar ------------------------------------------------
  final String notLinux;
  final String readOnly;
  final String ready;
  final String cancelled;
  final String refreshing;
  final String rootRequired;
  final String loading;
  final String Function(String exe, int code) cmdFailed;
  final String Function(String exe, Object error) cmdLaunchError;
  final String Function(String version) helpText;

  // --- Navigation ------------------------------------------------------------
  final String navigation;
  final String sectionDashboard;
  final String sectionUsers;
  final String sectionProcesses;
  final String sectionServices;
  final String sectionLogs;

  // --- System panel ----------------------------------------------------------
  final String system;
  final String host;
  final String os;
  final String kernel;
  final String uptime;
  final String ip;

  // --- Dashboard -------------------------------------------------------------
  final String Function(int cores, String pct, double? temp) cpuTitle;
  final String cpuModel;
  final String Function(int count, String total) disksTitle;
  final String Function(String used, String total) memoryTitle;
  final String network;
  final String diskActivity;
  final String diskRead;
  final String diskWrite;
  final String servicesTitle;
  final String Function(int running, int total) servicesRunning;
  final String Function(int count) servicesFailed;
  final String goToServices;
  final String topProcesses;

  // --- Users tab -------------------------------------------------------------
  final String Function(int count) usersTitle;
  final String noUsers;
  final String colName;
  final String colUid;
  final String colAdmin;
  final String colState;
  final String colShell;
  final String colGroups;
  final String adminYes;
  final String accountActive;
  final String accountLocked;
  final String accountNoPassword;

  // --- Processes tab ---------------------------------------------------------
  final String Function(int count) processesTitle;
  final String noProcesses;
  final String colPid;
  final String colUser;
  final String colCpu;
  final String colRam;
  final String colMemory;
  final String colCommand;

  // --- Services tab ----------------------------------------------------------
  final String Function(int count) servicesTableTitle;
  final String noServices;
  final String noServiceManager;
  final String colService;
  final String colBoot;
  final String colDescription;

  // --- Logs tab --------------------------------------------------------------
  final String logsLoading;
  final String logsEmpty;
  final String logsEmptyReadOnly;
  final String logsUnavailable;

  // --- Action bar ------------------------------------------------------------
  final String btnAdd;
  final String btnPassword;
  final String btnLock;
  final String btnAdmin;
  final String btnDelete;
  final String btnTerm;
  final String btnKill;
  final String btnStart;
  final String btnStop;
  final String btnRestart;
  final String btnEnable;
  final String btnDisable;
  final String btnLogs;
  final String btnTerminal;
  final String btnRefresh;
  final String btnQuit;

  // --- Prompts ---------------------------------------------------------------
  final String promptHelp;
  final String newUserTitle;
  final String newUserLabel;
  final String usernameRule;
  final String Function(String name) passwordTitle;
  final String passwordLabel;
  final String passwordConfirmLabel;
  final String passwordRule;
  final String passwordControlChars;
  final String passwordMismatch;
  final String Function(String n, String home) askDeleteUserKeepHome;

  // --- Confirmations ---------------------------------------------------------
  final String yesKey;
  final String yes;
  final String noKey;
  final String no;
  final String Function(String name) typeToConfirm;
  final String nameMismatch;
  final String Function(String name) askStart;
  final String Function(String name) askStop;
  final String Function(String name) askRestart;
  final String Function(String name) askEnable;
  final String Function(String name) askDisable;
  final String Function(String command, int pid) askTerm;
  final String Function(String command, int pid) askKill;
  final String Function(String name) askUnlock;
  final String Function(String name) askLock;
  final String Function(String group, String name) askRevokeAdmin;
  final String Function(String group, String name) askGrantAdmin;
  final String Function(String name, String home) askDeleteUser;

  // --- Action results --------------------------------------------------------
  final String Function(String name) serviceStarted;
  final String Function(String name) serviceStopped;
  final String Function(String name) serviceRestarted;
  final String Function(String name) serviceEnabled;
  final String Function(String name) serviceDisabled;
  final String Function(String command, int pid) processTermSent;
  final String Function(String command, int pid) processKilled;
  final String Function(String name) userCreated;
  final String Function(String name) userDeleted;
  final String Function(String name) passwordChanged;
  final String Function(String name) userUnlocked;
  final String Function(String name) userLocked;
  final String Function(String name, String group) adminRevoked;
  final String Function(String name, String group) adminGranted;
  final String Function(String n, String home) userDeletedKeepHome;
  final String Function(String n, String home) homeNotRemoved;
  final String Function(String cmd, int pid) processChanged;

  // --- Refusals --------------------------------------------------------------
  final String Function(RefusalReason r, String verb, String action)
  refusalMessage;
  final String Function(String v) verb;
  final String accountNeedsPassword;
  final String stateUnchanged;

  // --- Units -----------------------------------------------------------------
  /// Byte, kilo, mega, giga.
  final List<String> byteUnits;
  final String dayUnit;

  const Strings({
    required this.notLinux,
    required this.readOnly,
    required this.ready,
    required this.cancelled,
    required this.refreshing,
    required this.rootRequired,
    required this.loading,
    required this.cmdFailed,
    required this.cmdLaunchError,
    required this.navigation,
    required this.sectionDashboard,
    required this.sectionUsers,
    required this.sectionProcesses,
    required this.sectionServices,
    required this.sectionLogs,
    required this.system,
    required this.host,
    required this.os,
    required this.kernel,
    required this.uptime,
    required this.ip,
    required this.cpuTitle,
    required this.cpuModel,
    required this.disksTitle,
    required this.memoryTitle,
    required this.network,
    required this.diskActivity,
    required this.diskRead,
    required this.diskWrite,
    required this.servicesTitle,
    required this.servicesRunning,
    required this.servicesFailed,
    required this.goToServices,
    required this.topProcesses,
    required this.usersTitle,
    required this.noUsers,
    required this.colName,
    required this.colUid,
    required this.colAdmin,
    required this.colState,
    required this.colShell,
    required this.colGroups,
    required this.adminYes,
    required this.accountActive,
    required this.accountLocked,
    required this.accountNoPassword,
    required this.processesTitle,
    required this.noProcesses,
    required this.colPid,
    required this.colUser,
    required this.colCpu,
    required this.colRam,
    required this.colMemory,
    required this.colCommand,
    required this.servicesTableTitle,
    required this.noServices,
    required this.noServiceManager,
    required this.colService,
    required this.colBoot,
    required this.colDescription,
    required this.logsLoading,
    required this.logsEmpty,
    required this.logsEmptyReadOnly,
    required this.logsUnavailable,
    required this.btnAdd,
    required this.btnPassword,
    required this.btnLock,
    required this.btnAdmin,
    required this.btnDelete,
    required this.btnTerm,
    required this.btnKill,
    required this.btnStart,
    required this.btnStop,
    required this.btnRestart,
    required this.btnEnable,
    required this.btnDisable,
    required this.btnLogs,
    required this.btnTerminal,
    required this.btnRefresh,
    required this.btnQuit,
    required this.promptHelp,
    required this.newUserTitle,
    required this.newUserLabel,
    required this.usernameRule,
    required this.passwordTitle,
    required this.passwordLabel,
    required this.passwordConfirmLabel,
    required this.passwordRule,
    required this.passwordControlChars,
    required this.passwordMismatch,
    required this.yesKey,
    required this.yes,
    required this.noKey,
    required this.no,
    required this.typeToConfirm,
    required this.nameMismatch,
    required this.askStart,
    required this.askStop,
    required this.askRestart,
    required this.askEnable,
    required this.askDisable,
    required this.askTerm,
    required this.askKill,
    required this.askUnlock,
    required this.askLock,
    required this.askRevokeAdmin,
    required this.askGrantAdmin,
    required this.askDeleteUser,
    required this.serviceStarted,
    required this.serviceStopped,
    required this.serviceRestarted,
    required this.serviceEnabled,
    required this.serviceDisabled,
    required this.processTermSent,
    required this.processKilled,
    required this.userCreated,
    required this.userDeleted,
    required this.passwordChanged,
    required this.userUnlocked,
    required this.userLocked,
    required this.adminRevoked,
    required this.adminGranted,
    required this.refusalMessage,
    required this.verb,
    required this.accountNeedsPassword,
    required this.stateUnchanged,
    required this.byteUnits,
    required this.dayUnit,
    required this.askDeleteUserKeepHome,
    required this.userDeletedKeepHome,
    required this.homeNotRemoved,
    required this.processChanged,
    required this.helpText,
  });

  String sectionLabel(Section section) => switch (section) {
    Section.table => sectionDashboard,
    Section.users => sectionUsers,
    Section.process => sectionProcesses,
    Section.services => sectionServices,
    Section.logs => sectionLogs,
  };

  /// Failure message of a command: its own output if it gave one,
  /// otherwise a translated message.
  String failure(CmdResult r) {
    final output = r.output;
    if (output != null && output.isNotEmpty) return output;
    final error = r.error;
    if (error != null) return cmdLaunchError(r.exe, error);
    return cmdFailed(r.exe, r.exitCode ?? -1);
  }
}

final fr = Strings(
  // Startup and status bar
  notLinux: 'Vigie ne fonctionne que sous Linux.',
  readOnly: 'Mode lecture seule : lance "sudo vigie" pour agir sur le système',
  ready: 'Prêt',
  cancelled: 'Annulé',
  refreshing: 'Rafraîchissement...',
  rootRequired: 'Action impossible : relance Vigie avec sudo',
  loading: ' Chargement...',
  cmdFailed: (exe, code) => '$exe a échoué (code : $code)',
  cmdLaunchError: (exe, e) => 'Impossible de lancer $exe : ${errorObject(e)}',
  helpText: (version) =>
      '''Vigie $version : gérer un serveur Linux depuis une seule fenêtre de terminal.

Utilisation : vigie [options]
              sudo vigie [options]   (pour agir sur le système)

Options :
  --lang fr|en     Langue de l'interface (par défaut : celle du système)
  --section N      Onglet de départ (1 Aperçu, 2 Utilisateurs, 3 Processus, 4 Services, 5 Journaux)
  --no-mouse       Désactive la souris
  --no-session     Sans superviseur de session (le terminal intégré ! est alors indisponible)
  -h, --help       Affiche cette aide
  --version        Affiche la version

Documentation : https://nuageeee.github.io/vigie/
''',

  // Navigation
  navigation: 'Navigation',
  sectionDashboard: 'Aperçu',
  sectionUsers: 'Utilisateurs',
  sectionProcesses: 'Processus',
  sectionServices: 'Services',
  sectionLogs: 'Journaux',

  // System panel
  system: 'Système',
  host: 'Hôte',
  os: 'OS',
  kernel: 'Noyau',
  uptime: 'Démarré depuis',
  ip: 'IP',

  // Dashboard
  cpuTitle: (n, pct, temp) =>
      'CPU · $n cœurs · $pct% ${temp == null ? '' : ' · ${temp.toStringAsFixed(0)} °C'}',
  cpuModel: 'Processeur',
  disksTitle: (n, total) => 'Disques · $n · Total · $total',
  memoryTitle: (used, total) => 'Mémoires · Utilisé · $used · Total · $total',
  network: 'Réseaux',
  diskActivity: 'Activité · tous les disques',
  diskRead: 'Lecture',
  diskWrite: 'Écriture',
  servicesTitle: ' Services ',
  servicesRunning: (r, t) => 'Services actifs : $r / $t',
  servicesFailed: (n) => 'Services en échec : $n',
  goToServices: '→ touche 4 pour aller les gérer',
  topProcesses: 'Top processus',

  // Users tab
  usersTitle: (n) => 'Utilisateurs ($n)',
  noUsers: 'Aucun utilisateur',
  colName: 'Nom',
  colUid: 'UID',
  colAdmin: 'Admin',
  colState: 'État',
  colShell: 'Shell',
  colGroups: 'Groupes',
  adminYes: 'oui',
  accountActive: 'actif',
  accountLocked: 'verrouillé',
  accountNoPassword: 'sans mot de passe',

  // Processes tab
  processesTitle: (n) => 'Processus ($n) · triés par CPU',
  noProcesses: 'Aucun processus',
  colPid: 'PID',
  colUser: 'Utilisateur',
  colCpu: 'CPU %',
  colRam: 'RAM %',
  colMemory: 'Mémoire',
  colCommand: 'Commande',

  // Services tab
  servicesTableTitle: (n) => 'Services systemd ($n)',
  noServices: 'Aucun service',
  noServiceManager: 'systemd non détecté : gestion des services indisponible',
  colService: 'Service',
  colBoot: 'Au boot',
  colDescription: 'Description',

  // Logs tab
  logsLoading: 'Lecture du journal…',
  logsEmpty: 'Journal vide',
  logsEmptyReadOnly:
      'Journal vide : lancez « sudo vigie » pour voir les journaux système',
  logsUnavailable: 'Journaux indisponibles sans systemd',

  // Action bar
  btnAdd: 'ajouter',
  btnPassword: 'mot de passe',
  btnLock: 'verrouiller',
  btnAdmin: 'admin',
  btnDelete: 'supprimer',
  btnTerm: 'arrêter',
  btnKill: 'tuer',
  btnStart: 'démarrer',
  btnStop: 'arrêter',
  btnRestart: 'redémarrer',
  btnEnable: 'activer boot',
  btnDisable: 'désactiver boot',
  btnLogs: 'Journal',
  btnTerminal: 'terminal',
  btnRefresh: 'rafraîchir',
  btnQuit: 'quitter',

  // Prompts
  promptHelp: ' Entrée valider · Échap annuler',
  newUserTitle: ' Nouvel utilisateur ',
  newUserLabel: 'Nom',
  usernameRule: 'Minuscules, chiffres, - et _ uniquement (32 max)',
  passwordTitle: (n) => ' Mot de passe de $n ',
  passwordLabel: 'Nouveau mot de passe',
  passwordConfirmLabel: 'Confirmez le mot de passe',
  passwordRule: '8 caractères minimum',
  passwordControlChars: 'Caractères invisibles interdits',
  passwordMismatch: 'Les mots de passe ne correspondent pas',
  askDeleteUserKeepHome: (n, home) =>
      'SUPPRIMER $n ? Son dossier $home est hors de /home : il sera conservé',

  // Confirmations
  yesKey: 'o',
  yes: 'Oui',
  noKey: 'n',
  no: 'Non',
  typeToConfirm: (n) => 'Tapez « $n » pour confirmer',
  nameMismatch: 'Le nom ne correspond pas',
  askStart: (n) => 'Démarrer $n ?',
  askStop: (n) => 'Arrêter $n ?',
  askRestart: (n) => 'Redémarrer $n ?',
  askEnable: (n) => 'Activer $n au démarrage ?',
  askDisable: (n) => 'Désactiver $n au démarrage ?',
  askTerm: (cmd, pid) => "Demander l'arrêt de $cmd (PID $pid) ?",
  askKill: (cmd, pid) => 'TUER $cmd (PID $pid) sans sommation ?',
  askUnlock: (n) => 'Déverrouiller $n ?',
  askLock: (n) => 'Verrouiller $n ?',
  askRevokeAdmin: (g, n) => 'Retirer les droits admin ($g) à $n ?',
  askGrantAdmin: (g, n) => 'Donner les droits admin ($g) à $n ?',
  askDeleteUser: (n, home) => 'SUPPRIMER $n et son dossier $home ?',

  // Action results
  serviceStarted: (n) => '$n démarré',
  serviceStopped: (n) => '$n arrêté',
  serviceRestarted: (n) => '$n redémarré',
  serviceEnabled: (n) => '$n activé au démarrage',
  serviceDisabled: (n) => '$n désactivé au démarrage',
  processTermSent: (cmd, pid) => "Signal d'arrêt envoyé à $cmd ($pid)",
  processKilled: (cmd, pid) => '$cmd ($pid) tué',
  userCreated: (n) =>
      'Utilisateur $n créé (pense à lui donner un mot de passe : p)',
  userDeleted: (n) => 'Utilisateur $n supprimé',
  passwordChanged: (n) => 'Mot de passe de $n modifié',
  userUnlocked: (n) => '$n déverrouillé',
  userLocked: (n) => '$n verrouillé',
  adminRevoked: (n, g) => '$n retiré du groupe $g',
  adminGranted: (n, g) => '$n ajouté au groupe $g',
  userDeletedKeepHome: (n, home) =>
      'Utilisateur $n supprimé (dossier $home conservé)',
  homeNotRemoved: (n, home) => 'Compte $n supprimé, mais pas son dossier $home',
  processChanged: (cmd, pid) => "$cmd ($pid) n'existe plus : rien n'a été tué",

  // Refusals
  refusalMessage: ((r, verb, action) => switch (r) {
    RefusalReason.selfTarget =>
      'Refusé : impossible de $verb votre propre compte.',
    RefusalReason.rootTarget =>
      "Refusé : impossible de $verb $action, c'est le compte root,",
    RefusalReason.initTarget =>
      "Refusé : impossible de $verb le processus $action, c'est le processus init de systemd.",
    RefusalReason.vigieTarget =>
      "Refusé : impossible de $verb le processus $action, c'est vigie lui-même.",
    RefusalReason.lastAdmin =>
      "Refusé : impossible de $verb $action, c'est le dernier compte administrateur.",
    RefusalReason.ancestorTarget =>
      "Refusé : impossible de $verb le processus $action, Vigie en dépend (le tuer couperait votre session).",
  }),
  verb: (v) => switch (v) {
    'stop' => 'arrêter',
    'disable' => 'désactiver',
    'restart' => 'redémarrer',
    'delete' => 'supprimer',
    'term' => 'terminer',
    'kill' => 'tuer',
    'lock' => 'verrouiller',
    'revokeAdmin' => 'retirer les droits admin de',
    _ => v,
  },
  accountNeedsPassword: 'Définissez d\'abord un mot de passe (touche p)',
  stateUnchanged: "L'action n'a pas changé l'état du compte",

  // Units
  byteUnits: const ['o', 'Ko', 'Mo', 'Go'],
  dayUnit: 'j',
);

final en = Strings(
  // Startup and status bar
  notLinux: 'Vigie only works on Linux.',
  readOnly: 'Read-only mode: run "sudo vigie" to act on the system',
  ready: 'Ready',
  cancelled: 'Cancelled',
  refreshing: 'Refreshing...',
  rootRequired: 'Action not allowed: restart Vigie with sudo',
  loading: ' Loading...',
  cmdFailed: (exe, code) => '$exe failed (code: $code)',
  cmdLaunchError: (exe, e) => 'Could not launch $exe: ${errorObject(e)}',
  helpText: (version) =>
      '''
Vigie $version: manage a Linux server from a single terminal window.

Usage: vigie [options]
       sudo vigie [options]   (to act on the system)

Options:
  --lang fr|en     Interface language (default: the system language)
  --section N      Starting tab (1 Dashboard, 2 Users, 3 Processes, 4 Services, 5 Logs)
  --no-mouse       Disables the mouse
  --no-session     No session supervisor (the built-in terminal ! is then unavailable)
  -h, --help       Shows this help
  --version        Shows the version

Documentation: https://nuageeee.github.io/vigie/
''',

  // Navigation
  navigation: 'Navigation',
  sectionDashboard: 'Dashboard',
  sectionUsers: 'Users',
  sectionProcesses: 'Processes',
  sectionServices: 'Services',
  sectionLogs: 'Logs',

  // System panel
  system: 'System',
  host: 'Host',
  os: 'OS',
  kernel: 'Kernel',
  uptime: 'Uptime',
  ip: 'IP',

  // Dashboard
  cpuTitle: (n, pct, temp) =>
      'CPU · $n cores · $pct% ${temp == null ? '' : ' · ${temp.toStringAsFixed(0)} °C'}',
  cpuModel: 'CPU',
  disksTitle: (n, total) => 'Disks · $n · Total · $total',
  memoryTitle: (used, total) => 'Memory · Used · $used · Total · $total',
  network: 'Network',
  diskActivity: "Activity · all disks",
  diskRead: 'Read',
  diskWrite: 'Write',
  servicesTitle: ' Services ',
  servicesRunning: (r, t) => 'Running services: $r / $t',
  servicesFailed: (n) => 'Failed services: $n',
  goToServices: '→ press 4 to manage them',
  topProcesses: 'Top processes',

  // Users tab
  usersTitle: (n) => 'Users ($n)',
  noUsers: 'No users',
  colName: 'Name',
  colUid: 'UID',
  colAdmin: 'Admin',
  colState: 'State',
  colShell: 'Shell',
  colGroups: 'Groups',
  adminYes: 'yes',
  accountActive: 'active',
  accountLocked: 'locked',
  accountNoPassword: 'no password',

  // Processes tab
  processesTitle: (n) => 'Processes ($n) · sorted by CPU',
  noProcesses: 'No processes',
  colPid: 'PID',
  colUser: 'User',
  colCpu: 'CPU %',
  colRam: 'RAM %',
  colMemory: 'Memory',
  colCommand: 'Command',

  // Services tab
  servicesTableTitle: (n) => 'systemd services ($n)',
  noServices: 'No services',
  noServiceManager: 'systemd not detected: service management unavailable',
  colService: 'Service',
  colBoot: 'On boot',
  colDescription: 'Description',

  // Logs tab
  logsLoading: 'Reading the log…',
  logsEmpty: 'Empty log',
  logsEmptyReadOnly: 'Empty log: run "sudo vigie" to see system logs',
  logsUnavailable: 'Logs unavailable without systemd',

  // Action bar
  btnAdd: 'add',
  btnPassword: 'password',
  btnLock: 'lock',
  btnAdmin: 'admin',
  btnDelete: 'delete',
  btnTerm: 'stop',
  btnKill: 'kill',
  btnStart: 'start',
  btnStop: 'stop',
  btnRestart: 'restart',
  btnEnable: 'enable boot',
  btnDisable: 'disable boot',
  btnLogs: 'Log',
  btnTerminal: 'terminal',
  btnRefresh: 'refresh',
  btnQuit: 'quit',

  // Prompts
  promptHelp: ' Enter confirm · Esc cancel',
  newUserTitle: ' New user ',
  newUserLabel: 'Name',
  usernameRule: 'Lowercase, digits, - and _ only (32 max)',
  passwordTitle: (n) => ' Password for $n ',
  passwordLabel: 'New password',
  passwordConfirmLabel: 'Confirm the password',
  passwordRule: '8 characters minimum',
  passwordControlChars: 'Invisible characters are not allowed',
  passwordMismatch: 'Passwords do not match',
  askDeleteUserKeepHome: (n, home) =>
      'DELETE $n? Their folder $home is outside /home: it will be kept',

  // Confirmations
  yesKey: 'y',
  yes: 'Yes',
  noKey: 'n',
  no: 'No',
  typeToConfirm: (n) => 'Type "$n" to confirm',
  nameMismatch: 'The name does not match',
  askStart: (n) => 'Start $n?',
  askStop: (n) => 'Stop $n?',
  askRestart: (n) => 'Restart $n?',
  askEnable: (n) => 'Enable $n at boot?',
  askDisable: (n) => 'Disable $n at boot?',
  askTerm: (cmd, pid) => 'Ask $cmd (PID $pid) to terminate?',
  askKill: (cmd, pid) => 'KILL $cmd (PID $pid) without warning?',
  askUnlock: (n) => 'Unlock $n?',
  askLock: (n) => 'Lock $n?',
  askRevokeAdmin: (g, n) => 'Revoke admin rights ($g) from $n?',
  askGrantAdmin: (g, n) => 'Grant admin rights ($g) to $n?',
  askDeleteUser: (n, home) => 'DELETE $n and their home $home?',

  // Action results
  serviceStarted: (n) => '$n started',
  serviceStopped: (n) => '$n stopped',
  serviceRestarted: (n) => '$n restarted',
  serviceEnabled: (n) => '$n enabled at boot',
  serviceDisabled: (n) => '$n disabled at boot',
  processTermSent: (cmd, pid) => 'Stop signal sent to $cmd ($pid)',
  processKilled: (cmd, pid) => '$cmd ($pid) killed',
  userCreated: (n) => 'User $n created (remember to set a password: p)',
  userDeleted: (n) => 'User $n deleted',
  passwordChanged: (n) => 'Password for $n changed',
  userUnlocked: (n) => '$n unlocked',
  userLocked: (n) => '$n locked',
  adminRevoked: (n, g) => '$n removed from group $g',
  adminGranted: (n, g) => '$n added to group $g',
  userDeletedKeepHome: (n, home) => 'User $n deleted (folder $home kept)',
  homeNotRemoved: (n, home) => 'Account $n deleted, but not its folder $home',
  processChanged: (cmd, pid) =>
      '$cmd ($pid) no longer exists: nothing was killed',

  // Refusals
  refusalMessage: ((r, verb, action) => switch (r) {
    RefusalReason.selfTarget => "Refused: you can't $verb your own account.",
    RefusalReason.rootTarget =>
      "Refused: you can't $verb $action, it's the root account.",
    RefusalReason.initTarget =>
      "Refused: you can't $verb the process $action, it's the systemd process.",
    RefusalReason.vigieTarget =>
      "Refused: you can't $verb the process $action, it's Vigie itself.",
    RefusalReason.lastAdmin =>
      "Refused: you can't $verb $action, it's the last administrator account.",
    RefusalReason.ancestorTarget =>
      "Refused: you can't $verb the process $action, Vigie depends on it (killing it would end your session).",
  }),
  verb: (v) => switch (v) {
    'stop' => 'stop',
    'disable' => 'disable',
    'restart' => 'restart',
    'delete' => 'delete',
    'lock' => 'lock',
    'term' => 'terminate',
    'kill' => 'kill',
    'revokeAdmin' => 'remove admin rights from',
    _ => v,
  },
  accountNeedsPassword: 'Set a password first (key p)',
  stateUnchanged: 'The action did not change the account state',

  // Units
  byteUnits: const ['B', 'KB', 'MB', 'GB'],
  dayUnit: 'd',
);

/// Language code for a locale: 'fr' if it starts with "fr", otherwise 'en'.
String langCode(String locale) =>
    locale.toLowerCase().startsWith('fr') ? 'fr' : 'en';

Strings stringsFor(String locale) => langCode(locale) == 'fr' ? fr : en;
