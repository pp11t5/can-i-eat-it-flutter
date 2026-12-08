import 'package:freezed_annotation/freezed_annotation.dart';

part 'feedback.freezed.dart';

/// 의견 유형.
enum FeedbackType {
  feature,
  bug,
  other;

  /// 오류 신고는 오류 화면 사진이 필수다.
  bool get requiresImage => this == FeedbackType.bug;
}

/// 의견 입력 제한.
abstract final class FeedbackLimits {
  static const int contentMaxLength = 200;
  static const int maxImages = 3;
}

/// 제출할 의견.
///
/// [imagePaths]는 기기 내 사진 파일 경로이며 [FeedbackType.bug]일 때만 전송한다.
@freezed
abstract class FeedbackSubmission with _$FeedbackSubmission {
  const factory FeedbackSubmission({
    required FeedbackType type,
    required String content,
    String? email,
    @Default(<String>[]) List<String> imagePaths,
  }) = _FeedbackSubmission;
}

final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

/// 답변받을 이메일 형식 검사.
bool isValidFeedbackEmail(String email) => _emailPattern.hasMatch(email);
