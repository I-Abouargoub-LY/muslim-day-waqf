import 'package:flutter/material.dart';
import '../../theme/app_themes.dart';

class MushafPackInfo {
  final String id;
  final String titleAr;
  final String sourceAr;
  final String formatAr;
  final bool isPrimaryLibya;

  const MushafPackInfo({
    required this.id,
    required this.titleAr,
    required this.sourceAr,
    required this.formatAr,
    this.isPrimaryLibya = false,
  });
}

/// On-demand Mushaf & Library pack hub (zero bloated bundled images inside APK).
/// Every downloaded pack is verified by WaqfIntegrityGuard (SHA-256 + Ed25519) before opening.
class MushafHubScreen extends StatelessWidget {
  final AstrolabePalette palette;
  const MushafHubScreen({super.key, required this.palette});

  static const _packs = [
    MushafPackInfo(
      id: 'qaloon_libya',
      titleAr: 'مصحف قالون عن نافع (6,214 آية — الأثمان 1–480)',
      sourceAr: 'ذكر (dhikr.ly) + خطوط مجمع الملك فهد',
      formatAr: 'حزمة موقّعة Ed25519 + محول hafs↔qalun',
      isPrimaryLibya: true,
    ),
    MushafPackInfo(
      id: 'hafs_qul_v4',
      titleAr: 'مصحف حفص (QPC V4 Tajweed + متشابهات)',
      sourceAr: 'QUL (qul.tarteel.ai) + مجمع الملك فهد',
      formatAr: 'خطوط صفحات/Glyphs + CC BY 4.0',
    ),
    MushafPackInfo(
      id: 'warsh_nafi',
      titleAr: 'رواية ورش عن نافع',
      sourceAr: 'مجمع الملك فهد (Unicode Font)',
      formatAr: 'حزمة نصية موقّعة للتنزيل عند الطلب',
    ),
    MushafPackInfo(
      id: 'aljam3_mcp',
      titleAr: 'المكتبة الإسلامية (63,500+ كتاب)',
      sourceAr: 'الجامع (aljam3.com/mcp)',
      formatAr: 'بحث حي موثّق مع روابط PDF الأصلية',
    ),
    MushafPackInfo(
      id: 'dorar_proxy',
      titleAr: 'التحقق من الحديث والفقه والعقيدة',
      sourceAr: 'الدرر السنية (بروكسي كاش 24 ساعة)',
      formatAr: 'بلا تخزين دائم — الحديث مقترن بدرجته',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: p.qiblaLock.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.qiblaLock),
          ),
          child: Text(
            'حماية الوقف مفعّلة: لا تُفتح أي حزمة مصحف أو حديث إلا بعد التحقق من بصمة SHA-256 وتوقيع Ed25519 الرسمي.',
            style: TextStyle(color: p.qiblaLock, fontSize: 12),
          ),
        ),
        const SizedBox(height: 12),
        for (final pk in _packs)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.bgSecondary,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: pk.isPrimaryLibya ? p.accent : p.engraving.withOpacity(0.28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pk.titleAr, style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Text('المصدر: ${pk.sourceAr}', style: TextStyle(color: p.accent, fontSize: 12)),
                Text('التقنية: ${pk.formatAr}', style: TextStyle(color: p.engraving, fontSize: 11)),
              ],
            ),
          ),
      ],
    );
  }
}
