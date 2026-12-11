# khmer_lunar_calendar

[![pub package](https://img.shields.io/pub/v/khmer_lunar_calendar.svg)](https://pub.dev/packages/khmer_lunar_calendar)
[![PR Checks](https://github.com/pckimlong/khmer_lunar_calendar/actions/workflows/pr_check.yml/badge.svg)](https://github.com/pckimlong/khmer_lunar_calendar/actions/workflows/pr_check.yml)

Khmer lunar calendar (ប្រតិទិនចន្ទគតិ) in pure Dart, with no dependencies. Works in Flutter apps, servers and CLIs.

- Lunar date: day, កើត/រោច, month (including leap months បឋមសាឍ/ទុតិយសាឍ), ពុទ្ធសករាជ
- Sila days (ថ្ងៃសីល): 8 កើត, 15 កើត, 8 រោច and the last day of the month
- Zodiac animal (changes at Moha Songkran) and sak (changes on Lerng Sak)
- Khmer New Year moment
- Dawn (អរុណរះ), sunrise, solar noon (ថ្ងៃត្រង់), sunset for Phnom Penh or any location
- Khmer numerals, weekday and month names

## Usage

```dart
import 'package:khmer_lunar_calendar/khmer_lunar_calendar.dart';

final today = KhmerCalendar.today(); // Cambodian date, whatever the device zone
today.toKhmerString(); // ថ្ងៃសុក្រ ២កើត ខែមិគសិរ ឆ្នាំមមី អដ្ឋស័ក ពុទ្ធសករាជ ២៥៧០
today.isSilaDay;       // false

KhmerCalendar.nextSilaDay(today.date);      // 8 កើត មិគសិរ (17 Dec 2026)
KhmerCalendar.daysUntilSilaDay(today.date); // 6
KhmerCalendar.month(2026, 12);              // 31 KhmerLunarDate, one walk

final sun = SunTimes.of(today.date);        // Phnom Penh by default
KhmerFormat.time(sun.sunrise!);             // ៦:០៩
```

### Dates and time zones

Lookups use only the year, month and day of the `DateTime` you pass. Use
`KhmerCalendar.today()` / `cambodiaNow()` for "now in Cambodia". `SunTimes` and
`KhmerNewYear` return the location's wall-clock time stored in UTC `DateTime`s,
so `.hour` and `.minute` read correctly on any device.

### Range

Supported from 1 January 1900. 1900–2100 uses a table of 1 January lunar days;
later dates step on from 2100.

### Accuracy

- Lunar dates are identical, day by day from 1900 to 2150, to the
  implementation used in production by the Napoleon Horoscope app
  (`test/legacy_equivalence_test.dart`), and match 5000-years.org for December 2026.
- Khmer New Year matches momentkh's data for 1800–2300, with two of its known
  mistakes fixed.
- Sun times use NOAA's solar equations: within a minute of published tables.
  Dawn defaults to civil twilight (sun 6° below the horizon); pass
  `dawnAltitude` to change it.

### Performance

Every lookup is plain integer arithmetic with no I/O. A single date takes
3–17 µs, a month grid about 25 µs and a whole year about 90 µs
(`dart run tool/benchmark.dart`).

## Development

```sh
dart test
dart run tool/benchmark.dart
```

### Releasing

1. Bump `version:` in `pubspec.yaml` and add a matching `## <version>` section
   to `CHANGELOG.md`.
2. Merge to `main`. `release.yml` checks, tests, tags `v<version>` and creates a
   GitHub release, then starts `publish.yml` on the tag, which publishes to
   pub.dev. No secrets are needed.

`lib/` changes merged without a version bump fail the release workflow.
