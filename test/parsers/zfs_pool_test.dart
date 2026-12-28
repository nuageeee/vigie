import 'package:test/test.dart';
import 'package:vigie/src/system/disks.dart';

void main() {
  group('parseZfsPools', () {
    test('reads a pool', () {
      final pools = parseZfsPools('vmdata\t3342405167520\t6784564025616\n');
      expect(pools, hasLength(1));
      expect(pools[0].name, 'vmdata');
      expect(pools[0].usage, 3264067546);
      expect(pools[0].freeSpace, 6625550806);
      expect(pools[0].capacity, closeTo(33.0, 0.01));
    });
    test('reads several pools', () {
      final pools = parseZfsPools(
        'vmdata\t3342405167520\t6784564025616\n'
        'data\t3339786593520\t33085696826128\n',
      );
      expect(pools, hasLength(2));
      expect(pools[1].name, 'data');
      expect(pools[1].capacity, closeTo(9.17, 0.01));
    });
    test('skips malformed lines', () {
      expect(parseZfsPools('vmdata\t3342405167520\n'), isEmpty);
    });
    test('skips non numeric values', () {
      expect(parseZfsPools('vmdata\tbig\t6784564025616\n'), isEmpty);
    });
    test('returns nothing for empty output', () {
      expect(parseZfsPools(''), isEmpty);
    });
  });
}
