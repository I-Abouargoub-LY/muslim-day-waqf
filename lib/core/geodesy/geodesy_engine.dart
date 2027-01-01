import 'dart:math' as math;

class GeoPoint {
  final double latDeg;
  final double lonDeg;
  final double altitudeM;

  const GeoPoint(this.latDeg, this.lonDeg, {this.altitudeM = 0.0});
}

class GeodesicResult {
  final double distanceMeters;
  final double initialBearingDeg;
  final double finalBearingDeg;

  const GeodesicResult({
    required this.distanceMeters,
    required this.initialBearingDeg,
    required this.finalBearingDeg,
  });

  double get distanceKm => distanceMeters / 1000.0;
}

class DeadReckoningLeg {
  final double bearingDeg; // True bearing
  final double distanceMeters;
  final double bearingErrorDeg;
  final double distanceErrorRatio;

  const DeadReckoningLeg({
    required this.bearingDeg,
    required this.distanceMeters,
    this.bearingErrorDeg = 2.0,
    this.distanceErrorRatio = 0.05,
  });
}

class DeadReckoningResult {
  final GeoPoint position;
  final double uncertaintyRadiusMeters;

  const DeadReckoningResult(this.position, this.uncertaintyRadiusMeters);
}

class LibyanCity {
  final String nameAr;
  final double latDeg;
  final double lonDeg;
  final double altitudeM;

  const LibyanCity(this.nameAr, this.latDeg, this.lonDeg, this.altitudeM);
}

class GeodesyEngine {
  // Reference Holy Sites (WGS84)
  static const GeoPoint kaaba = GeoPoint(21.422487, 39.826206, altitudeM: 277.0);
  static const GeoPoint madinah = GeoPoint(24.467222, 39.611111, altitudeM: 608.0);
  static const GeoPoint alQuds = GeoPoint(31.778056, 35.235278, altitudeM: 743.0);

  // WGS84 ellipsoid
  static const double _wgsA = 6378137.0;
  static const double _wgsInvF = 298.257223563;
  static const double _wgsF = 1.0 / _wgsInvF;
  static const double _wgsB = _wgsA * (1.0 - _wgsF);

  // International 1924 ellipsoid (LGD2006 / EPSG:6754)
  static const double _int24A = 6378388.0;
  static const double _int24F = 1.0 / 297.0;

  // EPSG:15908 LGD2006 -> WGS84 3-parameter geocentric translation (0.1 m accuracy)
  static const double _dx = -208.4058;
  static const double _dy = -109.8777;
  static const double _dz = -2.5764;

  static double _deg2rad(double d) => d * math.pi / 180.0;
  static double _rad2deg(double r) => r * 180.0 / math.pi;
  static double _norm360(double x) => ((x % 360.0) + 360.0) % 360.0;

  /// Transform Libyan Geodetic Datum 2006 (LGD2006) -> WGS84 via EPSG:15908.
  static GeoPoint lgd2006ToWgs84(GeoPoint lgd) {
    final phi = _deg2rad(lgd.latDeg);
    final lam = _deg2rad(lgd.lonDeg);
    final e2a = 2 * _int24F - _int24F * _int24F;
    final sinPhi = math.sin(phi);
    final cosPhi = math.cos(phi);
    final n = _int24A / math.sqrt(1 - e2a * sinPhi * sinPhi);

    final x = (n + lgd.altitudeM) * cosPhi * math.cos(lam) + _dx;
    final y = (n + lgd.altitudeM) * cosPhi * math.sin(lam) + _dy;
    final z = (n * (1 - e2a) + lgd.altitudeM) * sinPhi + _dz;

    // Iterative ECEF -> WGS84 geodetic
    final e2b = 2 * _wgsF - _wgsF * _wgsF;
    final p = math.sqrt(x * x + y * y);
    double lat = math.atan2(z, p * (1 - e2b));
    double alt = 0.0;
    for (int i = 0; i < 6; i++) {
      final s = math.sin(lat);
      final nW = _wgsA / math.sqrt(1 - e2b * s * s);
      alt = p / math.cos(lat) - nW;
      lat = math.atan2(z, p * (1 - e2b * nW / (nW + alt)));
    }
    final lon = math.atan2(y, x);
    return GeoPoint(_rad2deg(lat), _rad2deg(lon), altitudeM: alt);
  }

