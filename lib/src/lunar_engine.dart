// The lunar-date calculation.
//
// A Khmer year is laid out as 415 numbered lunar days over 14 month slots
// (both the normal អាសាឍ and the two leap-month អាសាឍ months have a slot).
// The lunar-day number of 1 January is tabled for 1900–2100; every other day
// is found by stepping forward from 1 January and skipping:
//  - day 207 (ជេស្ឋ 15 រោច) unless the year has a leap day,
//  - the អាសាឍ slot in a leap-month year,
//  - the two leap-month slots in a normal year.
//
// This is the algorithm of the original `KHCalendar` (Napoleon Horoscope),
// rewritten without the string codes. `test/legacy_equivalence_test.dart`
// checks it against that implementation for every day from 1900 to 2150, so
// keep any change here behaviour-preserving unless that test is updated on
// purpose.

import 'khmer_new_year.dart';
import 'names.dart';

/// First year with a tabled 1 January lunar day.
const firstSupportedYear = 1900;

/// Last tabled year; later dates are walked forward from it.
const lastAnchorYear = 2100;

/// Lunar-day number (1–415) of 1 January, for 1900 to 2100.
const _jan1Anchors = <int>[
  30, 41, 22, 32, 43, 25, 36, 46, 27, 39, 20, 31, 41, 23, 34, 45, 26, 38, 48, 29, 40, 22, 33, 43, //
  24, 36, 47, 28, 38, 20, 31, 42, 23, 34, 45, 26, 37, 49, 30, 40, 21, 33, 44, 25, 35, 47, 28, 39,
  20, 31, 42, 23, 34, 46, 27, 37, 48, 30, 41, 22, 32, 44, 25, 36, 46, 28, 39, 20, 31, 42, 23, 34,
  45, 27, 37, 48, 29, 41, 22, 32, 43, 25, 36, 47, 28, 39, 20, 31, 42, 24, 34, 45, 26, 38, 19, 29,
  40, 22, 33, 44, 25, 36, 47, 28, 39, 21, 31, 42, 23, 35, 45, 26, 37, 19, 30, 41, 22, 33, 44, 25,
  36, 47, 28, 39, 20, 32, 42, 23, 34, 46, 27, 37, 18, 30, 41, 22, 32, 44, 25, 36, 47, 29, 39, 20,
  31, 43, 24, 34, 45, 27, 38, 19, 29, 41, 22, 33, 44, 26, 36, 47, 28, 40, 21, 31, 42, 24, 35, 45,
  26, 38, 19, 30, 40, 22, 33, 44, 25, 36, 47, 28, 39, 21, 32, 42, 23, 35, 46, 27, 37, 19, 30, 41,
  22, 33, 44, 25, 36, 48, 29, 39, 20,
];

/// First lunar-day number of each month slot, in [KhmerLunarMonth] order,
/// plus the end marker 416.
const _slotStarts = [1, 30, 60, 89, 119, 148, 178, 208, 238, 268, 298, 327, 357, 386, 416];

/// Lunar day on which the Buddhist Era increases: 1 រោច ពិសាខ.
const _buddhistEraChangeDay = 163;

/// The skippable day 207 (15 រោច ជេស្ឋ), kept only in a leap-day year.
const _leapDay = 207;

enum _Leap { none, month, day }

final _leapCache = <int, _Leap>{};

/// Leap type the calendar applies in Buddhist Era year [be].
///
/// When the astronomical rules give both a leap month and a leap day in one
/// year, the leap month is kept and the leap day moves to the next year.
_Leap _calendarLeap(int be) => _leapCache[be] ??= () {
  final leap = _boditheyLeap(be);
  if (leap.month && leap.day) return _Leap.month;
  final previous = _boditheyLeap(be - 1);
  if (previous.month && previous.day) return _Leap.day;
  if (leap.month) return _Leap.month;
  if (leap.day) return _Leap.day;
  return _Leap.none;
}();

/// Astronomical leap month (អធិកមាស) and leap day (អធិកវារ) for [be],
/// from aharkun, avoman and bodithey.
({bool month, bool day}) _boditheyLeap(int be) {
  final kromthupul = 800 - (be * 292207 + 499) % 800;
  final isSolarLeap = kromthupul <= 207;

  final aharkun = (be * 292207 + 499) ~/ 800 + 4;
  final avoman = (aharkun * 11 + 25) % 692;
  final aharkunNext = ((be + 1) * 292207 + 499) ~/ 800 + 4;
  final avomanNext = (aharkunNext * 11 + 25) % 692;
  // Kept as in the source: this "previous year" value is computed from the
  // next year. Fixing it would change published dates, so it stays until a
  // reference calendar proves otherwise.
  final avomanPrevious = avomanNext;

  var leapDay = false;
  if (isSolarLeap && avoman < 127) {
    leapDay = true;
  } else {
    if (avoman < 138) leapDay = true;
    if (avoman == 137 && avomanNext == 0) leapDay = false;
    if (avomanPrevious == 138 && avoman == 0) leapDay = true;
  }

  final bodithey = ((aharkun * 11 + 25) ~/ 692 + aharkun + 29) % 30;
  final boditheyNext = ((aharkunNext * 11 + 25) ~/ 692 + aharkunNext + 29) % 30;
  var leapMonth = bodithey < 6 || bodithey > 24;
  if (bodithey == 24 && boditheyNext == 6) leapMonth = true;
  if (bodithey == 25 && boditheyNext == 5) leapMonth = false;

  return (month: leapMonth, day: leapDay);
}

