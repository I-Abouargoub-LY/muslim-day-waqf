import 'package:flutter/material.dart';

enum AstrolabeMaterial { andalusiBrass, mosulSilver, oledGold, classicalIvory }

class AstrolabePalette {
  final String nameAr;
  final Color bgPrimary;
  final Color bgSecondary;
  final Color bezelLight;
  final Color bezelMid;
  final Color bezelDark;
  final Color plateTop;
  final Color plateBottom;
  final Color engraving;
  final Color accent;
  final Color qiblaLock;
  final Color textPrimary;

  const AstrolabePalette({
    required this.nameAr,
    required this.bgPrimary,
    required this.bgSecondary,
    required this.bezelLight,
    required this.bezelMid,
    required this.bezelDark,
    required this.plateTop,
    required this.plateBottom,
    required this.engraving,
    required this.accent,
    required this.qiblaLock,
    required this.textPrimary,
  });

  static const andalusiBrass = AstrolabePalette(
    nameAr: 'النحاس الأندلسي المعتّق',
    bgPrimary: Color(0xFF0A1412),
    bgSecondary: Color(0xFF132420),
    bezelLight: Color(0xFFF3D98B),
    bezelMid: Color(0xFFC59B3E),
    bezelDark: Color(0xFF5D4214),
    plateTop: Color(0xFF1E322C),
    plateBottom: Color(0xFF0D1916),
    engraving: Color(0xFFD8BC75),
    accent: Color(0xFFE7C56A),
    qiblaLock: Color(0xFF2ECC71),
    textPrimary: Color(0xFFF6EBD0),
  );

  static const mosulSilver = AstrolabePalette(
    nameAr: 'الفضة الموصلية',
    bgPrimary: Color(0xFF0C131C),
    bgSecondary: Color(0xFF152232),
    bezelLight: Color(0xFFEAF0F6),
    bezelMid: Color(0xFF9EB0C4),
    bezelDark: Color(0xFF47576A),
    plateTop: Color(0xFF1D2C40),
    plateBottom: Color(0xFF0F1824),
    engraving: Color(0xFFD3DFEA),
    accent: Color(0xFF8CC5FF),
    qiblaLock: Color(0xFF2EE59D),
    textPrimary: Color(0xFFF1F6FA),
  );

  static const oledGold = AstrolabePalette(
    nameAr: 'ليلي OLED الذهبي',
    bgPrimary: Color(0xFF000000),
    bgSecondary: Color(0xFF0B0B0D),
    bezelLight: Color(0xFFFFDE7A),
    bezelMid: Color(0xFFC79B2E),
    bezelDark: Color(0xFF40300A),
    plateTop: Color(0xFF101012),
    plateBottom: Color(0xFF030304),
    engraving: Color(0xFFE8C55C),
    accent: Color(0xFFFFCF4A),
    qiblaLock: Color(0xFF00E676),
    textPrimary: Color(0xFFFFF4D6),
  );

  static const classicalIvory = AstrolabePalette(
    nameAr: 'العاجي الكلاسيكي',
    bgPrimary: Color(0xFFF3ECE0),
    bgSecondary: Color(0xFFE6DCCB),
    bezelLight: Color(0xFFDDBB6E),
    bezelMid: Color(0xFFB58C3B),
    bezelDark: Color(0xFF6B4F1C),
    plateTop: Color(0xFFFAF5EC),
    plateBottom: Color(0xFFE2D7C5),
    engraving: Color(0xFF4A3719),
    accent: Color(0xFF145A43),
    qiblaLock: Color(0xFF0F8A4D),
    textPrimary: Color(0xFF231A0C),
  );

  static AstrolabePalette of(AstrolabeMaterial m) => switch (m) {
        AstrolabeMaterial.andalusiBrass => andalusiBrass,
        AstrolabeMaterial.mosulSilver => mosulSilver,
        AstrolabeMaterial.oledGold => oledGold,
        AstrolabeMaterial.classicalIvory => classicalIvory,
      };
}
