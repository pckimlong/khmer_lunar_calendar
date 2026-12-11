import 'dart:math' as math;

/// A place on Earth and its standard UTC offset.
final class SunLocation {
  /// Creates a location. [latitude] is north-positive, [longitude]
  /// east-positive, in degrees.
  const SunLocation({
    required this.latitude,
    required this.longitude,
    this.utcOffset = const Duration(hours: 7),
  });

  /// Phnom Penh, the default. Elsewhere in Cambodia times differ by about
  /// 1–5 minutes.
  static const phnomPenh = SunLocation(latitude: 11.5564, longitude: 104.9282);

  /// Degrees north.
  final double latitude;

  /// Degrees east.
  final double longitude;

  /// Offset of the local clock from UTC.
  final Duration utcOffset;
}

/// Sun event times for one day at one place.
///
/// Every time is the location's wall-clock time stored in a UTC [DateTime],
/// so reading `.hour` and `.minute` gives the local time whatever the
/// device's zone. A time is null when the sun does not reach that altitude
/// that day (polar regions only).
final class SunTimes {
  const SunTimes._({
    required this.date,
    required this.dawn,
    required this.sunrise,
    required this.solarNoon,
    required this.sunset,
    required this.dusk,
  });

  /// Calculates the times for [date]'s calendar day at [location].
  ///
  /// [dawnAltitude] is the sun's altitude, in degrees, that marks dawn
  /// (អរុណរះ) and dusk; the default −6° is civil twilight.
  factory SunTimes.of(
    DateTime date, {
    SunLocation location = SunLocation.phnomPenh,
    double dawnAltitude = -6,
  }) {
    final day = DateTime.utc(date.year, date.month, date.day);
    final offsetHours = location.utcOffset.inMinutes / 60;
    final jd0 = _julianDay(day); // 0h UT.

    DateTime? at(double? minutes) =>
        minutes == null ? null : day.add(Duration(milliseconds: (minutes * 60000).round()));

    // Local clock minutes of an event, refined once at the event's own time.
    double? event(double altitude, {required bool rising}) {
      double? minutes = 720;
      for (var i = 0; i < 2 && minutes != null; i++) {
        final sun = _sunAt(jd0 + (minutes - offsetHours * 60) / 1440);
        minutes = _eventMinutes(sun, location, offsetHours, altitude, rising: rising);
      }
      return minutes;
    }

    var noon = 720.0;
    for (var i = 0; i < 2; i++) {
      final sun = _sunAt(jd0 + (noon - offsetHours * 60) / 1440);
      noon = 720 - 4 * location.longitude - sun.equationOfTime + offsetHours * 60;
    }

    return SunTimes._(
      date: day,
      dawn: at(event(dawnAltitude, rising: true)),
      sunrise: at(event(_horizon, rising: true)),
      solarNoon: at(noon)!,
      sunset: at(event(_horizon, rising: false)),
      dusk: at(event(dawnAltitude, rising: false)),
    );
  }

  /// Standard sunrise altitude: refraction plus the sun's radius.
  static const _horizon = -0.833;

  /// The day, as a UTC midnight [DateTime].
  final DateTime date;

  /// Dawn (អរុណរះ): the sun at the dawn altitude, before sunrise.
  final DateTime? dawn;

  /// Sunrise (ថ្ងៃរះ).
  final DateTime? sunrise;

  /// Solar noon (ថ្ងៃត្រង់), when the sun is highest. Monks and lay people
  /// keeping the eight precepts eat only before this.
  final DateTime solarNoon;

  /// Sunset (ថ្ងៃលិច).
  final DateTime? sunset;

  /// Dusk: the sun at the dawn altitude, after sunset.
  final DateTime? dusk;

  /// Time from sunrise to sunset.
  Duration? get dayLength =>
      sunrise == null || sunset == null ? null : sunset!.difference(sunrise!);

  static double _julianDay(DateTime utcMidnight) =>
      utcMidnight.millisecondsSinceEpoch / 86400000 + 2440587.5;

  static ({double declination, double equationOfTime}) _sunAt(double jd) {
    final t = (jd - 2451545) / 36525;
    final meanLong = (280.46646 + t * (36000.76983 + t * 0.0003032)) % 360;
    final meanAnomaly = 357.52911 + t * (35999.05029 - 0.0001537 * t);
    final eccentricity = 0.016708634 - t * (0.000042037 + 0.0000001267 * t);
    final m = _rad(meanAnomaly);
    final center =
        math.sin(m) * (1.914602 - t * (0.004817 + 0.000014 * t)) +
        math.sin(2 * m) * (0.019993 - 0.000101 * t) +
        math.sin(3 * m) * 0.000289;
    final omega = _rad(125.04 - 1934.136 * t);
    final apparentLong = meanLong + center - 0.00569 - 0.00478 * math.sin(omega);
    final meanObliquity =
        23 + (26 + (21.448 - t * (46.815 + t * (0.00059 - t * 0.001813))) / 60) / 60;
    final obliquity = _rad(meanObliquity + 0.00256 * math.cos(omega));
    final declination = math.asin(math.sin(obliquity) * math.sin(_rad(apparentLong)));

    final y = math.pow(math.tan(obliquity / 2), 2).toDouble();
    final l0 = _rad(meanLong);
    final eot =
        y * math.sin(2 * l0) -
        2 * eccentricity * math.sin(m) +
        4 * eccentricity * y * math.sin(m) * math.cos(2 * l0) -
        0.5 * y * y * math.sin(4 * l0) -
        1.25 * eccentricity * eccentricity * math.sin(2 * m);
    return (declination: declination, equationOfTime: 4 * _deg(eot));
  }

  static double? _eventMinutes(
    ({double declination, double equationOfTime}) sun,
    SunLocation location,
    double offsetHours,
    double altitude, {
    required bool rising,
  }) {
    final lat = _rad(location.latitude);
    final cosHourAngle =
        (math.sin(_rad(altitude)) - math.sin(lat) * math.sin(sun.declination)) /
        (math.cos(lat) * math.cos(sun.declination));
    if (cosHourAngle < -1 || cosHourAngle > 1) return null;
    final hourAngle = _deg(math.acos(cosHourAngle));
    final noon = 720 - 4 * location.longitude - sun.equationOfTime + offsetHours * 60;
    return rising ? noon - 4 * hourAngle : noon + 4 * hourAngle;
  }

  static double _rad(double deg) => deg * math.pi / 180;
  static double _deg(double rad) => rad * 180 / math.pi;
}
