import 'package:flutter/material.dart';
import 'core/astronomy/solar_engine.dart';
import 'core/geodesy/geodesy_engine.dart';
import 'core/sensors/sensor_fusion_service.dart';
import 'features/adhkar/adhkar_screen.dart';
import 'features/astrolabe_25d/astrolabe_25d_widget.dart';
import 'features/fiqh/fiqh_calculators_screen.dart';
import 'features/hadith_orbits/isnad_orbit_widget.dart';
import 'features/mosque_tv/mosque_tv_screen.dart';
import 'features/mushaf_hub/mushaf_hub_screen.dart';
import 'features/prayer_times/prayer_times_screen.dart';
import 'theme/app_themes.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MuslimDayApp());
}

class MuslimDayApp extends StatefulWidget {
  const MuslimDayApp({super.key});

  @override
  State<MuslimDayApp> createState() => _MuslimDayAppState();
}

class _MuslimDayAppState extends State<MuslimDayApp> {
  final SensorFusionService _sensors = SensorFusionService();
  AstrolabeMaterial _material = AstrolabeMaterial.andalusiBrass;
  LibyanCity _city = GeodesyEngine.libyanCities.first; // طرابلس
  int _tabIndex = 0;
  int _selectedNarrator = 0;

  static const _sampleChain = [
    NarratorNode(id: '1', nameAr: 'الإمام مالك / البخاري', tabaqaAr: 'مصنّف الكتاب', verdictAr: 'إمام دار الهجرة / أمير المؤمنين في الحديث', sourceAr: 'كتب التراجم المعتمدة'),
    NarratorNode(id: '2', nameAr: 'يحيى بن سعيد الأنصاري', tabaqaAr: 'صغار التابعين', verdictAr: 'ثقة ثبت حجة', sourceAr: 'تقريب التهذيب'),
    NarratorNode(id: '3', nameAr: 'محمد بن إبراهيم التيمي', tabaqaAr: 'الطبقة الرابعة', verdictAr: 'ثقة له أفراد', sourceAr: 'تقريب التهذيب'),
    NarratorNode(id: '4', nameAr: 'علقمة بن وقاص الليثي', tabaqaAr: 'كبار التابعين', verdictAr: 'ثقة ثبت', sourceAr: 'تقريب التهذيب'),
    NarratorNode(id: '5', nameAr: 'عمر بن الخطاب رضي الله عنه', tabaqaAr: 'صحابي جليل', verdictAr: 'الصحابة كلهم عدول', sourceAr: 'صحيح البخاري (1)'),
    NarratorNode(id: '6', nameAr: 'رسول الله ﷺ', tabaqaAr: 'مصدر الوحي', verdictAr: 'إنما الأعمال بالنيات...', sourceAr: 'متفق عليه'),
  ];

  @override
  void initState() {
    super.initState();
    _reconfigureSensors();
    _sensors.start();
  }

  void _reconfigureSensors() {
    final qibla = GeodesyEngine.vincentyInverse(
      GeoPoint(_city.latDeg, _city.lonDeg, altitudeM: _city.altitudeM),
      GeodesyEngine.kaaba,
    );
    final decl = GeodesyEngine.approxMagneticDeclinationLibya(
      GeoPoint(_city.latDeg, _city.lonDeg),
      DateTime.now().year,
    );
    _sensors.configure(declinationDeg: decl, qiblaBearingDeg: qibla.initialBearingDeg);
  }

