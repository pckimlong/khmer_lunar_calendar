// Rough timings: dart run tool/benchmark.dart
import 'package:khmer_lunar_calendar/khmer_lunar_calendar.dart';

void time(String label, int runs, void Function() body) {
  body(); // warm up
  final sw = Stopwatch()..start();
  for (var i = 0; i < runs; i++) {
    body();
  }
  final us = sw.elapsedMicroseconds / runs;
  print('${label.padRight(46)} ${us.toStringAsFixed(1).padLeft(9)} µs');
}

void main() {
  time('KhmerLunarDate.of(1 Jan)', 2000, () => KhmerLunarDate.of(DateTime(2026)));
  time(
    'KhmerLunarDate.of(31 Dec, worst case)',
    2000,
    () => KhmerLunarDate.of(DateTime(2026, 12, 31)),
  );
  time('KhmerCalendar.today()', 2000, KhmerCalendar.today);
  time('KhmerCalendar.month(2026, 12) (31 days)', 2000, () => KhmerCalendar.month(2026, 12));
  time(
    'KhmerCalendar.nextSilaDay(31 Dec)',
    2000,
    () => KhmerCalendar.nextSilaDay(DateTime(2026, 12, 31)),
  );
  time('SunTimes.of(today)', 2000, () => SunTimes.of(DateTime(2026, 12, 11)));
  time(
    'range(), whole year 2026 (365 days)',
    200,
    () => KhmerCalendar.range(DateTime(2026), DateTime(2026, 12, 31)).length,
  );
}
