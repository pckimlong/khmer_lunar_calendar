import 'package:khmer_lunar_calendar/khmer_lunar_calendar.dart';
import 'package:test/test.dart';

void main() {
  group('matches the 5000-years.org calendar for December 2026', () {
    // Gregorian day → expected lunar day, from the website's month view.
    final expected = {
      DateTime(2026, 11, 29): (5, LunarPhase.waning, KhmerLunarMonth.kadeuk, false),
      DateTime(2026, 12, 1): (7, LunarPhase.waning, KhmerLunarMonth.kadeuk, false),
      DateTime(2026, 12, 2): (8, LunarPhase.waning, KhmerLunarMonth.kadeuk, true),
      DateTime(2026, 12, 9): (15, LunarPhase.waning, KhmerLunarMonth.kadeuk, true),
      DateTime(2026, 12, 10): (1, LunarPhase.waxing, KhmerLunarMonth.migasir, false),
      DateTime(2026, 12, 11): (2, LunarPhase.waxing, KhmerLunarMonth.migasir, false),
      DateTime(2026, 12, 17): (8, LunarPhase.waxing, KhmerLunarMonth.migasir, true),
      DateTime(2026, 12, 24): (15, LunarPhase.waxing, KhmerLunarMonth.migasir, true),
      DateTime(2026, 12, 25): (1, LunarPhase.waning, KhmerLunarMonth.migasir, false),
      DateTime(2027, 1, 1): (8, LunarPhase.waning, KhmerLunarMonth.migasir, true),
    };
    for (final MapEntry(key: date, value: (day, phase, month, sila)) in expected.entries) {
      test('$date', () {
        final d = KhmerLunarDate.of(date);
        expect((d.day, d.phase, d.month, d.isSilaDay), (day, phase, month, sila));
      });
    }

    test('year and full text', () {
      final d = KhmerLunarDate.of(DateTime(2026, 12, 11));
      expect(d.buddhistEra, 2570);
      expect(d.animal, KhmerZodiacAnimal.horse);
      expect(d.sak, KhmerSak.attha);
      expect(d.toKhmerString(), 'ថ្ងៃសុក្រ ២កើត ខែមិគសិរ ឆ្នាំមមី អដ្ឋស័ក ពុទ្ធសករាជ ២៥៧០');
      expect(KhmerLunarDate.of(DateTime(2026, 12, 24)).isFullMoon, isTrue);
    });
  });

  test('every lunar month has four sila days and runs 29 or 30 days', () {
    final days = KhmerCalendar.range(DateTime.utc(1900, 2), DateTime.utc(2100, 11, 30)).toList();
    var month = <KhmerLunarDate>[];
    void check() {
      if (month.isEmpty || !month.first.isFirstDayOfMonth) return;
      final first = month.first;
      expect(month.length, first.daysInMonth, reason: '${first.date}');
      expect(month.last.isLastDayOfMonth, isTrue, reason: '${first.date}');
      expect(month.where((d) => d.isSilaDay).map((d) => d.dayOfMonth), [
        8,
        15,
        23,
        first.daysInMonth,
      ], reason: '${first.date}');
    }

    for (final d in days) {
      if (d.isFirstDayOfMonth) {
        check();
        month = [];
      }
      month.add(d);
      expect(d.month, month.first.month, reason: '${d.date}');
    }
  });

  test('leap-month years use the two អាសាឍ months, others the single one', () {
    for (var year = 1901; year <= 2100; year++) {
      final months = KhmerCalendar.range(
        DateTime.utc(year, 6),
        DateTime.utc(year, 9, 30),
      ).map((d) => d.month).toSet();
      final leap = months.contains(KhmerLunarMonth.pathamasadh);
      expect(months.contains(KhmerLunarMonth.tutiyasadh), leap, reason: '$year');
      expect(months.contains(KhmerLunarMonth.asadh), !leap, reason: '$year');
    }
  });

  test('the Buddhist Era changes on 1 រោច ពិសាខ', () {
    final days = KhmerCalendar.range(DateTime.utc(2026, 4), DateTime.utc(2026, 6, 30)).toList();
    final i = days.indexWhere((d) => d.buddhistEra == 2570);
    expect(days[i].month, KhmerLunarMonth.pisak);
    expect((days[i].day, days[i].phase), (1, LunarPhase.waning));
    expect(days[i - 1].buddhistEra, 2569);
  });

  test('the animal year turns at Moha Songkran, the sak on Lerng Sak', () {
    KhmerZodiacAnimal animal(int y, int m, int d) => KhmerLunarDate.of(DateTime(y, m, d)).animal;
    KhmerSak sak(int y, int m, int d) => KhmerLunarDate.of(DateTime(y, m, d)).sak;

    // 2026 starts on 14 April at 10:48, before noon, so that day is new.
    expect(animal(2026, 4, 13), KhmerZodiacAnimal.snake);
    expect(animal(2026, 4, 14), KhmerZodiacAnimal.horse);
    // 2019 starts on 14 April at 15:12, after noon, so that day is old.
    expect(animal(2019, 4, 14), animal(2019, 4, 13));
    expect(animal(2019, 4, 15), isNot(animal(2019, 4, 14)));
    // 1974 starts at midnight between 13 and 14 April.
    expect(animal(1974, 4, 13), animal(1974, 4, 12));
    expect(animal(1974, 4, 14), isNot(animal(1974, 4, 13)));
    // 2019: Lerng Sak on 16 April.
    expect(sak(2019, 4, 15), sak(2019, 4, 13));
    expect(sak(2019, 4, 16), isNot(sak(2019, 4, 15)));
  });

  test('dates before 1900 are rejected', () {
    expect(() => KhmerLunarDate.of(DateTime(1899, 12, 31)), throwsRangeError);
  });
}
