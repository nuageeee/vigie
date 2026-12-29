import 'dart:io';

import 'package:test/test.dart';
import 'package:vigie/src/version.dart';

void main() {
  test('version matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(
      r'^version:\s*(\S+)',
      multiLine: true,
    ).firstMatch(pubspec);
    expect(match, isNotNull);
    expect(vigieVersion, match!.group(1));
  });
}
