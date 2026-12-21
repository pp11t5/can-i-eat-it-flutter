import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:can_i_eat_it/core/error/failure.dart';
import 'package:can_i_eat_it/core/monitoring/error_reporter.dart';
import 'package:can_i_eat_it/features/feedback/data/feedback_providers.dart';
import 'package:can_i_eat_it/features/feedback/domain/entities/feedback.dart';

part 'feedback_form_controller.freezed.dart';
part 'feedback_form_controller.g.dart';

/// [FeedbackFormController.submit] 결과.
enum FeedbackSubmitResult { success, invalidEmail, failed }

/// 의견 보내기 입력 상태.
@freezed
abstract class FeedbackFormState with _$FeedbackFormState {
  const FeedbackFormState._();

  const factory FeedbackFormState({
    @Default(FeedbackType.feature) FeedbackType type,
    @Default('') String content,
    @Default('') String email,
    @Default(<String>[]) List<String> imagePaths,
    @Default(false) bool isSubmitting,

    /// 제출을 시도했는데 이메일 형식이 틀렸을 때 true. 이메일을 고치면 해제.
    @Default(false) bool showEmailError,
  }) = _FeedbackFormState;

  /// 이메일은 선택 입력 — 비어 있거나 형식이 맞으면 유효.
  bool get isEmailValid {
    final trimmed = email.trim();
    return trimmed.isEmpty || isValidFeedbackEmail(trimmed);
  }

  bool get canAddImage => imagePaths.length < FeedbackLimits.maxImages;

  /// 필수 항목이 채워졌는지. 이메일 형식은 입력 중 경고를 피하려고 제출 시 검사한다.
  bool get canSubmit =>
      !isSubmitting &&
      content.trim().isNotEmpty &&
      (!type.requiresImage || imagePaths.isNotEmpty);
}

/// 의견 보내기 화면 컨트롤러.
@riverpod
class FeedbackFormController extends _$FeedbackFormController {
  @override
  FeedbackFormState build() => const FeedbackFormState();

  void selectType(FeedbackType type) => state = state.copyWith(type: type);

  void updateContent(String content) =>
      state = state.copyWith(content: content);

  void updateEmail(String email) =>
      state = state.copyWith(email: email, showEmailError: false);

  /// 앨범에서 남은 장수만큼 사진을 골라 붙인다.
  Future<void> pickImages() async {
    if (!state.canAddImage) return;
    final remaining = FeedbackLimits.maxImages - state.imagePaths.length;
    final picked =
        await ref.read(feedbackImagePickerProvider).pick(limit: remaining);
    if (picked.isEmpty) return;
    state = state.copyWith(
      imagePaths: [...state.imagePaths, ...picked.take(remaining)],
    );
  }

  void removeImage(String path) => state = state.copyWith(
        imagePaths: [...state.imagePaths]..remove(path),
      );

  /// 의견을 제출한다. 실패하면 입력값을 그대로 둔다.
  Future<FeedbackSubmitResult> submit() async {
    if (!state.canSubmit) return FeedbackSubmitResult.failed;
    if (!state.isEmailValid) {
      state = state.copyWith(showEmailError: true);
      return FeedbackSubmitResult.invalidEmail;
    }
    state = state.copyWith(isSubmitting: true);
    final type = state.type;
    final errorReporter = ref.read(errorReporterProvider);
    try {
      final email = state.email.trim();
      await ref.read(feedbackRepositoryProvider).submit(
            FeedbackSubmission(
              type: type,
              content: state.content,
              email: email.isEmpty ? null : email,
              imagePaths: type.requiresImage ? state.imagePaths : const [],
            ),
          );
      return FeedbackSubmitResult.success;
    } catch (e, st) {
      errorReporter.recordNonFatal(
        // Failure는 toString이 없어 그대로 넘기면 원인이 남지 않는다.
        e is Failure ? '${e.runtimeType}: ${e.message}' : e,
        st,
        reason: 'feedback.submit.${type.name}',
      );
      return FeedbackSubmitResult.failed;
    } finally {
      state = state.copyWith(isSubmitting: false);
    }
  }

  /// "계속 작성" — 입력을 처음 상태로 되돌린다.
  void reset() => state = const FeedbackFormState();
}
