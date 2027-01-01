import 'dart:math' as math;

enum AsrMadhhab { malikiShafiiHanbali, hanafi }

class CalculationMethod {
  final String id;
  final String nameAr;
  final double fajrAngle;
  final double? ishaAngle;
  final int? ishaMinutesAfterMaghrib;
  final double fajrOffsetMin;
  final double sunriseOffsetMin;
  final double dhuhrOffsetMin;
  final double asrOffsetMin;
  final double maghribOffsetMin;
  final double ishaOffsetMin;

  const CalculationMethod({
    required this.id,
    required this.nameAr,
    required this.fajrAngle,
    this.ishaAngle,
    this.ishaMinutesAfterMaghrib,
    this.fajrOffsetMin = 0,
    this.sunriseOffsetMin = 0,
    this.dhuhrOffsetMin = 0,
    this.asrOffsetMin = 0,
    this.maghribOffsetMin = 0,
    this.ishaOffsetMin = 0,
  });

  static const libyaAwqaf = CalculationMethod(
    id: 'libya_awqaf',
    nameAr: 'الهيئة العامة للأوقاف الليبية (المساحة المصرية 19.5°/17.5°)',
    fajrAngle: 19.5,
    ishaAngle: 17.5,
    fajrOffsetMin: 4.5,
    sunriseOffsetMin: -1.0,
    dhuhrOffsetMin: 3.0,
    maghribOffsetMin: 3.5,
    ishaOffsetMin: 4.0,
  );

  static const egyptRaw = CalculationMethod(
    id: 'egypt_raw',
    nameAr: 'الهيئة المصرية العامة للمساحة (خام)',
    fajrAngle: 19.5,
    ishaAngle: 17.5,
  );

  static const mwl = CalculationMethod(
    id: 'mwl',
    nameAr: 'رابطة العالم الإسلامي',
    fajrAngle: 18.0,
    ishaAngle: 17.0,
  );

  static const ummAlQura = CalculationMethod(
    id: 'umm_al_qura',
    nameAr: 'أم القرى',
    fajrAngle: 18.5,
    ishaMinutesAfterMaghrib: 90,
  );

  static const morocco = CalculationMethod(
    id: 'morocco',
    nameAr: 'المغرب',
    fajrAngle: 19.0,
    ishaAngle: 17.0,
  );

  static const tunisia = CalculationMethod(
    id: 'tunisia',
    nameAr: 'تونس',
    fajrAngle: 18.0,
    ishaAngle: 18.0,
  );

  static const algeria = CalculationMethod(
    id: 'algeria',
    nameAr: 'الجزائر',
    fajrAngle: 18.0,
    ishaAngle: 17.0,
  );

  static const gulf = CalculationMethod(
    id: 'gulf',
    nameAr: 'الخليج',
    fajrAngle: 19.5,
    ishaMinutesAfterMaghrib: 90,
  );

  static const kuwait = CalculationMethod(
    id: 'kuwait',
    nameAr: 'الكويت',
    fajrAngle: 18.0,
    ishaAngle: 17.5,
  );

  static const qatar = CalculationMethod(
    id: 'qatar',
    nameAr: 'قطر',
    fajrAngle: 18.0,
    ishaMinutesAfterMaghrib: 90,
  );

  static const uae = CalculationMethod(
    id: 'uae',
    nameAr: 'الإمارات / دبي',
    fajrAngle: 18.2,
    ishaAngle: 18.2,
  );

  static const jordan = CalculationMethod(
    id: 'jordan',
    nameAr: 'الأردن',
    fajrAngle: 18.2,
    ishaAngle: 18.0,
  );

  static const diyanet = CalculationMethod(
    id: 'diyanet',
    nameAr: 'تركيا (ديانت)',
    fajrAngle: 18.0,
    ishaAngle: 17.0,
  );

  static const karachi = CalculationMethod(
    id: 'karachi',
    nameAr: 'كراتشي',
    fajrAngle: 18.0,
    ishaAngle: 18.0,
  );

  static const isna = CalculationMethod(
    id: 'isna',
    nameAr: 'ISNA أمريكا الشمالية',
    fajrAngle: 15.0,
    ishaAngle: 15.0,
  );

