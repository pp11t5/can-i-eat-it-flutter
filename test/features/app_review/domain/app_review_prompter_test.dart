import 'package:flutter_test/flutter_test.dart';

import 'package:can_i_eat_it/features/app_review/domain/app_review_prompter.dart';
import 'package:can_i_eat_it/features/app_review/domain/review_launcher.dart';
import 'package:can_i_eat_it/features/app_review/domain/review_prompt_policy.dart';
import 'package:can_i_eat_it/features/app_review/domain/review_prompt_store.dart';

class _InMemoryStore implements ReviewPromptStore {
  _InMemoryStore({this.count = 0, this.requestedAt});

  int count;
  DateTime? requestedAt;

  @override
  Future<int> incrementMealRecordCount(String userId) async => ++count;

  @override
  Future<DateTime?> lastRequestedAt(String userId) async => requestedAt;

  @override
  Future<void> saveRequestedAt(String userId, DateTime at) async =>
      requestedAt = at;
}

class _FakeLauncher implements ReviewLauncher {
  _FakeLauncher({this.available = true});

  final bool available;
  int requestCount = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<void> requestReview() async => requestCount++;
}

void main() {
  final now = DateTime(2026, 12, 8, 12);

  group('ReviewPromptPolicy', () {
    const policy = ReviewPromptPolicy();

    test('누적 3회 미만이면 요청하지 않는다', () {
      expect(
        policy.shouldRequest(mealRecordCount: 2, lastRequestedAt: null, now: now),
        isFalse,
      );
    });

    test('누적 3회 이상이고 요청한 적 없으면 요청한다', () {
      expect(
        policy.shouldRequest(mealRecordCount: 3, lastRequestedAt: null, now: now),
        isTrue,
      );
    });

    test('마지막 요청 후 120일이 지나지 않으면 요청하지 않는다', () {
      expect(
        policy.shouldRequest(
          mealRecordCount: 10,
          lastRequestedAt: now.subtract(const Duration(days: 119)),
          now: now,
        ),
        isFalse,
      );
    });

    test('마지막 요청 후 120일이 지나면 다시 요청한다', () {
      expect(
        policy.shouldRequest(
          mealRecordCount: 10,
          lastRequestedAt: now.subtract(const Duration(days: 120)),
          now: now,
        ),
        isTrue,
      );
    });
  });

  group('AppReviewPrompter.onMealRecorded', () {
    AppReviewPrompter prompter(_InMemoryStore store, _FakeLauncher launcher) =>
        AppReviewPrompter(store: store, launcher: launcher, clock: () => now);

    test('3번째 저장 직후 처음 요청하고 호출 시각을 기록한다', () async {
      final store = _InMemoryStore();
      final launcher = _FakeLauncher();
      final sut = prompter(store, launcher);

      expect(await sut.onMealRecorded('u1'), isFalse);
      expect(await sut.onMealRecorded('u1'), isFalse);
      expect(await sut.onMealRecorded('u1'), isTrue);

      expect(launcher.requestCount, 1);
      expect(store.requestedAt, now);
    });

    test('120일 안에는 다시 저장해도 요청하지 않는다', () async {
      final store = _InMemoryStore(
        count: 5,
        requestedAt: now.subtract(const Duration(days: 30)),
      );
      final launcher = _FakeLauncher();

      expect(await prompter(store, launcher).onMealRecorded('u1'), isFalse);
      expect(launcher.requestCount, 0);
    });

    test('리뷰 창을 쓸 수 없는 기기면 요청도 기록도 하지 않는다', () async {
      final store = _InMemoryStore(count: 2);
      final launcher = _FakeLauncher(available: false);

      expect(await prompter(store, launcher).onMealRecorded('u1'), isFalse);
      expect(launcher.requestCount, 0);
      expect(store.requestedAt, isNull);
    });

    test('userId가 비어 있으면 횟수를 세지 않는다', () async {
      final store = _InMemoryStore();

      expect(await prompter(store, _FakeLauncher()).onMealRecorded(''), isFalse);
      expect(store.count, 0);
    });
  });
}
