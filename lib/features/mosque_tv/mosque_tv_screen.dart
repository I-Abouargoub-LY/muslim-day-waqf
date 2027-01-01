import 'dart:async';
import 'package:flutter/material.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../core/astronomy/solar_engine.dart';
import '../../core/geodesy/geodesy_engine.dart';

/// High-contrast Android TV / Google TV Mosque Display Mode.
/// Default Iqamah: 20 min (Fajr, Dhuhr, Asr, Isha), 10 min (Maghrib).
class MosqueTvScreen extends StatefulWidget {
  final LibyanCity city;
  const MosqueTvScreen({super.key, required this.city});

  @override
  State<MosqueTvScreen> createState() => _MosqueTvScreenState();
}

class _MosqueTvScreenState extends State<MosqueTvScreen> {
  late Timer _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    WakelockPlus.disable();
    super.dispose();
  }

  String _fmt(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final sched = SolarEngine.calculateSchedule(
      dateLocal: _now,
      latDeg: widget.city.latDeg,
      lonDeg: widget.city.lonDeg,
      altitudeMeters: widget.city.altitudeM,
    );
    final clock =
        '${_now.hour.toString().padLeft(2, '0')}:${_now.minute.toString().padLeft(2, '0')}:${_now.second.toString().padLeft(2, '0')}';

    final items = [
      ('الفجر', _fmt(sched.fajr), 'إقامة +20 د'),
      ('الشروق', _fmt(sched.sunrise), 'إشراق +4.5°'),
      ('الظهر', _fmt(sched.dhuhr), 'إقامة +20 د'),
      ('العصر', _fmt(sched.asr), 'إقامة +20 د'),
      ('المغرب', _fmt(sched.maghrib), 'إقامة +10 د'),
      ('العشاء', _fmt(sched.isha), 'إقامة +20 د'),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF040907),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'مسجد — ${widget.city.nameAr}',
                      style: const TextStyle(color: Color(0xFFF3D98B), fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white70, size: 32),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                Text(
                  clock,
                  style: const TextStyle(
                    color: Color(0xFFF3D98B),
                    fontSize: 72,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 3,
                  ),
                ),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.6,
                  children: [
                    for (final it in items)
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF10201B),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF6B5A2E)),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(it.$1, style: const TextStyle(color: Color(0xFFA6B8AF), fontSize: 16)),
                            Text(it.$2, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                            Text(it.$3, style: const TextStyle(color: Color(0xFFE7C56A), fontSize: 12)),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
