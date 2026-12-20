import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:can_i_eat_it/app/widgets/app_toast.dart';
import 'package:can_i_eat_it/core/analytics/analytics_event.dart';
import 'package:can_i_eat_it/core/analytics/analytics_providers.dart';
import 'package:can_i_eat_it/core/analytics/funnel_once_store.dart';
import 'package:can_i_eat_it/features/app_review/data/app_review_providers.dart';
import 'package:can_i_eat_it/features/food_check/domain/entities/eat_verdict.dart';
import 'package:can_i_eat_it/features/food_check/presentation/models/verdict_args.dart';
import 'package:can_i_eat_it/features/food_check/presentation/providers/add_to_diet_handler_provider.dart';
import 'package:can_i_eat_it/features/food_dictionary/presentation/controllers/dictionary_list_controller.dart';
import 'package:can_i_eat_it/features/home/data/home_providers.dart';
import 'package:can_i_eat_it/features/home_widget/data/home_widget_providers.dart';
import 'package:can_i_eat_it/features/meal_log/data/meal_log_providers.dart';

/// Riverpod [Provider] 기반 핸들러 — app 레이어 override 전용.
///
/// [addToDietHandlerProvider]를 override할 때 이 provider의 값을 사용한다.
/// WidgetRef 대신 Ref를 사용하기 위해 별도 구현.
AddToDietHandler makeHandlerFromRef(Ref ref) {
  return (BuildContext context, EatVerdict verdict,
      MealRecordContext ctx) async {
    final repo = ref.read(mealRepositoryProvider);
    final isNewMeal = ctx.mealRecordId == null;

    Future<void> logFailure(String reason) {
      return ref.read(analyticsServiceProvider).logEvent(
        AnalyticsEvent.mealRecordFailed.eventName,
        params: {
          'reason': reason,
          'is_new_meal': isNewMeal ? 1 : 0,
        },
      );
    }

    var saved = false;
    try {
      // grade 미전송 — 서버가 analysis 를 계산한다(F-10).
      // foodExternalId 有 → by-id / null → by-text(자유 입력 음식명).
      if (verdict.foodExternalId != null) {
        await repo.appendFood(
          foodExternalId: verdict.foodExternalId!,
          eatenAt: ctx.eatenAt,
          mealRecordId: ctx.mealRecordId,
        );
      } else {
        final trimmedName = verdict.foodName.trim();
        if (trimmedName.isEmpty) {
          // 빈 이름 음식 기록 금지(의료성 — 이름 없는 식사 기록은 판정 근거를
          // 남기지 못한다, pr-review 소소 수정 ③). 방어적으로 스킵하고 실패 토스트.
          await logFailure('empty_name');
          if (context.mounted) {
            await showAppToast(context, '식사 기록에 실패했어요. 다시 시도해주세요.');
          }
          return;
        }
        await repo.appendFoodByText(
          foodTextInput: trimmedName,
          eatenAt: ctx.eatenAt,
          mealRecordId: ctx.mealRecordId,
        );
      }
      saved = true;

      // 신규 식사만. first_meal_recorded 는 식사 기록 이벤트(매번).
      // 이 계정의 첫 신규 식사만 account_first_meal_recorded.
      if (ctx.mealRecordId == null) {
        final analytics = ref.read(analyticsServiceProvider);
        await analytics.logFunnel(FunnelEvent.firstMealRecorded);
        if (await claimFunnelOnce(ref, FunnelEvent.accountFirstMealRecorded)) {
          await analytics.logFunnel(FunnelEvent.accountFirstMealRecorded);
        }
      }

      // 식사 데이터를 소비하는 화면의 캐시를 모두 무효화한다.
      // CAUTION/RISK 도감은 식사 저장 시 서버가 upsert한다.
      final dateKey = DateTime(
        ctx.eatenAt.year,
        ctx.eatenAt.month,
        ctx.eatenAt.day,
      );
      ref.invalidate(timelineControllerProvider(dateKey));
      ref.invalidate(monthlyControllerProvider);
      ref.invalidate(recentMealsProvider);
      ref.invalidate(unrecordedMealCountProvider);
      invalidateDictionaryCaches(ref.invalidate);
      scheduleHomeWidgetSync(ref.read(homeWidgetControllerProvider));

      final message = ctx.mealRecordId != null
          ? '현재 식사에 음식을 추가했어요.'
          : '식사를 기록했어요. 식후 2시간 뒤 증상 기록 알림을 보내드릴게요.';

      // 토스트를 먼저 올린 뒤 모달 스택을 비운다(루트 Overlay 유지).
      if (context.mounted) {
        await showAppToast(context, message);
      }

      // /check · /verdict(유사 음식 포함) · /meal/record 등 fullscreen 모달만 전부 pop.
      // 셸 탭은 유지 → 홈에서 시작했으면 홈, 타임라인에서 시작했으면 타임라인.
      // (고정 횟수 pop / go('/') 는 검색 잔류·탭 강제 전환 버그)
      if (context.mounted) {
        final router = GoRouter.of(context);
        while (router.canPop()) {
          router.pop();
        }
      }

      // 화면 정리가 끝난 뒤 요청해야 리뷰 창이 닫히는 모달 위에 뜨지 않는다.
      if (isNewMeal) unawaited(requestAppReviewAfterMealRecorded(ref));
    } catch (_) {
      if (!saved) await logFailure('request_failed');
      if (context.mounted) {
        await showAppToast(context, '식사 기록에 실패했어요. 다시 시도해주세요.');
      }
    }
  };
}
