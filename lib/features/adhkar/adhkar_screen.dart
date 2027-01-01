import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_themes.dart';

class DhikrItem {
  final String category; // قرآن | نبوي صحيح | مأثور
  final String text;
  final int targetCount;
  final String source;

  const DhikrItem({
    required this.category,
    required this.text,
    required this.targetCount,
    required this.source,
  });
}

class AdhkarScreen extends StatefulWidget {
  final AstrolabePalette palette;
  const AdhkarScreen({super.key, required this.palette});

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  static const _items = [
    DhikrItem(
      category: 'قرآن',
      text: '﴿اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ...﴾ (آية الكرسي)',
      targetCount: 1,
      source: 'سورة البقرة: 254 (قالون) / 255 (حفص)',
    ),
    DhikrItem(
      category: 'نبوي صحيح',
      text: 'سبحان الله وبحمده، سبحان الله العظيم',
      targetCount: 100,
      source: 'متفق عليه',
    ),
    DhikrItem(
      category: 'نبوي صحيح',
      text: 'أستغفر الله وأتوب إليه',
      targetCount: 100,
      source: 'صحيح البخاري',
    ),
  ];

  final Map<int, int> _counts = {};

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: p.bgSecondary,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.engraving.withOpacity(0.3)),
          ),
          child: Text(
            'مبدأ التوثيق: يُفصل القرآن عن النبوي الصحيح عن المأثور دون اختراع أعداد. الرقية الشرعية سبب نافع ولا تغني عن الاستشارة الطبية.',
            style: TextStyle(color: p.engraving, fontSize: 12),
          ),
        ),
        const SizedBox(height: 12),
        for (int i = 0; i < _items.length; i++) _buildCard(i, _items[i], p),
      ],
    );
  }

  Widget _buildCard(int i, DhikrItem item, AstrolabePalette p) {
    final done = _counts[i] ?? 0;
    final complete = done >= item.targetCount;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _counts[i] = done + 1);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: complete ? p.qiblaLock.withOpacity(0.14) : p.bgSecondary,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: complete ? p.qiblaLock : p.engraving.withOpacity(0.28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(
                  label: Text(item.category, style: const TextStyle(fontSize: 11)),
                  visualDensity: VisualDensity.compact,
                ),
                Text(
                  '$done / ${item.targetCount}',
                  style: TextStyle(color: complete ? p.qiblaLock : p.accent, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(item.text, style: TextStyle(color: p.textPrimary, fontSize: 17, height: 1.6)),
            const SizedBox(height: 8),
            Text('المصدر: ${item.source}', style: TextStyle(color: p.engraving, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
