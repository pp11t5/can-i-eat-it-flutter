import 'package:flutter_test/flutter_test.dart';

import 'package:can_i_eat_it/core/analytics/analytics_event.dart';
import 'package:can_i_eat_it/core/analytics/analytics_params.dart';
import 'package:can_i_eat_it/core/analytics/firebase_analytics_service.dart';

void main() {
  // 허용 키를 늘리려면 이 표와 docs/project/analytics.md를 함께 고친다.
  const allowedParams = <String, Set<String>>{
    'sign_up': {'provider'},
    'onboarding_completed': {},
    'first_verdict_checked': {'level'},
    'first_meal_recorded': {},
    'account_first_verdict_checked': {'level'},
    'account_first_meal_recorded': {},
    'symptom_response': {},
    'report_viewed': {},
    'search_screen_viewed': {'from_meal_record'},
    'meal_record_failed': {'reason', 'is_new_meal'},
    'photo_screen_viewed': {'from_meal_record'},
    'photo_captured': {'from_meal_record'},
    'photo_recognized': {'result', 'candidate_count'},
    'photo_candidate_selected': {'from_meal_record', 'rank', 'candidate_count'},
    'photo_search_fallback': {'from_meal_record', 'after'},
  };

  group('sanitizeAnalyticsParameters', () {
    test('모든 이벤트의 허용 키를 표로 고정한다', () {
      expect(
        {
          for (final e in FunnelEvent.values) e.eventName: e.allowedParams,
          for (final e in AnalyticsEvent.values) e.eventName: e.allowedParams,
        },
        allowedParams,
      );
    });

    for (final MapEntry(key: event, value: allowed) in allowedParams.entries) {
      test('$event 는 허용 키만 남긴다', () {
        final sanitized = sanitizeAnalyticsParameters(event, {
          for (final key in allowed) key: 1,
          'food_name': '라면',
          'foodName': '라면',
          'memo': '속쓰림',
          'email': 'user@example.com',
          'query': '라면',
          'note': '속쓰림',
        });

        expect(sanitized, {for (final key in allowed) key: 1});
      });
    }

    test('등록되지 않은 이벤트는 파라미터를 모두 버린다', () {
      expect(
        sanitizeAnalyticsParameters('unregistered', {'level': 'caution'}),
        isEmpty,
      );
    });

    test('허용 키는 Firebase 이름 규칙을 지킨다', () {
      final pattern = RegExp(
        r'^(?!firebase_|google_|ga_)[a-zA-Z][a-zA-Z0-9_]{0,39}$',
      );

      for (final key in allowedParams.values.expand((keys) => keys)) {
        expect(key, matches(pattern));
      }
    });

    test('null 과 빈 문자열은 제거한다', () {
      expect(
        sanitizeAnalyticsParameters('photo_recognized', {
          'result': '',
          'candidate_count': null,
        }),
        isEmpty,
      );
    });

    test('bool 은 0/1, 긴 문자열은 100자로 자른다', () {
      final sanitized = sanitizeAnalyticsParameters('meal_record_failed', {
        'is_new_meal': true,
        'reason': 'a' * 120,
      });

      expect(sanitized, {'is_new_meal': 1, 'reason': 'a' * 100});
      expect(
        sanitizeAnalyticsParameters(
          'meal_record_failed',
          {'is_new_meal': false},
        ),
        {'is_new_meal': 0},
      );
    });
  });

  group('FirebaseAnalyticsService', () {
    test('logFunnel 은 이벤트 키와 정제된 params 를 보낸다', () async {
      final calls = <({String name, Map<String, Object> params})>[];
      final svc = FirebaseAnalyticsService(
        send: (name, params) async {
          calls.add((name: name, params: params));
        },
      );

      await svc.logFunnel(
        FunnelEvent.firstVerdictChecked,
        params: {'food_name': '김치찌개', 'level': 'recommend'},
      );

      expect(calls, hasLength(1));
      expect(calls.single.name, 'first_verdict_checked');
      expect(calls.single.params, {'level': 'recommend'});
    });

    test('전송 실패해도 예외를 밖으로 던지지 않는다', () async {
      final svc = FirebaseAnalyticsService(
        send: (name, params) async {
          throw StateError('plugin missing');
        },
      );

      await expectLater(
        svc.logEvent('sign_up', params: {'provider': 'google'}),
        completes,
      );
    });

    test('setUserId 는 값을 전달하고 빈 문자열은 null로 지운다', () async {
      final ids = <String?>[];
      final svc = FirebaseAnalyticsService(
        setUser: (userId) async {
          ids.add(userId);
        },
      );

      await svc.setUserId(' user-1 ');
      await svc.setUserId('  ');
      await svc.setUserId(null);

      expect(ids, ['user-1', null, null]);
    });

    test('setUserId 실패해도 예외를 밖으로 던지지 않는다', () async {
      final svc = FirebaseAnalyticsService(
        setUser: (userId) async {
          throw StateError('plugin missing');
        },
      );

      await expectLater(svc.setUserId('user-1'), completes);
    });
  });
}
