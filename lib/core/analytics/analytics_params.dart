import 'analytics_event.dart';

final Map<String, Set<String>> _allowedParamsByEvent = {
  for (final event in FunnelEvent.values) event.eventName: event.allowedParams,
  for (final event in AnalyticsEvent.values)
    event.eventName: event.allowedParams,
};

const _maxStringValueLength = 100;

/// GA 파라미터 정제. [eventName]에 허용된 키만, SDK가 받는 String/num으로 남긴다.
///
/// 등록되지 않은 이벤트는 파라미터를 모두 버린다.
Map<String, Object> sanitizeAnalyticsParameters(
  String eventName,
  Map<String, Object?> params,
) {
  final allowed = _allowedParamsByEvent[eventName] ?? const <String>{};
  final sanitized = <String, Object>{};
  for (final entry in params.entries) {
    if (!allowed.contains(entry.key)) continue;
    final value = _coerceParamValue(entry.value);
    if (value != null) {
      sanitized[entry.key] = value;
    }
  }
  return sanitized;
}

Object? _coerceParamValue(Object? value) {
  if (value == null) return null;
  if (value is num) return value;
  if (value is bool) return value ? 1 : 0;
  final text = value is String ? value : value.toString();
  if (text.isEmpty) return null;
  return text.length <= _maxStringValueLength
      ? text
      : text.substring(0, _maxStringValueLength);
}
