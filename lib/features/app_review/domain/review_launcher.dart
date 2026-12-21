/// OS 기본 리뷰 창 요청 포트.
abstract interface class ReviewLauncher {
  /// 이 기기에서 리뷰 창을 요청할 수 있으면 true.
  Future<bool> isAvailable();

  /// 리뷰 창을 요청한다. 실제로 표시되는지는 OS가 결정한다.
  Future<void> requestReview();
}
