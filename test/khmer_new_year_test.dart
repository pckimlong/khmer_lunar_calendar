import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:khmer_lunar_calendar/khmer_lunar_calendar.dart';

void main() {
  // momentkh's published New Year moments, 1800 to 2300, Cambodian time.
  final reference =
      (jsonDecode(File('test/fixtures/momentkh_new_year.json').readAsStringSync())
              as Map<String, dynamic>)
          .map(
            (year, iso) =>
                MapEntry(int.parse(year), DateTime.parse('${(iso as String).substring(0, 16)}Z')),
          );

  /// momentkh's moment with its two known mistakes corrected.
  DateTime expected(int year, DateTime published) {
    // Dated a day late; 2012 was announced for 13 April at 19:11.
    if (year == 1897 || year == 2012) {
      return published.subtract(const Duration(days: 1));
    }
    // 00:00 only comes from 0 libda, which is the end of the day momentkh
    // names, so the moment is really the next midnight.
    if (published.hour == 0 && published.minute == 0) {
      return published.add(const Duration(days: 1));
    }
    return published;
  }

  test('matches the reference New Year moments from 1800 to 2300', () {
    expect(reference, hasLength(501));
    for (final MapEntry(key: year, value: published) in reference.entries) {
      expect(KhmerNewYear.of(year).moment, expected(year, published), reason: '$year');
    }
  });

  test('each new year comes a solar year after the last', () {
    for (var year = 1800; year < 2300; year++) {
      final gap = KhmerNewYear.of(year + 1).moment.difference(KhmerNewYear.of(year).moment);
      final days = gap.inMinutes / (24 * 60);
      expect(days, inInclusiveRange(365.0, 365.5), reason: '$year');
    }
  });

  test('Lerng Sak ends a three or four day festival', () {
    for (var year = 1800; year <= 2300; year++) {
      final ny = KhmerNewYear.of(year);
      expect(ny.lerngSak.difference(ny.day).inDays, anyOf(2, 3), reason: '$year');
    }
  });

  test('known years', () {
    expect(KhmerNewYear.of(2012).moment, DateTime.utc(2012, 4, 13, 19, 11));
    expect(KhmerNewYear.of(2012).lerngSak, DateTime.utc(2012, 4, 15));
    expect(KhmerNewYear.of(1974).moment, DateTime.utc(1974, 4, 14));
    expect(KhmerNewYear.of(2019).moment, DateTime.utc(2019, 4, 14, 15, 12));
    expect(KhmerNewYear.of(2019).lerngSak, DateTime.utc(2019, 4, 16));
    expect(KhmerNewYear.of(2024).moment, DateTime.utc(2024, 4, 13, 22, 17));
    expect(KhmerNewYear.of(2026).moment, DateTime.utc(2026, 4, 14, 10, 48));
  });
}