  static const List<CalculationMethod> all = [
    libyaAwqaf,
    egyptRaw,
    mwl,
    ummAlQura,
    morocco,
    tunisia,
    algeria,
    gulf,
    kuwait,
    qatar,
    uae,
    jordan,
    diyanet,
    karachi,
    isna,
  ];
}

class SolarPosition {
  final double altitudeDeg;
  final double azimuthDeg; // 0 = North, 90 = East, 180 = South, 270 = West
  final double declinationDeg;
  final double equationOfTimeMin;
  final double earthSunDistanceAU;
  final double localSiderealTimeDeg;

  const SolarPosition({
    required this.altitudeDeg,
    required this.azimuthDeg,
    required this.declinationDeg,
    required this.equationOfTimeMin,
    required this.earthSunDistanceAU,
    required this.localSiderealTimeDeg,
  });

  double shadowLengthRatio() {
    if (altitudeDeg <= 0.1) return double.infinity;
    return 1.0 / math.tan(altitudeDeg * math.pi / 180.0);
  }
}

class PrayerSchedule {
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime ishraq; // True solar altitude +4.5 deg (قيد رمح)
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final DateTime nightFirstThird;
  final DateTime nightMidnight;
  final DateTime nightLastThird;
  final double dipCorrectionDeg;

  const PrayerSchedule({
    required this.fajr,
    required this.sunrise,
    required this.ishraq,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.nightFirstThird,
    required this.nightMidnight,
    required this.nightLastThird,
    required this.dipCorrectionDeg,
  });

  /// Maliki makruh/prohibition status at a given local time.
  String? malikiProhibitionAt(DateTime t) {
    if (!t.isBefore(sunrise) && t.isBefore(ishraq)) {
      return 'وقت نهي (من الشروق حتى ارتفاع الشمس قيد رمح +4.5°)';
    }
    final preDhuhr = dhuhr.subtract(const Duration(minutes: 10));
    if (!t.isBefore(preDhuhr) && t.isBefore(dhuhr)) {
      return 'وقت كراهة/نهي عند الاستواء (قبيل الظهر)';
    }
    final preMaghrib = maghrib.subtract(const Duration(minutes: 18));
    if (!t.isBefore(preMaghrib) && t.isBefore(maghrib)) {
      return 'وقت اصفرار الشمس قبيل الغروب';
    }
    return null;
  }
}

class SolarEngine {
  static double _deg2rad(double d) => d * math.pi / 180.0;
  static double _rad2deg(double r) => r * 180.0 / math.pi;
  static double _norm360(double x) => ((x % 360.0) + 360.0) % 360.0;

