import 'package:test/test.dart';
import 'package:vigie/src/system/disks.dart';

void main() {
  group('parseThinPools', () {
    test('reads a thin pool', () {
      final pools = parseThinPools('  pve data 852878163968 54.85\n');
      expect(pools, hasLength(1));
      expect(pools[0].name, 'pve/data');
      expect(pools[0].usage, 456839524);
      expect(pools[0].freeSpace, 376049308);
      expect(pools[0].capacity, closeTo(54.85, 0.01));
    });
    test('reads several pools', () {
      final pools = parseThinPools(
        '  pve data 852878163968 54.85\n  vg2 pool 1073741824 50.00\n',
      );
      expect(pools, hasLength(2));
      expect(pools[1].name, 'vg2/pool');
      expect(pools[1].usage, 524288);
      expect(pools[1].freeSpace, 524288);
    });
    test('skips a pool without usage', () {
      expect(parseThinPools('  pve data 852878163968\n'), isEmpty);
    });
    test('skips malformed lines', () {
      expect(parseThinPools('garbage\n'), isEmpty);
    });
    test('skips non numeric values', () {
      expect(parseThinPools('  pve data big 54.85\n'), isEmpty);
    });
    test('returns nothing for empty output', () {
      expect(parseThinPools(''), isEmpty);
    });
    test('reads a percentage with a decimal comma', () {
      final pools = parseThinPools('  pve data 852878163968 54,85\n');
      expect(pools, hasLength(1));
      expect(pools[0].usage, 456839524);
    });
  });
}
