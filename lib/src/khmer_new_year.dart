/// Khmer New Year (Moha Songkran) by the Soriyatra Lerng Sak method.
///
/// Ported from momentkh by Thyrith Sor (MIT licence),
/// https://github.com/ThyrithSor/momentkh. Its test data
/// (`test/new-year.json`, 1800 to 2300) is the reference for the tests in
/// `test/khmer_new_year_test.dart`, apart from two
/// momentkh mistakes fixed here (see [_compute] and [_announced]).
library;

/// When the Khmer New Year starts in a Gregorian year.
///
/// All values are Cambodian civil date and time (UTC+7) stored as UTC
/// [DateTime]s, so the device's time zone and daylight saving never move
/// them. Compare them only with other UTC values.
class KhmerNewYear {
  const KhmerNewYear._(this.moment, this.lerngSak);

  /// The Moha Songkran moment, when the animal year changes.
  final DateTime moment;

  /// Lerng Sak, the last day of the festival, when the sak changes.
  final DateTime lerngSak;

  /// Day of the new year itself, without the time.
  DateTime get day => DateTime.utc(moment.year, moment.month, moment.day);

  /// The day of Moha Songkran counted as the first day of the new animal
  /// year for date-only lookups: that day itself when the moment falls
  /// before noon, the next day otherwise.
  DateTime get firstFullDay => moment.hour < 12 ? day : day.add(const Duration(days: 1));

  /// Whether the calendar date of [date] is in the animal year that starts
  /// at this year's Moha Songkran. Only [date]'s year, month and day count.
  ///
  /// The day of Moha Songkran belongs to the year that holds most of it:
  /// the new one when the new year starts before noon, the old one
  /// otherwise.
  static bool hasStarted(DateTime date) {
    final day = DateTime.utc(date.year, date.month, date.day);
    return !day.isBefore(of(date.year).firstFullDay);
  }

  /// The Gregorian year in which [date]'s animal year began.
  static int animalCycleYear(DateTime date) => hasStarted(date) ? date.year : date.year - 1;

  static final _cache = <int, KhmerNewYear>{};

  /// The Khmer New Year that falls in April of [year].
  static KhmerNewYear of(int year) => _cache[year] ??= _compute(year);

  static KhmerNewYear _compute(int year) {
    final js = year - 638; // Chula Sakarat year.
    final sotins = _has366Days(js - 1) ? const [363, 364, 365, 366] : const [362, 363, 364, 365];

    // Lerng Sak is day number aharkun of the Chula Sakarat count; that day
    // sits a fixed number of days before 1 January 1970.
    final lerngSak = DateTime.utc(1970).add(Duration(days: _aharkun(js) - _lerngSakEpochOffset));

    // The new year starts on the first of these days (the last is Lerng
    // Sak) where the true sun stands at 0 angsar of Aries, `libda * 24`
    // minutes before that day ends.
    var moment = lerngSak;
    for (var i = 0; i < sotins.length; i++) {
      final sun = _sunInauguration(js, sotins[i]);
      if (sun.angsar != 0) continue;
      final day = lerngSak.subtract(Duration(days: sotins.length - 1 - i));
      // Not wrapped to 24 hours: 0 libda is midnight at the end of the day,
      // the start of the next one. momentkh wraps it to the start of the
      // same day, a day early (1916, 1974, 2032, 2059...).
      moment = day.add(Duration(minutes: 24 * 60 - sun.libda * 24));
      break;
    }

    final known = _announced[year];
    if (known != null) moment = known;

    return KhmerNewYear._(moment, lerngSak);
  }

  /// Days from Lerng Sak's aharkun count back to 1 January 1970.
  static const _lerngSakEpochOffset = 486421;

  /// Announced moments that differ from the formula by a few minutes, as
  /// kept by momentkh. momentkh dates 1897 and 2012 a day late (2012 was
  /// announced for Friday 13 April at 19:11); the dates here are fixed.
  static final Map<int, DateTime> _announced = {
    1879: DateTime.utc(1879, 4, 12, 11, 36),
    1897: DateTime.utc(1897, 4, 12, 2, 0),
    2011: DateTime.utc(2011, 4, 14, 13, 12),
    2012: DateTime.utc(2012, 4, 13, 19, 11),
    2013: DateTime.utc(2013, 4, 14, 2, 12),
    2014: DateTime.utc(2014, 4, 14, 8, 7),
    2015: DateTime.utc(2015, 4, 14, 14, 2),
    2024: DateTime.utc(2024, 4, 13, 22, 17),
  };

  static int _aharkun(int js) => (js * 292207 + 373) ~/ 800 + 1;

  static int _kromthupul(int js) => 800 - (292207 * js + 373) % 800;

  static bool _has366Days(int js) => _kromthupul(js) <= 207;

  /// Where the true sun stands on day [sotin] of the year, in reasey
  /// (30 angsar), angsar (60 libda) and libda.
  static ({int angsar, int libda}) _sunInauguration(int js, int sotin) {
    final r2 = 800 * sotin + _kromthupul(js - 1);
    final reasey = r2 ~/ 24350;
    final r3 = r2 % 24350;
    final angsar = r3 ~/ 811;
    final libda = (r3 % 811) ~/ 14 - 3;
    final average = 1800 * reasey + 60 * angsar + libda;

    const s1 = 1800 * 2 + 60 * 20;
    var leftOver = average - s1;
    if (average < s1) leftOver += 1800 * 12;
    final kaen = leftOver ~/ 1800;

    // As momentkh has it; for April days kaen is always 9, so the first
    // branch never runs.
    final int rs;
    if (kaen <= 2) {
      rs = kaen;
    } else if (kaen <= 5) {
      rs = 1800 * 6 - leftOver;
    } else if (kaen <= 8) {
      rs = leftOver - 1800 * 6;
    } else {
      rs = 1800 * 11 + 60 * 29 + 60 - leftOver;
    }
    final lastReasey = rs ~/ 1800;
    final lastAngsar = (rs % 1800) ~/ 60;
    final lastLibda = rs % 60;

    final int khan, pouichalip;
    if (lastAngsar >= 15) {
      khan = 2 * lastReasey + 1;
      pouichalip = 60 * (lastAngsar - 15) + lastLibda;
    } else {
      khan = 2 * lastReasey;
      pouichalip = 60 * lastAngsar + lastLibda;
    }

    const chhayaSun = [(35, 0), (32, 35), (27, 67), (22, 94), (13, 116), (5, 129)];
    final (multiplicity, chhaya) = khan <= 5 ? chhayaSun[khan] : (0, 134);
    final phol = pouichalip * multiplicity ~/ 900 + chhaya;
    final inauguration = kaen <= 5 ? average - phol : average + phol;

    return (angsar: (inauguration % 1800) ~/ 60, libda: inauguration % 60);
  }
}
