import 'package:khmer_lunar_calendar/khmer_lunar_calendar.dart';

void main() {
  // Today in Cambodia, whatever the device's time zone.
  final today = KhmerCalendar.today();
  print(today.toKhmerString()); // ថ្ងៃសុក្រ ២កើត ខែមិគសិរ ឆ្នាំមមី អដ្ឋស័ក ពុទ្ធសករាជ ២៥៧០
  print(KhmerFormat.gregorianDate(today.date)); // ថ្ងៃទី ១១ ខែធ្នូ ឆ្នាំ ២០២៦

  // Next sila day.
  final sila = KhmerCalendar.nextSilaDay(today.date);
  print('${sila.dayMonthText} in ${KhmerCalendar.daysUntilSilaDay(today.date)} days');

  // A month grid.
  for (final d in KhmerCalendar.month(2026, 12)) {
    print('${d.date.day}: ${d.dayText}${d.isSilaDay ? ' សីល' : ''}');
  }

  // Sun times in Phnom Penh.
  final sun = SunTimes.of(today.date);
  print(
    'អរុណរះ ${KhmerFormat.time(sun.dawn!)}, ថ្ងៃរះ ${KhmerFormat.time(sun.sunrise!)}, '
    'ថ្ងៃត្រង់ ${KhmerFormat.time(sun.solarNoon)}, ថ្ងៃលិច ${KhmerFormat.time(sun.sunset!)}',
  );
}
