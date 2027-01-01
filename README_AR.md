# يوم عبادات المسلم — مشروع Flutter (`v1.0`)

مشروع **Flutter** نظيف وقابل للتوسع مبني على خلاصة التحليل المعماري لـ **31 تطبيقاً ومصدراً**:
- **الفلك والمواقيت:** `lib/core/astronomy/solar_engine.dart` (حساب حي دون جداول متضخمة، 15 طريقة عالمية + أوقاف ليبيا `19.5°/17.5°` + الإشراق `+4.5°` + أقسام الليل الشرعي + أوقات النهي المالكية).
- **الجيوديسيا والبوصلة:** `lib/core/geodesy/geodesy_engine.dart` (`LGD2006 → WGS84` عبر `EPSG:15908`، `Vincenty` للكعبة والمدينة والقدس، تتبع المسار الميت، انحراف `WMM2025` في ليبيا `+3.4° إلى +4.5° شرقاً`، وتبديل المدن الليبية بـ Hysteresis).
- **المستشعرات والأسطرلاب 2.5D:** `lib/core/sensors/sensor_fusion_service.dart` + `lib/features/astrolabe_25d/astrolabe_25d_widget.dart` (4 طبقات نحاسية تتفاعل إضاءتها وظلالها مع إمالة الجهاز + اهتزاز لمسي عند القفل على القبلة `±1.5°` + كشف التشويش المغناطيسي + 4 خامات معدنية).
- **مدارات الإسناد 2.5D:** `lib/features/hadith_orbits/isnad_orbit_widget.dart` (مستوحاة من «مدارات الحديث»).
- **الفقه المالكي:** `lib/core/fiqh/inheritance_engine.dart` (كسور منطقية دقيقة تشمل العمرية والعول) + `lib/core/fiqh/zakat_engine.dart` (بالدينار الليبي).
- **الاختبارات:** `test/core_tests.dart`.

## خطوات التشغيل
```bash
flutter pub get
flutter test
flutter run
```
**تنبيه أمني:** لا تُضمّن مفاتيح `dhikr.ly` الخاصة (`dk_...`) داخل تطبيق الجوال؛ وجّه الطلبات المصادق عليها عبر بروكسي `Cloudflare Worker`.
