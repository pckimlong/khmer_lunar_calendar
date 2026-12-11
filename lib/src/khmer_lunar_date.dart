import 'khmer_format.dart';
import 'lunar_engine.dart';
import 'names.dart';

/// The Khmer lunar date of one Gregorian day.
///
/// Only the year, month and day of the Gregorian date count: the time and
/// time zone are ignored. To get "today in Cambodia" whatever the device's
/// zone, use `KhmerCalendar.today()`.
final class KhmerLunarDate {
  /// Creates a lunar date from its parts. Prefer [KhmerLunarDate.of].
  const KhmerLunarDate({
    required this.date,
    required this.day,
    required this.phase,
    required this.month,
    required this.daysInMonth,
    required this.buddhistEra,
    required this.animal,
    required this.sak,
  });

  /// The lunar date of [date]'s calendar day.
  ///
  /// Throws a [RangeError] before 1900. Dates after 2100 are calculated by
  /// stepping on from 2100 and are not covered by the reference tests.
  factory KhmerLunarDate.of(DateTime date) => fromRaw(LunarCursor.at(date).current);

  /// Builds a [KhmerLunarDate] from the engine's raw values.
  static KhmerLunarDate fromRaw(RawLunarDay raw) {
    final decoded = decodeDayNumber(raw.dayNumber);
    return KhmerLunarDate(
      date: raw.date,
      day: decoded.day,
      phase: decoded.phase,
      month: decoded.month,
      daysInMonth: daysInLunarMonth(decoded.month, raw.date.year),
      buddhistEra: raw.buddhistEra,
      animal: animalOf(raw.date),
      sak: sakOf(raw.date),
    );
  }

  /// The Gregorian day, as a UTC midnight [DateTime].
  final DateTime date;

  /// Day within the [phase], 1 to 15 (14 on the last day of a 29-day month).
  final int day;

  /// Waxing (កើត) or waning (រោច).
  final LunarPhase phase;

  /// The lunar month.
  final KhmerLunarMonth month;

  /// 29 or 30.
  final int daysInMonth;

  /// Buddhist Era year (ពុទ្ធសករាជ), which changes on 1 រោច ពិសាខ.
  final int buddhistEra;

  /// Zodiac animal of the year, which changes at Moha Songkran.
  final KhmerZodiacAnimal animal;

  /// Sak of the year, which changes on Lerng Sak.
  final KhmerSak sak;

  /// Whether this is a កើត day.
  bool get isWaxing => phase == LunarPhase.waxing;

  /// Whether this is a រោច day.
  bool get isWaning => phase == LunarPhase.waning;

  /// Day of the lunar month, 1 to 30.
  int get dayOfMonth => isWaxing ? day : 15 + day;

  /// 15 កើត, the full moon (ពេញបូណ៌មី).
  bool get isFullMoon => isWaxing && day == 15;

  /// 1 កើត, the first day of the month.
  bool get isFirstDayOfMonth => isWaxing && day == 1;

  /// Last day of the month (14 or 15 រោច), the new moon (ថ្ងៃខែដាច់).
  bool get isLastDayOfMonth => dayOfMonth == daysInMonth;

  /// A sila (ថ្ងៃសីល) day: 8 កើត, 15 កើត, 8 រោច and the last day of the
  /// month.
  bool get isSilaDay => day == 8 || isFullMoon || isLastDayOfMonth;

  /// e.g. `២កើត`.
  String get dayText => '${KhmerFormat.digits(day)}${phase.khmer}';

  /// e.g. `២កើត ខែមិគសិរ`.
  String get dayMonthText => '$dayText ខែ${month.khmer}';

  /// e.g. `ឆ្នាំមមី អដ្ឋស័ក ពុទ្ធសករាជ ២៥៧០`.
  String get yearText =>
      'ឆ្នាំ${animal.khmer} ${sak.khmer} ពុទ្ធសករាជ ${KhmerFormat.digits(buddhistEra)}';

  /// The full traditional form, e.g.
  /// `ថ្ងៃសុក្រ ២កើត ខែមិគសិរ ឆ្នាំមមី អដ្ឋស័ក ពុទ្ធសករាជ ២៥៧០`.
  String toKhmerString() => 'ថ្ងៃ${KhmerFormat.weekday(date)} $dayMonthText $yearText';

  @override
  bool operator ==(Object other) =>
      other is KhmerLunarDate &&
      other.date == date &&
      other.day == day &&
      other.phase == phase &&
      other.month == month &&
      other.daysInMonth == daysInMonth &&
      other.buddhistEra == buddhistEra &&
      other.animal == animal &&
      other.sak == sak;

  @override
  int get hashCode => Object.hash(date, day, phase, month, daysInMonth, buddhistEra, animal, sak);

  @override
  String toString() =>
      'KhmerLunarDate(${date.toIso8601String().substring(0, 10)}: '
      '$day ${phase.name} ${month.name}, BE $buddhistEra, ${animal.name}, ${sak.name}'
      '${isSilaDay ? ', sila' : ''})';
}
