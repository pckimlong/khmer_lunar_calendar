/// Waxing (កើត) or waning (រោច) half of a lunar month.
enum LunarPhase {
  /// កើត, from new moon to full moon.
  waxing('កើត'),

  /// រោច, from full moon to new moon.
  waning('រោច');

  const LunarPhase(this.khmer);

  /// Khmer name.
  final String khmer;
}

/// The Khmer lunar months, in calendar order.
///
/// A normal year has 12 months and uses [asadh]. A leap-month year
/// (អធិកមាស) has 13: it skips [asadh] and has [pathamasadh] then
/// [tutiyasadh] instead.
enum KhmerLunarMonth {
  /// មិគសិរ, the first month (29 days).
  migasir('មិគសិរ'),

  /// បុស្ស (30 days).
  boss('បុស្ស'),

  /// មាឃ (29 days).
  meak('មាឃ'),

  /// ផល្គុន (30 days).
  phalkun('ផល្គុន'),

  /// ចេត្រ (29 days).
  chet('ចេត្រ'),

  /// ពិសាខ (30 days). The Buddhist Era changes on 1 រោច of this month.
  pisak('ពិសាខ'),

  /// ជេស្ឋ (29 days, or 30 in a leap-day year).
  jesth('ជេស្ឋ'),

  /// អាសាឍ (30 days), only in a year without a leap month.
  asadh('អាសាឍ'),

  /// បឋមាសាឍ, first អាសាឍ of a leap-month year (30 days).
  pathamasadh('បឋមសាឍ'),

  /// ទុតិយាសាឍ, second អាសាឍ of a leap-month year (30 days).
  tutiyasadh('ទុតិយសាឍ'),

  /// ស្រាពណ៍ (29 days).
  srap('ស្រាពណ៌'),

  /// ភទ្របទ (30 days).
  phatrabot('ភទ្របទ'),

  /// អស្សុជ (29 days).
  assoch('អស្សុជ'),

  /// កត្តិក (30 days).
  kadeuk('កត្តិក');

  const KhmerLunarMonth(this.khmer);

  /// Khmer name.
  final String khmer;

  /// Whether this month only exists in a leap-month year.
  bool get isLeapMonth => this == pathamasadh || this == tutiyasadh;
}

/// The twelve zodiac animals, starting with the rat (ជូត).
enum KhmerZodiacAnimal {
  /// ជូត.
  rat('ជូត'),

  /// ឆ្លូវ.
  ox('ឆ្លូវ'),

  /// ខាល.
  tiger('ខាល'),

  /// ថោះ.
  rabbit('ថោះ'),

  /// រោង.
  dragon('រោង'),

  /// ម្សាញ់.
  snake('ម្សាញ់'),

  /// មមី.
  horse('មមី'),

  /// មមែ.
  goat('មមែ'),

  /// វក.
  monkey('វក'),

  /// រកា.
  rooster('រកា'),

  /// ច.
  dog('ច'),

  /// កុរ.
  pig('កុរ');

  const KhmerZodiacAnimal(this.khmer);

  /// Khmer name.
  final String khmer;
}

/// The ten-year sak (ស័ក) cycle.
enum KhmerSak {
  /// ឯកស័ក.
  ek('ឯកស័ក'),

  /// ទោស័ក.
  to('ទោស័ក'),

  /// ត្រីស័ក.
  trei('ត្រីស័ក'),

  /// ចត្វាស័ក.
  chattva('ចត្វាស័ក'),

  /// បញ្ចស័ក.
  pancha('បញ្ចស័ក'),

  /// ឆស័ក.
  chha('ឆស័ក'),

  /// សប្តស័ក.
  sapta('សប្តស័ក'),

  /// អដ្ឋស័ក.
  attha('អដ្ឋស័ក'),

  /// នព្វស័ក.
  nappa('នព្វស័ក'),

  /// សំរឹទ្ធិស័ក.
  samrith('សំរឹទ្ធិស័ក');

  const KhmerSak(this.khmer);

  /// Khmer name.
  final String khmer;
}
