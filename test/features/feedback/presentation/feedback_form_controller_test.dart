import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:can_i_eat_it/core/error/failure.dart';
import 'package:can_i_eat_it/core/monitoring/error_reporter.dart';
import 'package:can_i_eat_it/features/feedback/data/feedback_providers.dart';
import 'package:can_i_eat_it/features/feedback/data/sources/feedback_image_picker.dart';
import 'package:can_i_eat_it/features/feedback/domain/entities/feedback.dart';
import 'package:can_i_eat_it/features/feedback/domain/repositories/feedback_repository.dart';
import 'package:can_i_eat_it/features/feedback/presentation/providers/feedback_form_controller.dart';

class _FakeRepository implements FeedbackRepository {
  final submissions = <FeedbackSubmission>[];
  bool fail = false;

  @override
  Future<void> submit(FeedbackSubmission submission) async {
    if (fail) throw const NetworkFailure();
    submissions.add(submission);
  }
}

class _FakeErrorReporter implements ErrorReporter {
  final records = <({Object error, String reason})>[];

  @override
  void recordNonFatal(
    Object error,
    StackTrace stack, {
    required String reason,
  }) =>
      records.add((error: error, reason: reason));
}

class _FakePicker implements FeedbackImagePicker {
  _FakePicker(this.result);

  final List<String> result;
  final limits = <int>[];

  @override
  Future<List<String>> pick({required int limit}) async {
    limits.add(limit);
    return result;
  }
}

void main() {
  late _FakeRepository repository;
  late _FakePicker picker;
  late _FakeErrorReporter errorReporter;
  late ProviderContainer container;

  FeedbackFormController form() =>
      container.read(feedbackFormControllerProvider.notifier);
  FeedbackFormState state() => container.read(feedbackFormControllerProvider);

  setUp(() {
    repository = _FakeRepository();
    picker = _FakePicker(['/a.jpg', '/b.jpg']);
    errorReporter = _FakeErrorReporter();
    container = ProviderContainer(
      overrides: [
        feedbackRepositoryProvider.overrideWithValue(repository),
        feedbackImagePickerProvider.overrideWithValue(picker),
        errorReporterProvider.overrideWithValue(errorReporter),
      ],
    );
    // autoDispose provider가 테스트 중 해제되지 않게 구독을 유지한다.
    container.listen(feedbackFormControllerProvider, (_, __) {});
  });

  tearDown(() => container.dispose());

  group('canSubmit', () {
    test('의견 내용이 비어 있으면 제출할 수 없다', () {
      form().updateContent('   ');
      expect(state().canSubmit, isFalse);
    });

    test('기능 제안은 의견 내용만 있으면 제출할 수 있다', () {
      form().updateContent('다크 모드가 있으면 좋겠어요');
      expect(state().canSubmit, isTrue);
    });

    test('오류 신고는 사진이 있어야 제출할 수 있다', () async {
      form()
        ..selectType(FeedbackType.bug)
        ..updateContent('앱이 꺼져요');
      expect(state().canSubmit, isFalse);

      await form().pickImages();
      expect(state().canSubmit, isTrue);
    });
  });

  group('pickImages', () {
    test('남은 장수만큼만 요청하고 최대 3장까지 붙인다', () async {
      await form().pickImages();
      expect(picker.limits.last, 3);

      await form().pickImages();
      expect(picker.limits.last, 1);
      expect(state().imagePaths, ['/a.jpg', '/b.jpg', '/a.jpg']);
      expect(state().canAddImage, isFalse);
    });

    test('사진을 삭제하면 목록에서 빠진다', () async {
      await form().pickImages();
      form().removeImage('/a.jpg');
      expect(state().imagePaths, ['/b.jpg']);
    });
  });

  group('submit', () {
    test('입력값을 담아 제출하고 이메일은 앞뒤 공백을 지운다', () async {
      form()
        ..updateContent('의견')
        ..updateEmail(' me@example.com ');

      expect(await form().submit(), FeedbackSubmitResult.success);
      expect(
        repository.submissions.single,
        const FeedbackSubmission(
          type: FeedbackType.feature,
          content: '의견',
          email: 'me@example.com',
        ),
      );
    });

    test('오류 신고가 아니면 사진을 보내지 않는다', () async {
      form()
        ..selectType(FeedbackType.bug)
        ..updateContent('의견');
      await form().pickImages();
      form().selectType(FeedbackType.other);

      await form().submit();
      expect(repository.submissions.single.imagePaths, isEmpty);
    });

    test('이메일 형식이 틀리면 제출하지 않고 오류를 표시한다', () async {
      form()
        ..updateContent('의견')
        ..updateEmail('not-an-email');

      expect(await form().submit(), FeedbackSubmitResult.invalidEmail);
      expect(state().showEmailError, isTrue);
      expect(repository.submissions, isEmpty);

      form().updateEmail('me@example.com');
      expect(state().showEmailError, isFalse);
    });

    test('실패하면 입력값을 유지한다', () async {
      repository.fail = true;
      form().updateContent('의견');

      expect(await form().submit(), FeedbackSubmitResult.failed);
      expect(state().content, '의견');
      expect(state().isSubmitting, isFalse);
    });

    test('실패하면 유형과 원인만 기록하고 입력값은 남기지 않는다', () async {
      repository.fail = true;
      form()
        ..updateContent('비밀 의견')
        ..updateEmail('me@example.com');

      await form().submit();

      final record = errorReporter.records.single;
      expect(record.reason, 'feedback.submit.feature');
      expect(record.error, 'NetworkFailure: 네트워크 오류가 발생했어요.');
      expect('$record', isNot(contains('비밀 의견')));
      expect('$record', isNot(contains('me@example.com')));
    });

    test('reset은 입력을 처음 상태로 되돌린다', () async {
      form()
        ..selectType(FeedbackType.bug)
        ..updateContent('의견');
      await form().pickImages();

      form().reset();
      expect(state(), const FeedbackFormState());
    });
  });
}
