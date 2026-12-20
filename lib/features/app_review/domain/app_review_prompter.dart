import 'package:can_i_eat_it/features/app_review/domain/review_launcher.dart';
import 'package:can_i_eat_it/features/app_review/domain/review_prompt_policy.dart';
import 'package:can_i_eat_it/features/app_review/domain/review_prompt_store.dart';

/// 신규 식사 기록 저장 직후 앱 리뷰 창을 요청할지 결정하고 요청한다.
class AppReviewPrompter {
  AppReviewPrompter({
    required ReviewPromptStore store,
    required ReviewLauncher launcher,
    ReviewPromptPolicy policy = const ReviewPromptPolicy(),
    DateTime Function()? clock,
  })  : _store = store,
        _launcher = launcher,
        _policy = policy,
        _clock = clock ?? DateTime.now;

  final ReviewPromptStore _store;
  final ReviewLauncher _launcher;
  final ReviewPromptPolicy _policy;
  final DateTime Function() _clock;

  /// 신규 식사 기록을 저장한 직후 호출한다. 리뷰 창을 요청했으면 true.
  Future<bool> onMealRecorded(String userId) async {
    if (userId.isEmpty) return false;

    final count = await _store.incrementMealRecordCount(userId);
    final now = _clock();
    final shouldRequest = _policy.shouldRequest(
      mealRecordCount: count,
      lastRequestedAt: await _store.lastRequestedAt(userId),
      now: now,
    );
    if (!shouldRequest || !await _launcher.isAvailable()) return false;

    // 표시 여부와 무관하게 호출 시각 기준으로 쿨다운을 계산하므로 먼저 기록한다.
    await _store.saveRequestedAt(userId, now);
    await _launcher.requestReview();
    return true;
  }
}
