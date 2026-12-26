import 'dart:async';
import 'dart:io';

import 'package:vigie/src/system/cpu.dart';
import 'package:vigie/src/system/disks.dart';
import 'package:vigie/src/system/memory.dart';
import 'package:vigie/src/system/network.dart';
import 'package:vigie/src/system/samplers.dart';
import 'package:vigie/src/system/thermal.dart';

import 'shell.dart';

class Overview {
  final String hostname;
  final String os;
  final String kernel;
  final Duration uptime;
  final String load;
  final List<Memory> memory;
  final List<Disk> disk;
  final String ip;
  final String cpuModelName;
  final double? cpuTemp;

  const Overview({
    required this.hostname,
    required this.os,
    required this.kernel,
    required this.uptime,
    required this.load,
    required this.memory,
    required this.disk,
    required this.ip,
    required this.cpuModelName,
    required this.cpuTemp,
  });
}

const _diskInterval = Duration(seconds: 30);

String _osName() {
  final m = RegExp(
    r'^PRETTY_NAME="?([^"\n]*)"?',
    multiLine: true,
  ).firstMatch(readFile('/etc/os-release'));

  return m?.group(1) ?? 'Linux';
}

String? _kernel;
String? _osNameValue;
String? _cpuModelName;

List<Disk>? _lastDiskList;
DateTime? _lastHourLecture;

Future<Overview> loadOverview(
  CpuSampler cpu,
  RateSampler net,
  RateSampler diskIo,
) async {
  cpu.sample();
  net.sample();
  diskIo.sample();
  final currentTime = DateTime.now();

  _kernel ??= (await capture('uname', ['-r'])).trim();
  _osNameValue ??= _osName();
  _cpuModelName ??= parseCpuModel(readFile('/proc/cpuinfo'));

  final upSeconds =
      double.tryParse(readFile('/proc/uptime').split(' ').first) ?? 0;

  if (_lastHourLecture == null ||
      currentTime.difference(_lastHourLecture!) > _diskInterval) {
    _lastDiskList = await getDisks();
    _lastHourLecture = currentTime;
  }

  return Overview(
    hostname: Platform.localHostname,
    os: _osNameValue!,
    kernel: _kernel!,
    cpuModelName: _cpuModelName!,
    cpuTemp: pickCpuTemperature(readSensors()),
    uptime: Duration(seconds: upSeconds.round()),
    load: readFile('/proc/loadavg').split(' ').take(3).join('  '),
    memory: getMemory(),
    disk: _lastDiskList!,
    ip: await mainIp(),
  );
}