  static double julianDay(DateTime utc) {
    int y = utc.year;
    int m = utc.month;
    final dayFrac = utc.day +
        (utc.hour + utc.minute / 60.0 + (utc.second + utc.millisecond / 1000.0) / 3600.0) / 24.0;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (y + 4716)).floor() + (30.6001 * (m + 1)).floor() + dayFrac + b - 1524.5;
  }

  /// Refraction & elevation dip correction (no fake phone ambient temp sensor).
  static double horizonDepressionDeg(double altitudeMeters, {double pressureHpa = 1013.25}) {
    final safeAlt = math.max(0.0, altitudeMeters);
    final dipDeg = 0.0293 * math.sqrt(safeAlt); // ~1.76 arcmin * sqrt(h)
    final refractionDeg = 0.8333 * (pressureHpa / 1013.25);
    return refractionDeg + dipDeg;
  }

  static SolarPosition solarPosition({
    required DateTime utc,
    required double latDeg,
    required double lonDeg,
    double pressureHpa = 1013.25,
  }) {
    final jd = julianDay(utc);
    final n = jd - 2451545.0;
    final t = n / 36525.0;

    final l0 = _norm360(280.46646 + 36000.76983 * t + 0.0003032 * t * t);
    final m = _norm360(357.52911 + 35999.05029 * t - 0.0001537 * t * t);
    final e = 0.016708634 - 0.000042037 * t - 0.0000001267 * t * t;

    final mRad = _deg2rad(m);
    final c = (1.914602 - 0.004817 * t - 0.000014 * t * t) * math.sin(mRad) +
        (0.019993 - 0.000101 * t) * math.sin(2 * mRad) +
        0.000289 * math.sin(3 * mRad);

    final trueLon = l0 + c;
    final trueAnom = m + c;
    final rAU = (1.000001018 * (1 - e * e)) / (1 + e * math.cos(_deg2rad(trueAnom)));

    final omega = 125.04 - 1934.136 * t;
    final lambda = trueLon - 0.00569 - 0.00478 * math.sin(_deg2rad(omega));

    final eps0 = 23.0 + (26.0 + (21.448 - t * (46.815 + t * (0.00059 - t * 0.001813))) / 60.0) / 60.0;
    final eps = eps0 + 0.00256 * math.cos(_deg2rad(omega));

    final sinDec = math.sin(_deg2rad(eps)) * math.sin(_deg2rad(lambda));
    final decRad = math.asin(sinDec.clamp(-1.0, 1.0));
    final decDeg = _rad2deg(decRad);

    final y = math.pow(math.tan(_deg2rad(eps / 2.0)), 2).toDouble();
    final l0Rad = _deg2rad(l0);
    final eotRad = y * math.sin(2 * l0Rad) -
        2 * e * math.sin(mRad) +
        4 * e * y * math.sin(mRad) * math.cos(2 * l0Rad) -
        0.5 * y * y * math.sin(4 * l0Rad) -
        1.25 * e * e * math.sin(2 * mRad);
    final eotMin = _rad2deg(eotRad) * 4.0;

    final gmst = _norm360(280.46061837 + 360.98564736629 * n + 0.000387933 * t * t - t * t * t / 38710000.0);
    final lst = _norm360(gmst + lonDeg);

    final ra = _norm360(_rad2deg(math.atan2(
      math.cos(_deg2rad(eps)) * math.sin(_deg2rad(lambda)),
      math.cos(_deg2rad(lambda)),
    )));
    final haDeg = ((lst - ra + 540.0) % 360.0) - 180.0;
    final haRad = _deg2rad(haDeg);
    final latRad = _deg2rad(latDeg);

    final sinAlt = math.sin(latRad) * math.sin(decRad) +
        math.cos(latRad) * math.cos(decRad) * math.cos(haRad);
    final altTrueDeg = _rad2deg(math.asin(sinAlt.clamp(-1.0, 1.0)));

    // Simple Saemundsson atmospheric refraction scaled by pressure
    double refrDeg = 0.0;
    if (altTrueDeg > -2.0) {
      final h = math.max(altTrueDeg, -1.0);
      refrDeg = (1.02 / math.tan(_deg2rad(h + 10.3 / (h + 5.11)))) / 60.0 * (pressureHpa / 1010.0);
    }

    final cosAz = (math.sin(decRad) - math.sin(latRad) * sinAlt) /
        (math.cos(latRad) * math.cos(math.asin(sinAlt.clamp(-1.0, 1.0))).clamp(1e-6, 1.0));
    double azDeg = _rad2deg(math.acos(cosAz.clamp(-1.0, 1.0)));
    if (math.sin(haRad) > 0) azDeg = 360.0 - azDeg;

    return SolarPosition(
      altitudeDeg: altTrueDeg + refrDeg,
      azimuthDeg: _norm360(azDeg),
      declinationDeg: decDeg,
      equationOfTimeMin: eotMin,
      earthSunDistanceAU: rAU,
      localSiderealTimeDeg: lst,
    );
  }

  static double _hourAngleHours(double latDeg, double decDeg, double targetAltDeg) {
    final latRad = _deg2rad(latDeg);
    final decRad = _deg2rad(decDeg);
    final altRad = _deg2rad(targetAltDeg);
    final cosH = (math.sin(altRad) - math.sin(latRad) * math.sin(decRad)) /
        (math.cos(latRad) * math.cos(decRad));
    if (cosH < -1.0 || cosH > 1.0) return double.nan;
    return _rad2deg(math.acos(cosH)) / 15.0;
  }

  static DateTime _hoursToDate(DateTime dateLocalMidnight, double hours) {
    final totalMs = (hours * 3600.0 * 1000.0).round();
    return dateLocalMidnight.add(Duration(milliseconds: totalMs));
  }

  /// Calculates full daily schedule in the given UTC offset (Libya = +2 year-round).
  static PrayerSchedule calculateSchedule({
    required DateTime dateLocal,
    required double latDeg,
    required double lonDeg,
    double altitudeMeters = 0.0,
    double pressureHpa = 1013.25,
    double utcOffsetHours = 2.0,
    CalculationMethod method = CalculationMethod.libyaAwqaf,
    AsrMadhhab asrMadhhab = AsrMadhhab.malikiShafiiHanbali,
  }) {
    final dayMidnight = DateTime(dateLocal.year, dateLocal.month, dateLocal.day);
    final noonUtc = DateTime.utc(dateLocal.year, dateLocal.month, dateLocal.day, 12);
    final sp = solarPosition(utc: noonUtc, latDeg: latDeg, lonDeg: lonDeg, pressureHpa: pressureHpa);

    final solarNoonHours = 12.0 + utcOffsetHours - lonDeg / 15.0 - sp.equationOfTimeMin / 60.0;
    final dipTotal = horizonDepressionDeg(altitudeMeters, pressureHpa: pressureHpa);

    final haFajr = _hourAngleHours(latDeg, sp.declinationDeg, -method.fajrAngle);
    final haSunrise = _hourAngleHours(latDeg, sp.declinationDeg, -dipTotal);
    final haIshraq = _hourAngleHours(latDeg, sp.declinationDeg, 4.5); // True +4.5° (قيد رمح)

    final shadowFactor = asrMadhhab == AsrMadhhab.hanafi ? 2.0 : 1.0;
    final asrAltDeg = _rad2deg(math.atan(1.0 / (shadowFactor + math.tan(_deg2rad((latDeg - sp.declinationDeg).abs())))));
    final haAsr = _hourAngleHours(latDeg, sp.declinationDeg, asrAltDeg);

    final fajrHours = solarNoonHours - haFajr + method.fajrOffsetMin / 60.0;
    final sunriseHours = solarNoonHours - haSunrise + method.sunriseOffsetMin / 60.0;
    final ishraqHours = solarNoonHours - haIshraq;
    final dhuhrHours = solarNoonHours + method.dhuhrOffsetMin / 60.0;
    final asrHours = solarNoonHours + haAsr + method.asrOffsetMin / 60.0;
    final maghribHours = solarNoonHours + haSunrise + method.maghribOffsetMin / 60.0;

    final double ishaHours;
    if (method.ishaMinutesAfterMaghrib != null) {
      ishaHours = maghribHours + method.ishaMinutesAfterMaghrib! / 60.0 + method.ishaOffsetMin / 60.0;
    } else {
      final haIsha = _hourAngleHours(latDeg, sp.declinationDeg, -(method.ishaAngle ?? 17.5));
      ishaHours = solarNoonHours + haIsha + method.ishaOffsetMin / 60.0;
    }

    // Shar'i night = Maghrib -> next Fajr
    final nextDate = dayMidnight.add(const Duration(days: 1));
    final nextNoonUtc = DateTime.utc(nextDate.year, nextDate.month, nextDate.day, 12);
    final spNext = solarPosition(utc: nextNoonUtc, latDeg: latDeg, lonDeg: lonDeg, pressureHpa: pressureHpa);
    final nextNoonHours = 12.0 + utcOffsetHours - lonDeg / 15.0 - spNext.equationOfTimeMin / 60.0;
    final nextFajrHours = 24.0 + nextNoonHours - _hourAngleHours(latDeg, spNext.declinationDeg, -method.fajrAngle) + method.fajrOffsetMin / 60.0;
    final nightDurationHours = nextFajrHours - maghribHours;

    return PrayerSchedule(
      fajr: _hoursToDate(dayMidnight, fajrHours),
      sunrise: _hoursToDate(dayMidnight, sunriseHours),
      ishraq: _hoursToDate(dayMidnight, ishraqHours),
      dhuhr: _hoursToDate(dayMidnight, dhuhrHours),
      asr: _hoursToDate(dayMidnight, asrHours),
      maghrib: _hoursToDate(dayMidnight, maghribHours),
      isha: _hoursToDate(dayMidnight, ishaHours),
      nightFirstThird: _hoursToDate(dayMidnight, maghribHours + nightDurationHours / 3.0),
      nightMidnight: _hoursToDate(dayMidnight, maghribHours + nightDurationHours / 2.0),
      nightLastThird: _hoursToDate(dayMidnight, maghribHours + 2.0 * nightDurationHours / 3.0),
      dipCorrectionDeg: dipTotal,
    );
  }
}
