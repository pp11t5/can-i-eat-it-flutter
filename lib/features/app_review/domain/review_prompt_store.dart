/// 앱 리뷰 요청 기준을 판단하기 위한 계정별 기록 저장소.
abstract interface class ReviewPromptStore {
  /// 신규 식사 기록 횟수를 1 늘리고, 늘린 뒤의 누적 횟수를 반환한다.
  Future<int> incrementMealRecordCount(String userId);

  /// 마지막으로 리뷰 창을 요청한 시각. 요청한 적이 없으면 null.
  Future<DateTime?> lastRequestedAt(String userId);

  Future<void> saveRequestedAt(String userId, DateTime requestedAt);
}
