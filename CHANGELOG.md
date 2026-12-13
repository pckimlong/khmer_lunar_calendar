## 0.1.1

- `KhmerFormat.time` now rounds to the nearest minute instead of cutting off the seconds, so sunrise at 6:09:40 shows as `៦:១០`, as printed Khmer calendars show it.
- New `KhmerFormat.roundToMinute` for apps that format sun times with their own formatter.

## 0.1.0

- First release, extracted from the Napoleon Horoscope app.
- `KhmerLunarDate`: lunar day, phase, month, Buddhist Era, zodiac animal, sak, sila days.
- `KhmerCalendar`: today in Cambodia, ranges, month grids, next sila day.
- `KhmerNewYear`: Moha Songkran moment and Lerng Sak.
- `SunTimes`: dawn, sunrise, solar noon, sunset and dusk (Phnom Penh by default).
- `KhmerFormat`: Khmer numerals, weekday and month names.
