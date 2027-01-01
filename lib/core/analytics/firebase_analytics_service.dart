import 'package:firebase_analytics/firebase_analytics.dart';

import '../monitoring/error_reporter.dart';
import 'analytics_event.dart';
import 'analytics_params.dart';
import 'analytics_service.dart';

/// Firebase Analytics 구현체. 실패해도 앱 흐름을 막지 않는다.
class FirebaseAnalyticsService implements AnalyticsService {
  FirebaseAnalyticsService({
    Future<void> Function(String name, Map<String, Object> parameters)? send,
    Future<void> Function(String? userId)? setUser,
    ErrorReporter errorReporter = const DebugErrorReporter(),
  })  : _send = send ?? _sendToFirebase,
        _setUser = setUser ?? _setUserOnFirebase,
        _errorReporter = errorReporter;

  final ErrorReporter _errorReporter;

  final Future<void> Function(String name, Map<String, Object> parameters)
      _send;
  final Future<void> Function(String? userId) _setUser;

  static Future<void> _sendToFirebase(
    String name,
    Map<String, Object> parameters,
  ) {
    return FirebaseAnalytics.instance.logEvent(
      name: name,
      parameters: parameters.isEmpty ? null : parameters,
    );
  }

  static Future<void> _setUserOnFirebase(String? userId) {
    return FirebaseAnalytics.instance.setUserId(id: userId);
  }

  @override
  Future<void> logFunnel(
    FunnelEvent event, {
    Map<String, Object?> params = const {},
  }) {
    return logEvent(event.eventName, params: params);
  }

  @override
  Future<void> logEvent(
    String name, {
    Map<String, Object?> params = const {},
  }) async {
    try {
      await _send(name, sanitizeAnalyticsParameters(name, params));
    } catch (e, st) {
      _errorReporter.recordNonFatal(e, st, reason: 'analytics.logEvent($name)');
    }
  }

  @override
  Future<void> setUserId(String? userId) async {
    final id = userId?.trim();
    try {
      await _setUser(id == null || id.isEmpty ? null : id);
    } catch (e, st) {
      _errorReporter.recordNonFatal(e, st, reason: 'analytics.setUserId');
    }
  }
}

/// 수집은 켜고 광고 동의는 끈다. Firebase init 성공 후에만 호출한다.
Future<void> configureFirebaseAnalytics(FirebaseAnalytics analytics) async {
  await analytics.setAnalyticsCollectionEnabled(true);
  await analytics.setConsent(
    analyticsStorageConsentGranted: true,
    adStorageConsentGranted: false,
    adUserDataConsentGranted: false,
    adPersonalizationSignalsConsentGranted: false,
  );
}