/// The raw fields of one lunar day, before naming.
typedef RawLunarDay = ({DateTime date, int dayNumber, int buddhistEra});

/// Walks lunar days forward, one Gregorian day at a time.
final class LunarCursor {
  LunarCursor._(this.date, this._number, this._be);

  /// A cursor on 1 January of [year], or of [lastAnchorYear] for later
  /// years.
  factory LunarCursor.atJan1(int year) {
    if (year < firstSupportedYear) {
      throw RangeError.range(year, firstSupportedYear, null, 'year');
    }
    final anchor = year > lastAnchorYear ? lastAnchorYear : year;
    return LunarCursor._(
      DateTime.utc(anchor),
      _jan1Anchors[anchor - firstSupportedYear],
      anchor + 543,
    );
  }

  /// A cursor on [date]'s calendar day.
  factory LunarCursor.at(DateTime date) {
    final target = DateTime.utc(date.year, date.month, date.day);
    final cursor = LunarCursor.atJan1(date.year);
    while (cursor.date.isBefore(target)) {
      cursor._step();
    }
    return cursor;
  }

  /// The Gregorian day (UTC midnight) the cursor is on.
  DateTime date;
  int _number;
  int _be;

  /// The day under the cursor.
  RawLunarDay get current => (date: date, dayNumber: _number, buddhistEra: _be);

  /// Moves to the next Gregorian day. Re-anchors on 1 January while the
  /// year is tabled, as a direct lookup of that day would.
  void next() {
    final tomorrow = DateTime.utc(date.year, date.month, date.day + 1);
    if (tomorrow.month == 1 && tomorrow.day == 1 && tomorrow.year <= lastAnchorYear) {
      final fresh = LunarCursor.atJan1(tomorrow.year);
      date = fresh.date;
      _number = fresh._number;
      _be = fresh._be;
    } else {
      _step();
    }
  }

  void _step() {
    // The leap type is that of the day being left.
    final leap = _calendarLeap(date.year + 544);
    var n = _number + 1;
    if (n == _leapDay && leap != _Leap.day) n = _leapDay + 1;
    if (n == _slotStarts[KhmerLunarMonth.asadh.index] && leap == _Leap.month) {
      n = _slotStarts[KhmerLunarMonth.pathamasadh.index];
    }
    if (n == _slotStarts[KhmerLunarMonth.pathamasadh.index] && leap != _Leap.month) {
      n = _slotStarts[KhmerLunarMonth.srap.index];
    }
    if (n == _slotStarts.last) n = 1;
    if (n == _buddhistEraChangeDay) _be++;
    _number = n;
    date = DateTime.utc(date.year, date.month, date.day + 1);
  }
}

/// Month, phase and day of lunar-day number [n] (1–415).
({KhmerLunarMonth month, LunarPhase phase, int day, int offset}) decodeDayNumber(int n) {
  var slot = 0;
  while (n >= _slotStarts[slot + 1]) {
    slot++;
  }
  final offset = n - _slotStarts[slot];
  return offset < 15
      ? (
          month: KhmerLunarMonth.values[slot],
          phase: LunarPhase.waxing,
          day: offset + 1,
          offset: offset,
        )
      : (
          month: KhmerLunarMonth.values[slot],
          phase: LunarPhase.waning,
          day: offset - 14,
          offset: offset,
        );
}

/// Days in [month] for a lunar month that falls in Gregorian [year].
int daysInLunarMonth(KhmerLunarMonth month, int year) {
  if (month == KhmerLunarMonth.jesth) {
    return _calendarLeap(year + 544) == _Leap.day ? 30 : 29;
  }
  return _slotStarts[month.index + 1] - _slotStarts[month.index];
}

/// Zodiac animal of [date]; it changes at Moha Songkran.
KhmerZodiacAnimal animalOf(DateTime date) {
  final number = KhmerNewYear.hasStarted(date) ? (date.year + 8) % 12 : (date.year + 7) % 12;
  return KhmerZodiacAnimal.values[number];
}

/// Sak of [date]; it changes on Lerng Sak.
KhmerSak sakOf(DateTime date) {
  final day = DateTime.utc(date.year, date.month, date.day);
  final number = day.isBefore(KhmerNewYear.of(date.year).lerngSak)
      ? date.year % 10
      : (date.year + 1) % 10;
  return KhmerSak.values[number];
}
