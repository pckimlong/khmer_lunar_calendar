import 'khmer_lunar_date.dart';
import 'lunar_engine.dart';

/// Calendar-wide lookups: today in Cambodia, ranges, months and sila days.
abstract final class KhmerCalendar {
  /// Cambodia's UTC offset (no daylight saving).
  static const cambodiaOffset = Duration(hours: 7);

  /// Earliest supported Gregorian year.
  static const firstYear = firstSupportedYear;

  /// The current wall-clock time in Cambodia, as a UTC [DateTime] whose
  /// fields read as Cambodian time, whatever the device's zone. Pass [now]
  /// to test.
  static DateTime cambodiaNow([DateTime? now]) =>
      (now ?? DateTime.now()).toUtc().add(cambodiaOffset);

  /// Today's lunar date in Cambodia.
  static KhmerLunarDate today([DateTime? now]) => KhmerLunarDate.of(cambodiaNow(now));

  /// The lunar date of every day from [start] to [end], both included.
  ///
  /// Walks the calendar once, so it is much cheaper than calling
  /// [KhmerLunarDate.of] for each day.
  static Iterable<KhmerLunarDate> range(DateTime start, DateTime end) sync* {
    final last = DateTime.utc(end.year, end.month, end.day);
    final cursor = LunarCursor.at(start);
    while (!cursor.date.isAfter(last)) {
      yield KhmerLunarDate.fromRaw(cursor.current);
      cursor.next();
    }
  }

  /// Every day of the Gregorian [month] of [year].
  static List<KhmerLunarDate> month(int year, int month) =>
      range(DateTime.utc(year, month), DateTime.utc(year, month + 1, 0)).toList();

  /// The first sila day on or after [from] (after it when [inclusive] is
  /// false).
  static KhmerLunarDate nextSilaDay(DateTime from, {bool inclusive = true}) {
    final start = inclusive ? from : DateTime.utc(from.year, from.month, from.day + 1);
    // A sila day comes at least every 8 days.
    return range(
      start,
      DateTime.utc(start.year, start.month, start.day + 9),
    ).firstWhere((d) => d.isSilaDay);
  }

  /// Days from [from]'s calendar day to the next sila day: 0 when [from] is
  /// one.
  static int daysUntilSilaDay(DateTime from) {
    final start = DateTime.utc(from.year, from.month, from.day);
    return nextSilaDay(start).date.difference(start).inDays;
  }

  /// Sila days from [start] to [end], both included.
  static List<KhmerLunarDate> silaDays(DateTime start, DateTime end) =>
      range(start, end).where((d) => d.isSilaDay).toList();
}
