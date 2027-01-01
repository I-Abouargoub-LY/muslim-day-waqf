class Rational {
  final int num;
  final int den;

  const Rational._(this.num, this.den);

  factory Rational(int n, [int d = 1]) {
    if (d == 0) throw ArgumentError('Denominator cannot be zero');
    if (n == 0) return const Rational._(0, 1);
    final sign = d < 0 ? -1 : 1;
    final g = _gcd(n.abs(), d.abs());
    return Rational._((n * sign) ~/ g, (d * sign) ~/ g);
  }

  static int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);
  static int lcm(int a, int b) => (a ~/ _gcd(a, b)) * b;

  Rational operator +(Rational o) => Rational(num * o.den + o.num * den, den * o.den);
  Rational operator -(Rational o) => Rational(num * o.den - o.num * den, den * o.den);
  Rational operator *(Rational o) => Rational(num * o.num, den * o.den);
  Rational operator /(Rational o) => Rational(num * o.den, den * o.num);
  double toDouble() => num / den;
  bool get isPositive => num > 0;
  @override
  String toString() => den == 1 ? '$num' : '$num/$den';
}

class HeirsInput {
  final bool deceasedIsMale;
  final bool hasSpouse;
  final int wivesCount; // 1..4 if deceasedIsMale
  final bool hasFather;
  final bool hasMother;
  final int sons;
  final int daughters;
  final int fullBrothers;
  final int fullSisters;
  final int maternalSiblings;

  const HeirsInput({
    required this.deceasedIsMale,
    this.hasSpouse = false,
    this.wivesCount = 1,
    this.hasFather = false,
    this.hasMother = false,
    this.sons = 0,
    this.daughters = 0,
    this.fullBrothers = 0,
    this.fullSisters = 0,
    this.maternalSiblings = 0,
  });
}

class HeirShareResult {
  final String labelAr;
  final Rational exactFraction;
  final double amount;
  final String ruleNoteAr;

  const HeirShareResult({
    required this.labelAr,
    required this.exactFraction,
    required this.amount,
    required this.ruleNoteAr,
  });
}

class InheritanceResult {
  final int baseOrigin; // أصل المسألة
  final int adjustedOrigin; // بعد العول إن وُجد
  final bool isAwl;
  final bool isUmariyyatan;
  final String noteAr;
  final List<HeirShareResult> shares;

  const InheritanceResult({
    required this.baseOrigin,
    required this.adjustedOrigin,
    required this.isAwl,
    required this.isUmariyyatan,
    required this.noteAr,
    required this.shares,
  });
}

