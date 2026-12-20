import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:can_i_eat_it/core/monitoring/error_reporter.dart';
import 'package:can_i_eat_it/features/app_review/data/in_app_review_launcher.dart';
import 'package:can_i_eat_it/features/app_review/data/secure_storage_review_prompt_store.dart';
import 'package:can_i_eat_it/features/app_review/domain/app_review_prompter.dart';
import 'package:can_i_eat_it/features/auth/presentation/providers/auth_providers.dart';

part 'app_review_providers.g.dart';

/// 테스트: `appReviewPrompterProvider.overrideWithValue(AppReviewPrompter(...))`.
@Riverpod(keepAlive: true)
AppReviewPrompter appReviewPrompter(Ref ref) => AppReviewPrompter(
      store: SecureStorageReviewPromptStore(),
      launcher: InAppReviewLauncher(),
    );

/// 신규 식사 기록 저장 직후 호출한다. 조건을 만족하면 OS 리뷰 창을 요청한다.
///
/// 리뷰 요청 실패가 식사 기록 흐름을 막지 않도록 예외를 삼키고 리포트만 남긴다.
Future<void> requestAppReviewAfterMealRecorded(Ref ref) async {
  try {
    final userId = ref.read(authControllerProvider).valueOrNull?.userId;
    if (userId == null) return;
    await ref.read(appReviewPrompterProvider).onMealRecorded(userId);
  } catch (e, st) {
    ref.read(errorReporterProvider).recordNonFatal(
          e,
          st,
          reason: 'app_review.request_after_meal_recorded',
        );
  }
}
