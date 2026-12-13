import 'package:khmer_lunar_calendar/khmer_lunar_calendar.dart';
import 'package:test/test.dart';

void main() {
  test('today() uses Cambodian time, not the device zone', () {
    // 18:00 UTC on 10 Dec is 01:00 on 11 Dec in Phnom Penh.
    final now = DateTime.utc(2026, 12, 10, 18);
    expect(KhmerCalendar.today(now).date, DateTime.utc(2026, 12, 11));
    expect(KhmerCalendar.cambodiaNow(now).hour, 1);
  });

  test('month() returns every day of the Gregorian month', () {
    final days = KhmerCalendar.month(2026, 12);
    expect(days, hasLength(31));
    expect(days.first.date, DateTime.utc(2026, 12, 1));
    expect(days.last.date, DateTime.utc(2026, 12, 31));
    expect(KhmerCalendar.month(2028, 2), hasLength(29));
  });

  test('range() crosses years like single lookups', () {
    final days = KhmerCalendar.range(DateTime(2099, 12, 25), DateTime(2101, 1, 5)).toList();
    for (final d in days) {
      expect(KhmerLunarDate.of(d.date), d);
    }
  });

  test('next sila day', () {
    final from = DateTime(2026, 12, 11);
    expect(KhmerCalendar.nextSilaDay(from).date, DateTime.utc(2026, 12, 17));
    expect(KhmerCalendar.daysUntilSilaDay(from), 6);
    expect(KhmerCalendar.daysUntilSilaDay(DateTime(2026, 12, 17)), 0);
    expect(
      KhmerCalendar.nextSilaDay(DateTime(2026, 12, 17), inclusive: false).date,
      DateTime.utc(2026, 12, 24),
    );
  });

  test('sila days of December 2026', () {
    expect(
      KhmerCalendar.silaDays(DateTime(2026, 12), DateTime(2026, 12, 31)).map((d) => d.date.day),
      [2, 9, 17, 24],
    );
  });

  test('Khmer formatting', () {
    expect(KhmerFormat.digits(2570), '២៥៧០');
    expect(KhmerFormat.digits('6:10'), '៦:១០');
    expect(KhmerFormat.time(DateTime.utc(2026, 1, 1, 6, 5)), '៦:០៥');
    expect(KhmerFormat.time(DateTime.utc(2026, 1, 1, 6, 9, 29)), '៦:០៩');
    expect(KhmerFormat.time(DateTime.utc(2026, 1, 1, 6, 9, 30)), '៦:១០');
    expect(KhmerFormat.time(DateTime.utc(2026, 1, 1, 11, 59, 45)), '១២:០០');
    expect(
      KhmerFormat.roundToMinute(DateTime.utc(2026, 1, 1, 6, 9, 40, 500)),
      DateTime.utc(2026, 1, 1, 6, 10),
    );
    expect(KhmerFormat.gregorianDate(DateTime(2026, 12, 11)), 'ថ្ងៃទី ១១ ខែធ្នូ ឆ្នាំ ២០២៦');
    expect(KhmerFormat.weekday(DateTime(2026, 12, 11)), 'សុក្រ');
  });
}
