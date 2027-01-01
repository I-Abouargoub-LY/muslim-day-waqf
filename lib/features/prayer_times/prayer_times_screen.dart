import 'package:flutter/material.dart';
import '../../core/astronomy/solar_engine.dart';
import '../../core/geodesy/geodesy_engine.dart';
import '../../theme/app_themes.dart';

class PrayerTimesScreen extends StatefulWidget {
  final LibyanCity city;
  final AstrolabePalette palette;
  final double pressureHpa;

  const PrayerTimesScreen({
    super.key,
    required this.city,
    required this.palette,
    required this.pressureHpa,
  });

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  CalculationMethod _method = CalculationMethod.libyaAwqaf;
  AsrMadhhab _asrMadhhab = AsrMadhhab.malikiShafiiHanbali;

  String _fmt(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final now = DateTime.now();
    final sched = SolarEngine.calculateSchedule(
      dateLocal: now,
      latDeg: widget.city.latDeg,
      lonDeg: widget.city.lonDeg,
      altitudeMeters: widget.city.altitudeM,
      pressureHpa: widget.pressureHpa,
      method: _method,
      asrMadhhab: _asrMadhhab,
    );
    final prohibition = sched.malikiProhibitionAt(now);

    final rows = [
      ('الفجر', _fmt(sched.fajr), false),
      ('الشروق', _fmt(sched.sunrise), false),
      ('الإشراق (+4.5° قيد رمح)', _fmt(sched.ishraq), true),
      ('الظهر', _fmt(sched.dhuhr), false),
      ('العصر', _fmt(sched.asr), false),
      ('المغرب', _fmt(sched.maghrib), false),
      ('العشاء', _fmt(sched.isha), false),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (prohibition != null)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.16),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.amber),
            ),
            child: Text(prohibition, style: const TextStyle(color: Colors.amber, fontSize: 13)),
          ),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<CalculationMethod>(
                value: _method,
                dropdownColor: p.bgSecondary,
                decoration: InputDecoration(
                  labelText: 'طريقة الحساب',
                  labelStyle: TextStyle(color: p.engraving),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: CalculationMethod.all
                    .map((m) => DropdownMenuItem(
                          value: m,
                          child: Text(m.nameAr, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textPrimary, fontSize: 12)),
                        ))
                    .toList(),
                onChanged: (m) {
                  if (m != null) setState(() => _method = m);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SegmentedButton<AsrMadhhab>(
          segments: const [
            ButtonSegment(value: AsrMadhhab.malikiShafiiHanbali, label: Text('العصر المالكي (ظل المثل)')),
            ButtonSegment(value: AsrMadhhab.hanafi, label: Text('الحنفي (المثلين)')),
          ],
          selected: {_asrMadhhab},
          onSelectionChanged: (s) => setState(() => _asrMadhhab = s.first),
        ),
        const SizedBox(height: 14),
        for (final r in rows)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: r.$3 ? p.accent.withOpacity(0.12) : p.bgSecondary,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: r.$3 ? p.accent : p.engraving.withOpacity(0.25)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(r.$1, style: TextStyle(color: p.textPrimary, fontWeight: r.$3 ? FontWeight.bold : FontWeight.w500)),
                Text(r.$2, style: TextStyle(color: r.$3 ? p.accent : p.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        const SizedBox(height: 12),
        Text(
          'أقسام الليل الشرعي (المغرب ← فجر اليوم التالي)',
          style: TextStyle(color: p.accent, fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _nightCard('الثلث الأول', _fmt(sched.nightFirstThird), p),
            const SizedBox(width: 8),
            _nightCard('المنتصف', _fmt(sched.nightMidnight), p),
            const SizedBox(width: 8),
            _nightCard('الثلث الأخير', _fmt(sched.nightLastThird), p),
          ],
        ),
      ],
    );
  }

  Widget _nightCard(String title, String time, AstrolabePalette p) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: p.bgSecondary,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.engraving.withOpacity(0.25)),
          ),
          child: Column(
            children: [
              Text(title, style: TextStyle(color: p.engraving, fontSize: 11)),
              const SizedBox(height: 4),
              Text(time, style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      );
}
