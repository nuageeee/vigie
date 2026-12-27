import 'package:test/test.dart';
import 'package:vigie/src/system/guards.dart';
import 'package:vigie/src/system/processes.dart';

const vigie = 4242;
const ancestors = [4200, 3000, 2500];

void main() {
  group('checkProcessTarget', () {
    // Existing cases: no ancestors needed.
    test('refuses pid 1', () {
      expect(checkProcessTarget(1, vigie, []), RefusalReason.initTarget);
    });
    test('refuses vigie itself', () {
      expect(checkProcessTarget(vigie, vigie, []), RefusalReason.vigieTarget);
    });
    test('allows another process', () {
      expect(checkProcessTarget(1234, vigie, []), isNull);
    });
    // Ancestors of vigie.
    test('refuses an ancestor of vigie', () {
      expect(
        checkProcessTarget(3000, vigie, ancestors),
        RefusalReason.ancestorTarget,
      );
    });
    test('refuses the direct parent', () {
      expect(
        checkProcessTarget(4200, vigie, ancestors),
        RefusalReason.ancestorTarget,
      );
    });
    test('still refuses vigie itself with ancestors', () {
      expect(
        checkProcessTarget(vigie, vigie, ancestors),
        RefusalReason.vigieTarget,
      );
    });
    test('still refuses pid 1 with ancestors', () {
      expect(checkProcessTarget(1, vigie, ancestors), RefusalReason.initTarget);
    });
    test('allows an unrelated process with ancestors', () {
      expect(checkProcessTarget(1234, vigie, ancestors), isNull);
    });
  });
  group('parseStartTime', () {
    const stat =
        '1234 (bash) S 1 1234 1234 34816 1234 4194560 1500 0 0 0 3 1 0 0 20 0 1 0 98765 12345678 1000';

    test('reads the start time', () {
      expect(parseStartTime(stat), 98765);
    });
    test('handles a name with spaces and parentheses', () {
      expect(
        parseStartTime(
          '1234 (evil) S 1) S 1 1234 1234 34816 1234 4194560 1500 0 0 0 3 1 0 0 20 0 1 0 98765 12345678 1000',
        ),
        98765,
      );
    });
    test('truncated stat is null', () {
      expect(parseStartTime('1234 (bash) S 1 1234'), isNull);
    });
    test('empty stat is null', () {
      expect(parseStartTime(''), isNull);
    });
  });
}
