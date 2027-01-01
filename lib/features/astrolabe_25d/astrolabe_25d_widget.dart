import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_themes.dart';

/// Interactive 4-Layer 2.5D Brass Astrolabe & Automatic Qibla Compass.
/// Driven directly by real-time sensor fusion (heading, pitch, roll) and solar ephemeris.
class Astrolabe25DWidget extends StatelessWidget {
  final double trueHeadingDeg;
  final double qiblaBearingDeg;
  final double latitudeDeg;
  final double sunAltitudeDeg;
  final double sunAzimuthDeg;
  final double localSiderealTimeDeg;
  final double pitchDeg;
  final double rollDeg;
  final bool isQiblaLocked;
  final AstrolabePalette palette;

  const Astrolabe25DWidget({
    super.key,
    required this.trueHeadingDeg,
    required this.qiblaBearingDeg,
    required this.latitudeDeg,
    required this.sunAltitudeDeg,
    required this.sunAzimuthDeg,
    required this.localSiderealTimeDeg,
    required this.pitchDeg,
    required this.rollDeg,
    required this.isQiblaLocked,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AspectRatio(
        aspectRatio: 1,
        child: CustomPaint(
          painter: _Astrolabe25DPainter(
            trueHeadingDeg: trueHeadingDeg,
            qiblaBearingDeg: qiblaBearingDeg,
            latitudeDeg: latitudeDeg,
            sunAltitudeDeg: sunAltitudeDeg,
            sunAzimuthDeg: sunAzimuthDeg,
            localSiderealTimeDeg: localSiderealTimeDeg,
            pitchDeg: pitchDeg,
            rollDeg: rollDeg,
            isQiblaLocked: isQiblaLocked,
            palette: palette,
          ),
        ),
      ),
    );
  }
}

class _Astrolabe25DPainter extends CustomPainter {
  final double trueHeadingDeg;
  final double qiblaBearingDeg;
  final double latitudeDeg;
  final double sunAltitudeDeg;
  final double sunAzimuthDeg;
  final double localSiderealTimeDeg;
  final double pitchDeg;
  final double rollDeg;
  final bool isQiblaLocked;
  final AstrolabePalette palette;

  _Astrolabe25DPainter({
    required this.trueHeadingDeg,
    required this.qiblaBearingDeg,
    required this.latitudeDeg,
    required this.sunAltitudeDeg,
    required this.sunAzimuthDeg,
    required this.localSiderealTimeDeg,
    required this.pitchDeg,
    required this.rollDeg,
    required this.isQiblaLocked,
    required this.palette,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.44;
    // Dynamic 2.5D specular light vector shifted by physical phone tilt
    final lightX = (rollDeg / 45.0).clamp(-1.0, 1.0);
    final lightY = (pitchDeg / 45.0).clamp(-1.0, 1.0);
    final shadowOffset = Offset(lightX * 6.0, 5.0 + lightY * 5.0);

    // Layer 0: Throne (الكرسي) + Drop shadow for physical 2.5D lift
    _drawDropShadow(canvas, center + shadowOffset * 1.4, radius * 1.06);
    _drawThrone(canvas, center, radius);

    // Layer 0b: Mater (الأم) brushed brass bezel with tilt-reactive specular sheen
    _drawMaterBezel(canvas, center, radius, lightX, lightY);

    // Layer 1: Tympan (الصفيحة) — rotates with -trueHeadingDeg so North tracks physical North
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-trueHeadingDeg * math.pi / 180.0);
    canvas.translate(-center.dx, -center.dy);

    _drawTympanPlate(canvas, center, radius * 0.85, lightX, lightY);
    _drawDegreeRing(canvas, center, radius * 0.92);

    // Layer 2: Rete (العنكبوت) — rotates by Local Sidereal Time with micro-parallax shadow
    canvas.save();
    canvas.translate(shadowOffset.dx * 0.55, shadowOffset.dy * 0.55);
    _drawRete(canvas, center, radius * 0.80, localSiderealTimeDeg, Colors.black.withOpacity(0.32));
    canvas.restore();
    _drawRete(canvas, center, radius * 0.80, localSiderealTimeDeg, palette.bezelMid.withOpacity(0.75));

    // Sun marker on stereographic projection
    _drawSunMarker(canvas, center, radius * 0.82);

    // Layer 3: Qibla Alidade (العضادة ومؤشر القبلة)
    _drawQiblaAlidade(canvas, center, radius * 0.88, shadowOffset);

    canvas.restore();

    // Fixed device lubber line (top index)
    _drawLubberLine(canvas, center, radius);
    // Center brass pin (القطب)
    _drawCenterPin(canvas, center, lightX, lightY);
  }

