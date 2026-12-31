import 'package:appflowy/workspace/presentation/widgets/date_picker/utils/parse_time.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseTimeOnDate', () {
    final date = DateTime(2026, 3, 7, 9, 15);

    test('keeps the selected month and day when editing only the time', () {
      expect(parseTimeOnDate(date, '14:35'), DateTime(2026, 3, 7, 14, 35));
      expect(parseTimeOnDate(date, '0:05'), DateTime(2026, 3, 7, 0, 5));
      expect(parseTimeOnDate(date, '9'), DateTime(2026, 3, 7, 9));
    });

    test('handles noon, midnight and compact AM/PM input', () {
      expect(parseTimeOnDate(date, '12:00 AM'), DateTime(2026, 3, 7));
      expect(parseTimeOnDate(date, '12:00 PM'), DateTime(2026, 3, 7, 12));
      expect(parseTimeOnDate(date, '2:35pm'), DateTime(2026, 3, 7, 14, 35));
    });

    test('rejects invalid times instead of rolling into another day', () {
      for (final input in ['', '24:00', '12:60', '0am', '13pm', '9:']) {
        expect(parseTimeOnDate(date, input), isNull, reason: input);
      }
    });
  });
}