  /// Vincenty Inverse on WGS84 ellipsoid (sub-millimeter geodesic precision).
  static GeodesicResult vincentyInverse(GeoPoint p1, GeoPoint p2) {
    final l = _deg2rad(p2.lonDeg - p1.lonDeg);
    final u1 = math.atan((1 - _wgsF) * math.tan(_deg2rad(p1.latDeg)));
    final u2 = math.atan((1 - _wgsF) * math.tan(_deg2rad(p2.latDeg)));
    final sinU1 = math.sin(u1), cosU1 = math.cos(u1);
    final sinU2 = math.sin(u2), cosU2 = math.cos(u2);

    double lam = l, lamPrev;
    double sinSigma = 0, cosSigma = 0, sigma = 0, sinAlpha = 0, cosSqAlpha = 0, cos2SigmaM = 0;

    for (int iter = 0; iter < 100; iter++) {
      final sinLam = math.sin(lam), cosLam = math.cos(lam);
      sinSigma = math.sqrt(
        math.pow(cosU2 * sinLam, 2) + math.pow(cosU1 * sinU2 - sinU1 * cosU2 * cosLam, 2),
      );
      if (sinSigma == 0) {
        return const GeodesicResult(distanceMeters: 0, initialBearingDeg: 0, finalBearingDeg: 0);
      }
      cosSigma = sinU1 * sinU2 + cosU1 * cosU2 * cosLam;
      sigma = math.atan2(sinSigma, cosSigma);
      sinAlpha = (cosU1 * cosU2 * sinLam) / sinSigma;
      cosSqAlpha = 1 - sinAlpha * sinAlpha;
      cos2SigmaM = cosSqAlpha == 0 ? 0 : cosSigma - (2 * sinU1 * sinU2) / cosSqAlpha;
      final c = (_wgsF / 16) * cosSqAlpha * (4 + _wgsF * (4 - 3 * cosSqAlpha));
      lamPrev = lam;
      lam = l + (1 - c) * _wgsF * sinAlpha * (sigma + c * sinSigma * (cos2SigmaM + c * cosSigma * (-1 + 2 * cos2SigmaM * cos2SigmaM)));
      if ((lam - lamPrev).abs() < 1e-12) break;
    }

    final uSq = cosSqAlpha * (_wgsA * _wgsA - _wgsB * _wgsB) / (_wgsB * _wgsB);
    final aCoeff = 1 + (uSq / 16384) * (4096 + uSq * (-768 + uSq * (320 - 175 * uSq)));
    final bCoeff = (uSq / 1024) * (256 + uSq * (-128 + uSq * (74 - 47 * uSq)));
    final deltaSigma = bCoeff * sinSigma * (cos2SigmaM + (bCoeff / 4) * (cosSigma * (-1 + 2 * cos2SigmaM * cos2SigmaM) - (bCoeff / 6) * cos2SigmaM * (-3 + 4 * sinSigma * sinSigma) * (-3 + 4 * cos2SigmaM * cos2SigmaM)));

    final s = _wgsB * aCoeff * (sigma - deltaSigma);
    final fwdAz = _norm360(_rad2deg(math.atan2(cosU2 * math.sin(lam), cosU1 * sinU2 - sinU1 * cosU2 * math.cos(lam))));
    final revAz = _norm360(_rad2deg(math.atan2(cosU1 * math.sin(lam), -sinU1 * cosU2 + cosU1 * sinU2 * math.cos(lam))));
    return GeodesicResult(distanceMeters: s, initialBearingDeg: fwdAz, finalBearingDeg: revAz);
  }

  /// Spherical forward destination (fast helper for Multi-Leg Dead Reckoning).
  static GeoPoint destinationPoint(GeoPoint start, double bearingDeg, double distanceMeters) {
    const r = 6371008.8;
    final dr = distanceMeters / r;
    final br = _deg2rad(bearingDeg);
    final lat1 = _deg2rad(start.latDeg);
    final lon1 = _deg2rad(start.lonDeg);

    final lat2 = math.asin(math.sin(lat1) * math.cos(dr) + math.cos(lat1) * math.sin(dr) * math.cos(br));
    final lon2 = lon1 + math.atan2(math.sin(br) * math.sin(dr) * math.cos(lat1), math.cos(dr) - math.sin(lat1) * math.sin(lat2));
    return GeoPoint(_rad2deg(lat2), _rad2deg(lon2), altitudeM: start.altitudeM);
  }

