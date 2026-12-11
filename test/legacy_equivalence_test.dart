// The package must give exactly the dates of the original KHCalendar
// (Napoleon Horoscope), which users have relied on in production.
import 'package:khmer_lunar_calendar/khmer_lunar_calendar.dart';
import 'package:test/test.dart';

import 'legacy/legacy_khmer_calendar.dart';

String _code(KhmerLunarDate d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.sak.index + 1)}${two(d.animal.index + 1)}${d.buddhistEra}'
      '${two(d.month.index + 1)}${d.isWaxing ? 'K' : 'R'}${two(d.day)}'
      '${d.isSilaDay ? 'S' : ''}';
}

void main() {
  test('range() matches the original for every day, 1900 to 2150', () {
    final start = DateTime.utc(1900);
    var expected = start;
    for (final d in KhmerCalendar.range(start, DateTime.utc(2150, 12, 31))) {
      expect(d.date, expected);
      final legacy = KHCalendar.lunarCode(d.date);
      if (_code(d) != legacy) fail('${d.date}: ${_code(d)} != $legacy');
      expected = DateTime.utc(expected.year, expected.month, expected.day + 1);
    }
    expect(expected, DateTime.utc(2151));
  });

  test('KhmerLunarDate.of matches range() on sampled days', () {
    final all = KhmerCalendar.range(DateTime.utc(1900), DateTime.utc(2120, 12, 31)).toList();
    for (var i = 0; i < all.length; i += 37) {
      expect(KhmerLunarDate.of(all[i].date), all[i]);
    }
  });

  test('the time and zone of the input do not matter', () {
    final a = KhmerLunarDate.of(DateTime(2026, 12, 11, 23, 59));
    final b = KhmerLunarDate.of(DateTime.utc(2026, 12, 11));
    expect(a, b);
  });
}