  void _drawDropShadow(Canvas canvas, Offset c, double r) {
    final p = Paint()
      ..color = Colors.black.withOpacity(0.48)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawCircle(c, r, p);
  }

  void _drawThrone(Canvas canvas, Offset c, double r) {
    final top = Offset(c.dx, c.dy - r * 1.07);
    final p = Paint()
      ..shader = LinearGradient(
        colors: [palette.bezelLight, palette.bezelMid, palette.bezelDark],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCircle(center: top, radius: r * 0.16));
    canvas.drawCircle(top, r * 0.08, p);
    canvas.drawCircle(
      Offset(c.dx, c.dy - r * 1.13),
      r * 0.035,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = palette.bezelMid,
    );
  }

  void _drawMaterBezel(Canvas canvas, Offset c, double r, double lx, double ly) {
    final rect = Rect.fromCircle(center: c, radius: r * 1.02);
    final bezelPaint = Paint()
      ..shader = SweepGradient(
        center: Alignment(lx * 0.35, ly * 0.35),
        colors: [
          palette.bezelDark,
          palette.bezelMid,
          palette.bezelLight,
          palette.bezelMid,
          palette.bezelDark,
          palette.bezelMid,
          palette.bezelLight,
          palette.bezelDark,
        ],
      ).createShader(rect);
    canvas.drawCircle(c, r * 1.02, bezelPaint);

    // Inner recessed bevel shadow
    final bevel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.05
      ..color = Colors.black.withOpacity(0.32);
    canvas.drawCircle(c, r * 0.87, bevel);
  }