  /// Sequential desert/sea vector chain with RSS error propagation.
  static DeadReckoningResult deadReckoningChain(GeoPoint start, List<DeadReckoningLeg> legs) {
    GeoPoint current = start;
    double varianceM2 = 0.0;
    for (final leg in legs) {
      current = destinationPoint(current, leg.bearingDeg, leg.distanceMeters);
      final alongErr = leg.distanceMeters * leg.distanceErrorRatio;
      final crossErr = leg.distanceMeters * math.tan(_deg2rad(leg.bearingErrorDeg));
      varianceM2 += alongErr * alongErr + crossErr * crossErr;
    }
    return DeadReckoningResult(current, math.sqrt(varianceM2));
  }

  /// Approximate Magnetic Declination (East positive) for Libya 2025-2030.
  /// Replace with full WMM2025 harmonic coefficient file in production.
  static double approxMagneticDeclinationLibya(GeoPoint p, int year) {
    // Smooth regional linear fit across Libya (approx +3.4° Tripoli -> +4.7° Tobruk in 2026)
    final lonTerm = 0.12 * (p.lonDeg - 13.19);
    final latTerm = -0.04 * (p.latDeg - 32.89);
    final secular = 0.08 * (year - 2026);
    return 3.4 + lonTerm + latTerm + secular;
  }

  /// Core offline Libyan city list for automatic switching with hysteresis.
  static const List<LibyanCity> libyanCities = [
    LibyanCity('طرابلس', 32.8872, 13.1913, 18),
    LibyanCity('بنغازي', 32.1194, 20.0868, 12),
    LibyanCity('مصراتة', 32.3754, 15.0925, 10),
    LibyanCity('الزاوية', 32.7571, 12.7276, 17),
    LibyanCity('زليتن', 32.4674, 14.5687, 15),
    LibyanCity('الخمس', 32.6486, 14.2619, 15),
    LibyanCity('البيضاء', 32.7627, 21.7551, 623),
    LibyanCity('درنة', 32.7670, 22.6367, 26),
    LibyanCity('طبرق', 32.0836, 23.9764, 50),
    LibyanCity('أجدابيا', 30.7554, 20.2263, 7),
    LibyanCity('سرت', 31.2089, 16.5887, 13),
    LibyanCity('سبها', 27.0377, 14.4283, 463),
    LibyanCity('غريان', 32.1722, 13.0203, 700),
    LibyanCity('نالوت', 31.8685, 10.9812, 620),
    LibyanCity('زوارة', 32.9312, 12.0820, 4),
    LibyanCity('بني وليد', 31.7615, 13.9942, 230),
    LibyanCity('الكفرة', 24.1989, 23.2909, 415),
    LibyanCity('غات', 24.9647, 10.1800, 670),
    LibyanCity('غدامس', 30.1337, 9.5007, 357),
    LibyanCity('المرج', 32.4882, 20.8291, 290),
    LibyanCity('ترهونة', 32.4350, 13.6332, 420),
  ];

  /// Auto-select nearest Libyan city applying 5 km / 0.25° hysteresis.
  static LibyanCity resolveCityWithHysteresis(GeoPoint current, LibyanCity? previous) {
    LibyanCity nearest = libyanCities.first;
    double bestDist = double.infinity;
    for (final c in libyanCities) {
      final d = vincentyInverse(current, GeoPoint(c.latDeg, c.lonDeg)).distanceMeters;
      if (d < bestDist) {
        bestDist = d;
        nearest = c;
      }
    }
    if (previous == null) return nearest;
    final prevDist = vincentyInverse(current, GeoPoint(previous.latDeg, previous.lonDeg)).distanceMeters;
    final lonDelta = (current.lonDeg - previous.lonDeg).abs();
    if (prevDist - bestDist < 5000.0 && lonDelta < 0.25) {
      return previous;
    }
    return nearest;
  }
}
