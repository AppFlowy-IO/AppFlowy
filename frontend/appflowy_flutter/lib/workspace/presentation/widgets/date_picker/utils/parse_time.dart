final _clockTime = RegExp(
  r'^(\d{1,2})(?::(\d{2}))?\s*(am|pm)?$',
  caseSensitive: false,
);

/// Applies a clock time without reparsing the localized calendar date.
DateTime? parseTimeOnDate(
  DateTime date,
  String input, {
  List<String> dayPeriods = const ['AM', 'PM'],
  int zeroDigit = 48,
}) {
  var text = input.trim().toLowerCase();
  for (final (index, marker) in dayPeriods.indexed) {
    final suffix = marker.toLowerCase();
    if (suffix.isNotEmpty && text.endsWith(suffix)) {
      final clock = text.substring(0, text.length - suffix.length);
      text = clock + (index == 0 ? 'am' : 'pm');
      break;
    }
  }
  if (zeroDigit != 48) {
    text = String.fromCharCodes(
      text.runes.map((code) {
        final digit = code - zeroDigit;
        return digit >= 0 && digit <= 9 ? 48 + digit : code;
      }),
    );
  }

  final match = _clockTime.firstMatch(text);
  if (match == null) {
    return null;
  }

  var hour = int.parse(match[1]!);
  final minute = int.parse(match[2] ?? '0');
  final period = match[3]?.toLowerCase();
  if (minute > 59 || hour > 23) {
    return null;
  }
  if (period != null) {
    if (hour < 1 || hour > 12) {
      return null;
    }
    hour = hour % 12 + (period == 'pm' ? 12 : 0);
  }

  final result = DateTime(date.year, date.month, date.day, hour, minute);
  // Local constructors normalize times in a daylight-saving gap.
  if (result.year != date.year ||
      result.month != date.month ||
      result.day != date.day ||
      result.hour != hour ||
      result.minute != minute) {
    return null;
  }
  return result;
}
