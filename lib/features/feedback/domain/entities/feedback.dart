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
  static const int emailMaxLength = 254;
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

const _emailAtom = r"[A-Za-z0-9!#$%&'*+/=?^_`{|}~\u0080-\uFFFF-]+";
const _emailDomainLabel =
    r'[A-Za-z0-9\u0080-\uFFFF](?:[A-Za-z0-9\u0080-\uFFFF-]*[A-Za-z0-9\u0080-\uFFFF])?';
final _emailPattern = RegExp(
  '^$_emailAtom(?:\\.$_emailAtom)*@$_emailDomainLabel(?:\\.$_emailDomainLabel)+\$',
);

/// 답변받을 이메일 형식 검사.
///
/// 서버 검증(`@Email`, 최대 254자)에서 거절될 주소를 제출 전에 걸러낸다.
bool isValidFeedbackEmail(String email) =>
    email.length <= FeedbackLimits.emailMaxLength &&
    _emailPattern.hasMatch(email);
