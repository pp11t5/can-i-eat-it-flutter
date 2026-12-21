import 'package:can_i_eat_it/features/feedback/domain/entities/feedback.dart';

/// 의견 보내기 저장소 인터페이스.
///
/// - 실 구현: [FeedbackRepositoryImpl] (`/inquiries`).
abstract interface class FeedbackRepository {
  /// 의견을 제출한다. 오류 신고면 사진을 먼저 업로드한 뒤 접수한다.
  Future<void> submit(FeedbackSubmission submission);
}
