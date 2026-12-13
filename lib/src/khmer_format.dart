const _khmerDigits = '០១២៣៤៥៦៧៨៩';

/// Khmer text helpers: numerals, weekday and Gregorian month names.
abstract final class KhmerFormat {
  /// Replaces every ASCII digit in [value]'s string form with its Khmer
  /// numeral, e.g. `2570` → `២៥៧០`, `'6:10'` → `'៦:១០'`.
  static String digits(Object value) {
    final text = value.toString();
    final out = StringBuffer();
    for (final unit in text.codeUnits) {
      out.write(
        unit >= 0x30 && unit <= 0x39 ? _khmerDigits[unit - 0x30] : String.fromCharCode(unit),
      );
    }
    return out.toString();
  }

  /// Khmer weekday names indexed by [DateTime.weekday] - 1 (Monday first).
  static const weekdays = ['ចន្ទ', 'អង្គារ', 'ពុធ', 'ព្រហស្បតិ៍', 'សុក្រ', 'សៅរ៍', 'អាទិត្យ'];

  /// Short weekday labels for calendar headers, Monday first.
  static const weekdaysShort = ['ច', 'អ', 'ពុ', 'ព្រ', 'សុ', 'ស', 'អា'];

  /// Khmer Gregorian month names indexed by [DateTime.month] - 1.
  static const months = [
    'មករា',
    'កុម្ភៈ',
    'មីនា',
    'មេសា',
    'ឧសភា',
    'មិថុនា',
    'កក្កដា',
    'សីហា',
    'កញ្ញា',
    'តុលា',
    'វិច្ឆិកា',
    'ធ្នូ',
  ];

  /// Khmer name of [date]'s weekday.
  static String weekday(DateTime date) => weekdays[date.weekday - 1];

  /// Khmer name of [date]'s Gregorian month.
  static String month(DateTime date) => months[date.month - 1];

  /// [time] as `H:mm` in Khmer numerals, e.g. `៦:១០`, rounded to the
  /// nearest minute (6:09:40 shows as `៦:១០`).
  static String time(DateTime time) {
    final t = roundToMinute(time);
    return digits('${t.hour}:${t.minute.toString().padLeft(2, '0')}');
  }

  /// [time] rounded to the nearest minute, with seconds and smaller units
  /// set to zero. Use it before formatting sun times with your own
  /// formatter, so they match printed Khmer calendars.
  static DateTime roundToMinute(DateTime time) {
    final whole = time.subtract(
      Duration(
        seconds: time.second,
        milliseconds: time.millisecond,
        microseconds: time.microsecond,
      ),
    );
    return time.second >= 30 ? whole.add(const Duration(minutes: 1)) : whole;
  }

  /// Gregorian date in Khmer, e.g. `ថ្ងៃទី ១១ ខែធ្នូ ឆ្នាំ ២០២៦`.
  static String gregorianDate(DateTime date) =>
      'ថ្ងៃទី ${digits(date.day)} ខែ${month(date)} ឆ្នាំ ${digits(date.year)}';
}
