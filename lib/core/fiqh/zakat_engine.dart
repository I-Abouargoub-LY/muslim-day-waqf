enum CropIrrigation { rainFed, artificial, mixed }

class ZakatMoneyResult {
  final double nisabLyd;
  final bool isDue;
  final double zakatDueLyd;

  const ZakatMoneyResult({
    required this.nisabLyd,
    required this.isDue,
    required this.zakatDueLyd,
  });
}

/// Maliki Zakat Calculator (Currency: LYD).
class MalikiZakatEngine {
  static const double goldNisabGrams = 85.0; // 20 ديناراً ذهب
  static const double silverNisabGrams = 595.0; // 200 درهم فضة
  static const double cropsNisabKg = 653.0; // 5 أوسق

  static ZakatMoneyResult calculateMoneyAndTrade({
    required double cashAndSavingsLyd,
    required double tradeInventoryLyd,
    required double goldGrams24k,
    required double liabilitiesDueLyd,
    required double goldPricePerGramLyd,
    bool useSilverNisab = false,
    double silverPricePerGramLyd = 0,
  }) {
    final totalAssets = cashAndSavingsLyd + tradeInventoryLyd + (goldGrams24k * goldPricePerGramLyd);
    final netZakatable = totalAssets - liabilitiesDueLyd;
    final nisab = useSilverNisab && silverPricePerGramLyd > 0
        ? silverNisabGrams * silverPricePerGramLyd
        : goldNisabGrams * goldPricePerGramLyd;

    final isDue = netZakatable >= nisab && nisab > 0;
    return ZakatMoneyResult(
      nisabLyd: nisab,
      isDue: isDue,
      zakatDueLyd: isDue ? netZakatable * 0.025 : 0.0,
    );
  }

  static double calculateCropsKg(double harvestKg, CropIrrigation irrigation) {
    if (harvestKg < cropsNisabKg) return 0.0;
    final rate = switch (irrigation) {
      CropIrrigation.rainFed => 0.10,
      CropIrrigation.artificial => 0.05,
      CropIrrigation.mixed => 0.075,
    };
    return harvestKg * rate;
  }

  static double calculateRikaz(double valueLyd) => valueLyd * 0.20;
}
