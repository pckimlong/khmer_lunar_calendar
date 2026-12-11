import 'package:khmer_lunar_calendar/khmer_lunar_calendar.dart';
import 'package:test/test.dart';

Matcher _near(int hour, int minute, {int toleranceSeconds = 60}) => predicate<DateTime?>(
  (t) =>
      t != null &&
      (t.difference(DateTime.utc(t.year, t.month, t.day, hour, minute)).inSeconds).abs() <=
          toleranceSeconds,
  'within ${toleranceSeconds}s of $hour:${minute.toString().padLeft(2, '0')}',
);

void main() {
  test('Phnom Penh, 11 December 2026, within a minute of 5000-years.org', () {
    final sun = SunTimes.of(DateTime(2026, 12, 11));
    expect(sun.dawn, _near(5, 47));
    expect(sun.sunrise, _near(6, 10));
    expect(sun.solarNoon, _near(11, 54));
    expect(sun.sunset, _near(17, 37));
    expect(sun.dayLength!.inMinutes, inInclusiveRange(687, 688));
  });

  test('times are Phnom Penh wall-clock, independent of the input zone', () {
    final a = SunTimes.of(DateTime(2026, 6, 21, 23));
    final b = SunTimes.of(DateTime.utc(2026, 6, 21));
    expect(a.sunrise, b.sunrise);
    expect(a.date, DateTime.utc(2026, 6, 21));
  });

  test('order of events through the year', () {
    for (var d = DateTime.utc(2026); d.year == 2026; d = d.add(const Duration(days: 5))) {
      final s = SunTimes.of(d);
      expect(s.dawn!.isBefore(s.sunrise!), isTrue);
      expect(s.sunrise!.isBefore(s.solarNoon), isTrue);
      expect(s.solarNoon.isBefore(s.sunset!), isTrue);
      expect(s.sunset!.isBefore(s.dusk!), isTrue);
      // Phnom Penh's solar noon stays between about 11:40 and 12:15.
      expect(s.solarNoon.hour * 60 + s.solarNoon.minute, inInclusiveRange(700, 735));
    }
  });

  test('polar night has no sunrise', () {
    final s = SunTimes.of(
      DateTime(2026, 12, 21),
      location: const SunLocation(latitude: 78.2, longitude: 15.6, utcOffset: Duration(hours: 1)),
    );
    expect(s.sunrise, isNull);
    expect(s.dayLength, isNull);
  });
}