  void _drawTympanPlate(Canvas canvas, Offset c, double r, double lx, double ly) {
    final rect = Rect.fromCircle(center: c, radius: r);
    final bg = Paint()
      ..shader = RadialGradient(
        center: Alignment(-0.25 + lx * 0.3, -0.25 + ly * 0.3),
        colors: [palette.plateTop, palette.plateBottom],
      ).createShader(rect);
    canvas.drawCircle(c, r, bg);

    // Stereographic Tropic circles (Capricorn = outer, Equator, Cancer)
    final grid = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = palette.engraving.withOpacity(0.28);
    canvas.drawCircle(c, r * 0.96, grid);
    canvas.drawCircle(c, r * 0.62, grid..color = palette.engraving.withOpacity(0.42));
    canvas.drawCircle(c, r * 0.40, grid..color = palette.engraving.withOpacity(0.28));

    // Almucantars (latitude-dependent altitude circles approximation)
    final latShift = ((90.0 - latitudeDeg) / 90.0) * r * 0.28;
    for (int i = 1; i <= 5; i++) {
      final frac = i / 6.0;
      canvas.drawCircle(
        Offset(c.dx, c.dy - latShift * frac),
        r * (0.90 - frac * 0.55),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.6
          ..color = palette.engraving.withOpacity(0.18 + frac * 0.08),
      );
    }

    // Crosshairs (Meridian & East-West)
    final axis = Paint()
      ..color = palette.engraving.withOpacity(0.35)
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(c.dx, c.dy - r), Offset(c.dx, c.dy + r), axis);
    canvas.drawLine(Offset(c.dx - r, c.dy), Offset(c.dx + r, c.dy), axis);
  }

  void _drawDegreeRing(Canvas canvas, Offset c, double r) {
    final tick = Paint()..strokeWidth = 1.1;
    for (int deg = 0; deg < 360; deg += 5) {
      final rad = (deg - 90) * math.pi / 180.0;
      final isMajor = deg % 30 == 0;
      final isCard = deg % 90 == 0;
      final inner = r * (isCard ? 0.90 : isMajor ? 0.93 : 0.96);
      tick.color = isCard ? palette.bezelLight : palette.engraving.withOpacity(0.65);
      canvas.drawLine(
        Offset(c.dx + math.cos(rad) * inner, c.dy + math.sin(rad) * inner),
        Offset(c.dx + math.cos(rad) * r * 1.02, c.dy + math.sin(rad) * r * 1.02),
        tick,
      );
    }

    final labels = {0: 'ش', 90: 'ق', 180: 'ج', 270: 'غ'};
    for (final entry in labels.entries) {
      final rad = (entry.key - 90) * math.pi / 180.0;
      final pos = Offset(c.dx + math.cos(rad) * r * 0.82, c.dy + math.sin(rad) * r * 0.82);
      final tp = TextPainter(
        text: TextSpan(
          text: entry.value,
          style: TextStyle(
            color: entry.key == 0 ? palette.accent : palette.engraving,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }
  }

  void _drawRete(Canvas canvas, Offset c, double r, double lstDeg, Color strokeColor) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(lstDeg * math.pi / 180.0);
    // Eccentric ecliptic circle (دائرة البروج)
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = strokeColor;
    canvas.drawCircle(Offset(0, r * 0.14), r * 0.56, p);
    // Star pointers
    final starAngles = [0.0, 58.0, 112.0, 195.0, 255.0, 315.0];
    for (final a in starAngles) {
      final rad = a * math.pi / 180.0;
      final tip = Offset(math.cos(rad) * r * 0.78, math.sin(rad) * r * 0.78);
      final base = Offset(math.cos(rad) * r * 0.54, math.sin(rad) * r * 0.54 + r * 0.12);
      canvas.drawLine(base, tip, Paint()..color = strokeColor..strokeWidth = 1.6);
      canvas.drawCircle(tip, 2.2, Paint()..color = strokeColor);
    }
    canvas.restore();
  }

  void _drawSunMarker(Canvas canvas, Offset c, double r) {
    final rad = (sunAzimuthDeg - 90) * math.pi / 180.0;
    final altFrac = (90.0 - sunAltitudeDeg.clamp(-18.0, 90.0)) / 108.0;
    final sunPos = Offset(
      c.dx + math.cos(rad) * r * altFrac * 0.85,
      c.dy + math.sin(rad) * r * altFrac * 0.85,
    );
    final isAbove = sunAltitudeDeg >= 0;
    final color = isAbove ? const Color(0xFFFFCF55) : const Color(0xFF7CA4FF);
    canvas.drawCircle(
      sunPos,
      11,
      Paint()
        ..color = color.withOpacity(0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(sunPos, 5.5, Paint()..color = color);
  }

  void _drawQiblaAlidade(Canvas canvas, Offset c, double r, Offset shadowOffset) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(qiblaBearingDeg * math.pi / 180.0);

    final color = isQiblaLocked ? palette.qiblaLock : palette.accent;
    final needle = Path()
      ..moveTo(0, -r * 0.90)
      ..lineTo(6.5, -r * 0.12)
      ..lineTo(0, r * 0.28)
      ..lineTo(-6.5, -r * 0.12)
      ..close();

    // Parallax drop shadow
    canvas.save();
    canvas.translate(shadowOffset.dx * 0.7, shadowOffset.dy * 0.7);
    canvas.drawPath(needle, Paint()..color = Colors.black.withOpacity(0.45));
    canvas.restore();

    if (isQiblaLocked) {
      canvas.drawPath(
        needle,
        Paint()
          ..color = palette.qiblaLock.withOpacity(0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
    }

    canvas.drawPath(needle, Paint()..color = color);
    // Kaaba golden diamond near tip
    final tipCenter = Offset(0, -r * 0.65);
    canvas.drawRect(
      Rect.fromCenter(center: tipCenter, width: 8, height: 8),
      Paint()..color = isQiblaLocked ? Colors.white : palette.bgPrimary,
    );
    canvas.restore();
  }

  void _drawLubberLine(Canvas canvas, Offset c, double r) {
    final p = Path()
      ..moveTo(c.dx, c.dy - r * 1.01)
      ..lineTo(c.dx - 7, c.dy - r * 1.09)
      ..lineTo(c.dx + 7, c.dy - r * 1.09)
      ..close();
    canvas.drawPath(p, Paint()..color = isQiblaLocked ? palette.qiblaLock : palette.accent);
  }

  void _drawCenterPin(Canvas canvas, Offset c, double lx, double ly) {
    canvas.drawCircle(
      c,
      9,
      Paint()
        ..shader = RadialGradient(
          center: Alignment(-0.3 + lx * 0.4, -0.3 + ly * 0.4),
          colors: [palette.bezelLight, palette.bezelMid, palette.bezelDark],
        ).createShader(Rect.fromCircle(center: c, radius: 9)),
    );
    canvas.drawCircle(c, 3.2, Paint()..color = palette.bgPrimary);
  }

  @override
  bool shouldRepaint(covariant _Astrolabe25DPainter old) =>
      old.trueHeadingDeg != trueHeadingDeg ||
      old.qiblaBearingDeg != qiblaBearingDeg ||
      old.pitchDeg != pitchDeg ||
      old.rollDeg != rollDeg ||
      old.sunAltitudeDeg != sunAltitudeDeg ||
      old.isQiblaLocked != isQiblaLocked ||
      old.palette != palette;
}