/// Maliki Inheritance Engine (حساب المواريث على المذهب المالكي — إرشادي فقط).
class MalikiInheritanceEngine {
  static InheritanceResult calculate(double estateNetAmount, HeirsInput h) {
    final hasDesc = (h.sons + h.daughters) > 0;
    final hasMaleDesc = h.sons > 0;
    final siblingsTotal = h.fullBrothers + h.fullSisters + h.maternalSiblings;

    final Map<String, Rational> rawShares = {};
    final Map<String, String> notes = {};

    // Check Umariyyatan (العمريتان): Spouse + Mother + Father, no descendants or >=2 siblings
    final bool isUmariyyatan = h.hasSpouse && h.hasFather && h.hasMother && !hasDesc && siblingsTotal < 2;

    if (h.hasSpouse) {
      if (h.deceasedIsMale) {
        final wShare = hasDesc ? Rational(1, 8) : Rational(1, 4);
        rawShares['الزوجة (${h.wivesCount})'] = wShare;
        notes['الزوجة (${h.wivesCount})'] = hasDesc ? 'الثمن لوجود الفرع الوارث' : 'الربع لعدم الفرع الوارث';
      } else {
        final hShare = hasDesc ? Rational(1, 4) : Rational(1, 2);
        rawShares['الزوج'] = hShare;
        notes['الزوج'] = hasDesc ? 'الربع لوجود الفرع الوارث' : 'النصف لعدم الفرع الوارث';
      }
    }

    if (h.hasMother) {
      if (isUmariyyatan) {
        final spouseKey = h.deceasedIsMale ? 'الزوجة (${h.wivesCount})' : 'الزوج';
        final remainder = Rational(1) - rawShares[spouseKey]!;
        rawShares['الأم'] = remainder * Rational(1, 3);
        notes['الأم'] = 'ثلث الباقي (المسألة العمرية عند المالكية)';
      } else if (hasDesc || siblingsTotal >= 2) {
        rawShares['الأم'] = Rational(1, 6);
        notes['الأم'] = 'السدس لوجود فرع وارث أو جمع من الإخوة';
      } else {
        rawShares['الأم'] = Rational(1, 3);
        notes['الأم'] = 'الثلث لعدم الفرع والجمع من الإخوة';
      }
    }

    if (h.hasFather && hasMaleDesc) {
      rawShares['الأب'] = Rational(1, 6);
      notes['الأب'] = 'السدس فرضاً مع الفرع الذكر';
    } else if (h.hasFather && h.daughters > 0) {
      rawShares['الأب'] = Rational(1, 6);
      notes['الأب'] = 'السدس فرضاً + التعصيب إن بقي شيء';
    }

    if (h.daughters > 0 && h.sons == 0) {
      rawShares['البنات (${h.daughters})'] = h.daughters == 1 ? Rational(1, 2) : Rational(2, 3);
      notes['البنات (${h.daughters})'] = h.daughters == 1 ? 'النصف لانفرادها' : 'الثلثان لتعددهن';
    }

    // Maternal siblings (blocked by father or any descendant)
    if (h.maternalSiblings > 0 && !h.hasFather && !hasDesc) {
      rawShares['الإخوة لأم (${h.maternalSiblings})'] =
          h.maternalSiblings == 1 ? Rational(1, 6) : Rational(1, 3);
      notes['الإخوة لأم (${h.maternalSiblings})'] =
          h.maternalSiblings == 1 ? 'السدس' : 'الثلث بالتساوي بينهم';
    }

    // Sum fixed shares
    Rational fixedSum = Rational(0);
    for (final s in rawShares.values) {
      fixedSum = fixedSum + s;
    }

    final baseOrigin = rawShares.values.fold<int>(1, (acc, r) => Rational.lcm(acc, r.den));
    bool isAwl = false;
    int adjustedOrigin = baseOrigin;

    // Normalize fixed shares if Awl occurs (sum > 1)
    if (fixedSum.toDouble() > 1.0 + 1e-9) {
      isAwl = true;
      adjustedOrigin = (fixedSum.num * (baseOrigin ~/ fixedSum.den));
      final keys = rawShares.keys.toList();
      for (final k in keys) {
        rawShares[k] = rawShares[k]! / fixedSum;
      }
    } else {
      final rem = Rational(1) - fixedSum;
      if (rem.isPositive) {
        if (h.sons > 0) {
          final totalParts = h.sons * 2 + h.daughters;
          rawShares['الأبناء (${h.sons})'] = rem * Rational(h.sons * 2, totalParts);
          notes['الأبناء (${h.sons})'] = 'تعصيب للذكر مثل حظ الأنثيين';
          if (h.daughters > 0) {
            rawShares['البنات (${h.daughters})'] = rem * Rational(h.daughters, totalParts);
            notes['البنات (${h.daughters})'] = 'تعصيب بالغير مع الأبناء';
          }
        } else if (h.hasFather) {
          rawShares['الأب'] = (rawShares['الأب'] ?? Rational(0)) + rem;
          notes['الأب'] = '${notes['الأب'] ?? ''} (تعصيب بالباقي)'.trim();
        } else if ((h.fullBrothers + h.fullSisters) > 0 && !hasMaleDesc) {
          final totalParts = h.fullBrothers * 2 + h.fullSisters;
          if (h.fullBrothers > 0) {
            rawShares['الإخوة الأشقاء (${h.fullBrothers})'] = rem * Rational(h.fullBrothers * 2, totalParts);
            notes['الإخوة الأشقاء (${h.fullBrothers})'] = 'تعصيب للذكر مثل حظ الأنثيين';
          }
          if (h.fullSisters > 0) {
            rawShares['الأخوات الشقيقات (${h.fullSisters})'] = rem * Rational(h.fullSisters, totalParts);
            notes['الأخوات الشقيقات (${h.fullSisters})'] = 'تعصيب بالباقي';
          }
        } else {
          // Maliki classical view: remainder goes to Bait al-Mal (with modern Libyan law advisory note)
          rawShares['بيت المال / الباقي'] = rem;
          notes['بيت المال / الباقي'] = 'المشهور في المذهب المالكي عدم الرد (تُراجع المحكمة الشرعية وفق القانون الساري)';
        }
      }
    }

    final results = rawShares.entries
        .map((e) => HeirShareResult(
              labelAr: e.key,
              exactFraction: e.value,
              amount: estateNetAmount * e.value.toDouble(),
              ruleNoteAr: notes[e.key] ?? '',
            ))
        .toList();

    return InheritanceResult(
      baseOrigin: baseOrigin,
      adjustedOrigin: adjustedOrigin,
      isAwl: isAwl,
      isUmariyyatan: isUmariyyatan,
      noteAr: 'حساب إرشادي مبني على أصول المذهب المالكي ولا يُغني عن قضاء المحكمة أو دار الإفتاء.',
      shares: results,
    );
  }
}
