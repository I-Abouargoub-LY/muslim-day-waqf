import 'dart:async';

/// Per-run budget & safe timeout/empty-result controller for Waqf Strict RAG.
/// Follows OpenAI Agents Cookbook reliability patterns, provider-agnostic behind New API.
class WaqfRagController {
  final int maxToolCallsPerQuery;
  final int maxOutputTokens;
  final Duration toolTimeout;

  const WaqfRagController({
    this.maxToolCallsPerQuery = 3,
    this.maxOutputTokens = 900,
    this.toolTimeout = const Duration(seconds: 6),
  });

  static const String emptyOrTimeoutRefusalAr =
      'لم يُعثر على مصدر موثّق مباشر في القواعد المعتمدة حالياً (أو انتهت مهلة الاتصال). '
      'حفاظاً على الأمانة العلمية، لا يُنشئ التطبيق فتوى توليدية؛ يُنصح بمراجعة دار الإفتاء الليبية أو أهل العلم المختصين.';

  Future<T?> runWithSafeTimeout<T>(Future<T> Function() action) async {
    try {
      return await action().timeout(toolTimeout);
    } on TimeoutException {
      return null;
    } catch (_) {
      return null;
    }
  }
}
