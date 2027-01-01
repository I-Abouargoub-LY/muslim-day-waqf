import 'dart:convert';
import 'package:http/http.dart' as http;

/// Verified client for dhikr.ly API v1 (https://dhikr.ly/developers).
/// - Open endpoints (no key, CC BY 4.0): /prayer-times/* and /qibla
/// - Authenticated endpoints (Bearer dk_..., CC BY-NC 4.0): /reciters, /text, /numbering, /timings, /word-timings, /tafsir, /ayah, /library, /hadith
class DhikrLyClient {
  static const String baseUrl = 'https://dhikr.ly/api/v1';
  final String? serverProxyBaseUrl;
  final http.Client _http;

  DhikrLyClient({this.serverProxyBaseUrl, http.Client? client})
      : _http = client ?? http.Client();

  String get _openBase => baseUrl;
  // Never embed private dk_... bearer keys in shipped mobile binaries!
  // Route authenticated calls through your Cloudflare Worker / backend proxy.
  String get _authBase => serverProxyBaseUrl ?? baseUrl;

  Future<Map<String, dynamic>> getLibyaCities() => _getJson('$_openBase/prayer-times/libya');

  Future<Map<String, dynamic>> getLibyaTodayAll() => _getJson('$_openBase/prayer-times/libya/today');

  Future<Map<String, dynamic>> getCityPrayerTimes(String citySlug, {String? date}) {
    final q = date != null ? '?date=$date' : '';
    return _getJson('$_openBase/prayer-times/libya/$citySlug$q');
  }

  Future<Map<String, dynamic>> getQibla(double lat, double lng) =>
      _getJson('$_openBase/qibla?lat=$lat&lng=$lng');

  /// Qaloon 'an Nafi' text (6,214 ayahs, Mushaf al-Jamahiriya boundaries + thumun/hizb markers).
  Future<Map<String, dynamic>> getQaloonSurahText(int surah) =>
      _getJson('$_authBase/text/$surah');

  /// Dual numbering converter: from = 'hafs' | 'qalun'.
  Future<Map<String, dynamic>> convertAyahNumber({
    required String from,
    required int surah,
    required int ayah,
  }) =>
      _getJson('$_authBase/numbering/$from/$surah/$ayah');

  Future<Map<String, dynamic>> getReciters() => _getJson('$_authBase/reciters');

  Future<Map<String, dynamic>> getAyahTimings(String slug, int surah) =>
      _getJson('$_authBase/timings/$slug/$surah');

  Future<Map<String, dynamic>> getWordTimings(String slug, int surah) =>
      _getJson('$_authBase/word-timings/$slug/$surah');

  Future<Map<String, dynamic>> getHadith(String slug, int number) =>
      _getJson('$_authBase/hadith/$slug/$number');

  Future<Map<String, dynamic>> _getJson(String url) async {
    final res = await _http.get(Uri.parse(url));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    throw Exception('dhikr.ly HTTP ${res.statusCode}: ${res.body}');
  }
}
