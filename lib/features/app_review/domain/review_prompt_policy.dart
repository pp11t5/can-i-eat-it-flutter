/// 앱 리뷰 요청 노출 기준.
///
/// - 신규 식사 기록이 누적 [minMealRecords]회 이상이어야 요청한다.
/// - 요청한 적이 있으면 마지막 요청일로부터 [cooldown]이 지나야 다시 요청한다.
///
/// 실제 리뷰 창 노출 여부는 OS가 결정하므로, 쿨다운은 노출·작성 여부와 무관하게
/// **요청을 호출한 시각** 기준으로 계산한다.
class ReviewPromptPolicy {
  const ReviewPromptPolicy({
    this.minMealRecords = 3,
    this.cooldown = const Duration(days: 120),
  });

  final int minMealRecords;
  final Duration cooldown;

  bool shouldRequest({
    required int mealRecordCount,
    required DateTime? lastRequestedAt,
    required DateTime now,
  }) {
    if (mealRecordCount < minMealRecords) return false;
    if (lastRequestedAt == null) return true;
    return now.difference(lastRequestedAt) >= cooldown;
  }
}
