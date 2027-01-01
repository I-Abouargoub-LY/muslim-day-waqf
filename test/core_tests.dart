import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_day/core/astronomy/solar_engine.dart';
import 'package:muslim_day/core/fiqh/inheritance_engine.dart';
import 'package:muslim_day/core/fiqh/zakat_engine.dart';
import 'package:muslim_day/core/geodesy/geodesy_engine.dart';

void main() {
  test('Tripoli Qibla bearing and distance via Vincenty', () {
    final q = GeodesyEngine.vincentyInverse(
      const GeoPoint(32.8872, 13.1913),
      GeodesyEngine.kaaba,
    );
    expect(q.initialBearingDeg, closeTo(109.2, 0.5));
    expect(q.distanceKm, closeTo(2915, 15));
  });

  test('LGD2006 to WGS84 Tripoli surface horizontal shift is ~70.75m', () {
    const lgd = GeoPoint(32.8872, 13.1913);
    final wgs = GeodesyEngine.lgd2006ToWgs84(lgd);
    final shift = GeodesyEngine.vincentyInverse(lgd, wgs).distanceMeters;
    expect(shift, closeTo(70.75, 5.0));
  });

  test('Ishraq is computed at true +4.5 deg above horizon', () {
    final sched = SolarEngine.calculateSchedule(
      dateLocal: DateTime(2026, 12, 31),
      latDeg: 32.8872,
      lonDeg: 13.1913,
    );
    final diffMin = sched.ishraq.difference(sched.sunrise).inMinutes;
    expect(diffMin, greaterThanOrEqualTo(25));
    expect(diffMin, lessThanOrEqualTo(36));
  });

  test('Maliki Umariyyatan gives Mother 1/3 of remainder', () {
    final res = MalikiInheritanceEngine.calculate(
      12000,
      const HeirsInput(
        deceasedIsMale: true,
        hasSpouse: true,
        hasFather: true,
        hasMother: true,
      ),
    );
    expect(res.isUmariyyatan, isTrue);
    final mother = res.shares.firstWhere((s) => s.labelAr == 'الأم');
    expect(mother.exactFraction.toString(), '1/4');
    expect(mother.amount, closeTo(3000, 0.01));
  });

  test('Maliki Zakat money threshold at 85g gold', () {
    final r = MalikiZakatEngine.calculateMoneyAndTrade(
      cashAndSavingsLyd: 50000,
      tradeInventoryLyd: 0,
      goldGrams24k: 0,
      liabilitiesDueLyd: 0,
      goldPricePerGramLyd: 450,
    );
    expect(r.nisabLyd, 38250);
    expect(r.isDue, isTrue);
    expect(r.zakatDueLyd, 1250);
  });
}