  @override
  void dispose() {
    _sensors.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = AstrolabePalette.of(_material);
    final isLight = _material == AstrolabeMaterial.classicalIvory;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'يوم عبادات المسلم (وقف)',
      theme: ThemeData(
        brightness: isLight ? Brightness.light : Brightness.dark,
        scaffoldBackgroundColor: p.bgPrimary,
        fontFamily: 'Cairo',
        colorSchemeSeed: p.accent,
      ),
      home: Builder(
        builder: (innerCtx) => Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: p.bgSecondary,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('يوم عبادات المسلم — ${_city.nameAr}', style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.bold)),
                  Text('وقف إسلامي مجاني بلا إعلانات · محمي Ed25519', style: TextStyle(color: p.qiblaLock, fontSize: 10)),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'وضع شاشة المسجد (TV)',
                  icon: Icon(Icons.tv, color: p.accent),
                  onPressed: () => Navigator.of(innerCtx).push(
                    MaterialPageRoute(builder: (_) => MosqueTvScreen(city: _city)),
                  ),
                ),
                PopupMenuButton<LibyanCity>(
                  tooltip: 'تغيير المدينة',
                  icon: Icon(Icons.location_city, color: p.accent),
                  onSelected: (c) => setState(() {
                    _city = c;
                    _reconfigureSensors();
                  }),
                  itemBuilder: (_) => GeodesyEngine.libyanCities
                      .map((c) => PopupMenuItem(value: c, child: Text(c.nameAr)))
                      .toList(),
                ),
                PopupMenuButton<AstrolabeMaterial>(
                  tooltip: 'خامة الأسطرلاب 2.5D',
                  icon: Icon(Icons.palette_outlined, color: p.accent),
                  onSelected: (m) => setState(() => _material = m),
                  itemBuilder: (_) => AstrolabeMaterial.values
                      .map((m) => PopupMenuItem(value: m, child: Text(AstrolabePalette.of(m).nameAr)))
                      .toList(),
                ),
              ],
            ),
            body: StreamBuilder<SensorSnapshot>(
              stream: _sensors.stream,
              builder: (_, snap) {
                final s = snap.data;
                final pressure = s?.pressureHpa ?? 1013.25;
                return switch (_tabIndex) {
                  0 => _buildAstrolabeTab(s, pressure, p),
                  1 => PrayerTimesScreen(city: _city, palette: p, pressureHpa: pressure),
                  2 => MushafHubScreen(palette: p),
                  3 => _buildOrbitsTab(p),
                  4 => AdhkarScreen(palette: p),
                  _ => FiqhCalculatorsScreen(palette: p),
                };
              },
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _tabIndex,
              backgroundColor: p.bgSecondary,
              onDestinationSelected: (i) => setState(() => _tabIndex = i),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.explore), label: 'الأسطرلاب'),
                NavigationDestination(icon: Icon(Icons.schedule), label: 'المواقيت'),
                NavigationDestination(icon: Icon(Icons.menu_book), label: 'المصحف'),
                NavigationDestination(icon: Icon(Icons.hub), label: 'الإسناد'),
                NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'الأذكار'),
                NavigationDestination(icon: Icon(Icons.calculate), label: 'المواريث'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAstrolabeTab(SensorSnapshot? s, double pressure, AstrolabePalette p) {
    final sp = SolarEngine.solarPosition(
      utc: DateTime.now().toUtc(),
      latDeg: _city.latDeg,
      lonDeg: _city.lonDeg,
      pressureHpa: pressure,
    );
    final qK = GeodesyEngine.vincentyInverse(
      GeoPoint(_city.latDeg, _city.lonDeg, altitudeM: _city.altitudeM),
      GeodesyEngine.kaaba,
    );
    final qM = GeodesyEngine.vincentyInverse(
      GeoPoint(_city.latDeg, _city.lonDeg, altitudeM: _city.altitudeM),
      GeodesyEngine.madinah,
    );
    final qQ = GeodesyEngine.vincentyInverse(
      GeoPoint(_city.latDeg, _city.lonDeg, altitudeM: _city.altitudeM),
      GeodesyEngine.alQuds,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Astrolabe25DWidget(
          trueHeadingDeg: s?.trueHeadingDeg ?? 0,
          qiblaBearingDeg: qK.initialBearingDeg,
          latitudeDeg: _city.latDeg,
          sunAltitudeDeg: sp.altitudeDeg,
          sunAzimuthDeg: sp.azimuthDeg,
          localSiderealTimeDeg: sp.localSiderealTimeDeg,
          pitchDeg: s?.pitchDeg ?? 0,
          rollDeg: s?.rollDeg ?? 0,
          isQiblaLocked: s?.isQiblaLocked ?? false,
          palette: p,
        ),
        const SizedBox(height: 12),
        if (s?.needsCalibration == true)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.18),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber),
            ),
            child: Text(
              'تشويش مغناطيسي (${s!.fieldStrengthUt.toStringAsFixed(0)} µT) — حرّك الهاتف على شكل 8 للمعايرة أو اعتمد على الشمس/الظل.',
              style: const TextStyle(color: Colors.amber, fontSize: 12),
            ),
          ),
        Row(
          children: [
            _metric('القبلة الحقيقية', '${qK.initialBearingDeg.toStringAsFixed(1)}°', p),
            const SizedBox(width: 8),
            _metric('مكة المكرمة', '${qK.distanceKm.toStringAsFixed(0)} كم', p),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _metric('المدينة المنورة', '${qM.distanceKm.toStringAsFixed(0)} كم', p),
            const SizedBox(width: 8),
            _metric('القدس الشريف', '${qQ.distanceKm.toStringAsFixed(0)} كم', p),
          ],
        ),
      ],
    );
  }

  Widget _buildOrbitsTab(AstrolabePalette p) {
    final sel = _sampleChain[_selectedNarrator];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: IsnadOrbitWidget(
            chain: _sampleChain,
            selectedIndex: _selectedNarrator,
            onSelect: (i) => setState(() => _selectedNarrator = i),
            palette: p,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.bgSecondary,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.engraving.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(sel.nameAr, style: TextStyle(color: p.accent, fontSize: 18, fontWeight: FontWeight.bold)),
              Text('الطبقة: ${sel.tabaqaAr}', style: TextStyle(color: p.textPrimary, fontSize: 13)),
              const SizedBox(height: 6),
              Text(sel.verdictAr, style: TextStyle(color: p.textPrimary, fontSize: 14)),
              const SizedBox(height: 6),
              Text('المصدر: ${sel.sourceAr}', style: TextStyle(color: p.engraving, fontSize: 11)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _metric(String label, String val, AstrolabePalette p) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: p.bgSecondary,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.engraving.withOpacity(0.28)),
          ),
          child: Column(
            children: [
              Text(label, style: TextStyle(color: p.engraving, fontSize: 11)),
              const SizedBox(height: 2),
              Text(val, style: TextStyle(color: p.accent, fontSize: 17, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      );
}
