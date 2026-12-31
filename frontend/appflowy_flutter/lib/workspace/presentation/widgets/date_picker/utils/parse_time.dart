final _clockTime = RegExp(
  r'^(\d{1,2})(?::(\d{2}))?\s*(am|pm)?$',
  caseSensitive: false,
);

/// Applies a clock time without reparsing the localized calendar date.
DateTime? parseTimeOnDate(DateTime date, String input) {
  final match = _clockTime.firstMatch(input.trim());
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

  return DateTime(date.year, date.month, date.day, hour, minute);
}
