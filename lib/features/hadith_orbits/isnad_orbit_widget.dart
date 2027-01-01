import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_themes.dart';

class NarratorNode {
  final String id;
  final String nameAr;
  final String tabaqaAr; // الطبقة
  final String verdictAr; // الجرح والتعديل
  final String sourceAr; // المصدر الموثق

  const NarratorNode({
    required this.id,
    required this.nameAr,
    required this.tabaqaAr,
    required this.verdictAr,
    required this.sourceAr,
  });
}

/// Interactive 2.5D Hadith Isnad Orbit Explorer (inspired by مدارات الحديث).
class IsnadOrbitWidget extends StatelessWidget {
  final List<NarratorNode> chain; // From author -> Prophet ﷺ
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final AstrolabePalette palette;

  const IsnadOrbitWidget({
    super.key,
    required this.chain,
    required this.selectedIndex,
    required this.onSelect,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.min(constraints.maxWidth, 340.0);
        final center = Offset(size / 2, size / 2);
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            children: [
              CustomPaint(
                size: Size(size, size),
                painter: _OrbitRingsPainter(count: chain.length, palette: palette),
              ),
              for (int i = 0; i < chain.length; i++)
                _buildNode(i, size, center),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNode(int i, double size, Offset center) {
    final ringFrac = chain.length <= 1 ? 0.0 : (chain.length - 1 - i) / (chain.length - 1);
    final r = size * 0.39 * ringFrac;
    final angle = -math.pi / 2 + i * 1.12;
    final x = center.dx + math.cos(angle) * r;
    final y = center.dy + math.sin(angle) * r;
    final isSelected = i == selectedIndex;

    return Positioned(
      left: x - 20,
      top: y - 20,
      child: GestureDetector(
        onTap: () => onSelect(i),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: isSelected
                  ? [palette.bezelLight, palette.accent]
                  : [palette.plateTop, palette.plateBottom],
            ),
            border: Border.all(
              color: isSelected ? palette.qiblaLock : palette.bezelMid,
              width: isSelected ? 2.4 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.45),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            '${i + 1}',
            style: TextStyle(
              color: isSelected ? palette.bgPrimary : palette.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

class _OrbitRingsPainter extends CustomPainter {
  final int count;
  final AstrolabePalette palette;

  _OrbitRingsPainter({required this.count, required this.palette});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width * 0.39;
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (int i = 1; i < count; i++) {
      final frac = i / math.max(1, count - 1);
      ringPaint.color = palette.engraving.withOpacity(0.18 + 0.12 * (1 - frac));
      canvas.drawCircle(center, maxR * frac, ringPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitRingsPainter old) =>
      old.count != count || old.palette != palette;
}
