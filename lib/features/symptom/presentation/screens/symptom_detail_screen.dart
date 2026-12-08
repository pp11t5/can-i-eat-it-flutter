import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:can_i_eat_it/app/theme/app_colors.dart';
import 'package:can_i_eat_it/app/theme/app_icon_sizes.dart';
import 'package:can_i_eat_it/app/theme/app_icons.dart';
import 'package:can_i_eat_it/app/theme/app_spacing.dart';
import 'package:can_i_eat_it/app/theme/app_text_styles.dart';
import 'package:can_i_eat_it/app/widgets/app_button.dart';
import 'package:can_i_eat_it/app/widgets/app_icon.dart';
import 'package:can_i_eat_it/app/widgets/app_toast.dart';
import 'package:can_i_eat_it/app/widgets/category_icon.dart';
import 'package:can_i_eat_it/app/widgets/confirm_modal.dart';
import 'package:can_i_eat_it/app/widgets/global_loading.dart';
import 'package:can_i_eat_it/core/utils/kst_time.dart';
import 'package:can_i_eat_it/features/auth/presentation/providers/auth_providers.dart';
import 'package:can_i_eat_it/features/food_dictionary/presentation/controllers/dictionary_list_controller.dart';
import 'package:can_i_eat_it/features/home/data/home_providers.dart';
import 'package:can_i_eat_it/features/home_widget/data/home_widget_providers.dart';
import 'package:can_i_eat_it/features/meal_log/data/meal_log_providers.dart';
import 'package:can_i_eat_it/features/meal_log/domain/entities/symptom_state.dart';
import 'package:can_i_eat_it/features/symptom/domain/entities/symptom.dart';
import 'package:can_i_eat_it/features/symptom/presentation/providers/symptom_detail_controller.dart';
import 'package:can_i_eat_it/features/symptom/presentation/providers/symptom_write_controller.dart';
import 'package:can_i_eat_it/features/symptom/presentation/screens/symptom_meal_pick_screen.dart';
import 'package:can_i_eat_it/features/symptom/presentation/widgets/mood_face.dart';

// ---------------------------------------------------------------------------
// 요일 라벨
// ---------------------------------------------------------------------------

const _kWeekdays = ['월', '화', '수', '목', '금', '토', '일'];

// ---------------------------------------------------------------------------
// SymptomDetailScreen
// ---------------------------------------------------------------------------

/// 증상 상세 화면.
///
/// 라우트: /symptom/:symptomId (fullscreenDialog)
/// extra: int? afterMealMinutes (타임라인 탭 진입 시 전달, 직접 진입 시 null)
///
/// 데이터 갭:
/// - memo: 서버 응답에 없음 → 메모 섹션 미표시.
/// - afterMealMinutes: 서버 응답에 없음 → extra로만 헤더에 표시.
/// - linkedMeal 식사 시각(eatenAt): 서버 미제공 → 음식명만 표시.
class SymptomDetailScreen extends ConsumerWidget {
  const SymptomDetailScreen({
    super.key,
    required this.symptomId,
    this.afterMealMinutes,
  });

  final String symptomId;

  /// 타임라인 카드에서 진입 시 afterMealMinutes 를 extra 로 전달. 없으면 null.
  final int? afterMealMinutes;

  Future<void> _refreshDetail(WidgetRef ref) async {
    await ref.read(globalLoadingControllerProvider.notifier).run(() async {
      ref.invalidate(symptomDetailControllerProvider(symptomId));
      await ref.read(symptomDetailControllerProvider(symptomId).future);
    });
  }

  // -------------------------------------------------------------------------
  // KST 포맷 헬퍼
  // -------------------------------------------------------------------------

  /// ISO-8601 → "M월 D일 (요일) HH:mm"
  static String _formatOccurredAt(String isoString) {
    try {
      final dt = parseKst(isoString);
      final weekday = _kWeekdays[dt.weekday - 1];
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '${dt.month}월 ${dt.day}일 ($weekday) $h:$m';
    } catch (_) {
      return isoString;
    }
  }

  // -------------------------------------------------------------------------
  // 음식 연결
  // -------------------------------------------------------------------------

  /// 원인 식사 화면에서 고른 식사를 연결한다. 나머지 증상 값은 그대로 둔다.
  Future<void> _linkMeal(
    BuildContext context,
    WidgetRef ref,
    Symptom symptom,
  ) async {
    final result = await Navigator.of(context).push<MealPickResult?>(
      MaterialPageRoute(builder: (_) => const SymptomMealPickScreen()),
    );
    // 뒤로 가기(null)나 "선택 안 할래요"(cleared)는 연결이 없는 지금 상태와 같다.
    final mealRecordId = result?.mealRecordId;
    if (mealRecordId == null || !context.mounted) return;

    final formState = SymptomWriteFormState(
      mood: symptom.symptomState,
      symptomTypes: symptom.symptomTypes,
      occurredAt: parseKst(symptom.occurredAt),
      linkedMealId: mealRecordId,
      memo: symptom.memo ?? '',
    );
    final savedId = await ref.read(globalLoadingControllerProvider.notifier).run(
          () => ref
              .read(symptomWriteControllerProvider(symptomId).notifier)
              .submit(formState),
        );
    if (!context.mounted) return;
    if (savedId == null) {
      showAppToast(context, '음식을 연결하지 못했어요. 다시 시도해 주세요.');
      return;
    }
    await _refreshDetail(ref);
  }

  // -------------------------------------------------------------------------
  // 삭제
  // -------------------------------------------------------------------------

  Future<void> _showDeleteDialog(BuildContext context, WidgetRef ref) async {
    // Figma 1718:8508: 파괴적 액션을 de-emphasize — Primary(채움 green)=취소하기,
    // Secondary(빨강 텍스트)=삭제하기. 앱 전역 삭제 확인 패턴(showConfirmModal)과 일치.
    final action = await showConfirmModal(
      context,
      title: '기록을 삭제하시겠어요?',
      primaryLabel: '취소하기',
      primaryColor: AppColors.primary,
      secondaryLabel: '삭제하기',
      secondaryColor: AppColors.danger,
    );
    if (action != ConfirmModalAction.secondary) return;
    if (!context.mounted) return;

    try {
      await ref.read(globalLoadingControllerProvider.notifier).run(
            () => ref
                .read(symptomDetailControllerProvider(symptomId).notifier)
                .deleteSymptom(),
          );
      if (!context.mounted) return;
      ref.invalidate(timelineControllerProvider);
      ref.invalidate(monthlyControllerProvider);
      ref.invalidate(unrecordedMealCountProvider);
      // SAFE 도감 제거는 서버 delete 경로에서 수행.
      invalidateDictionaryCaches(ref.invalidate);
      scheduleHomeWidgetSync(ref.read(homeWidgetControllerProvider));
      showAppToast(context, '증상 기록을 삭제했어요.');
      context.pop();
    } catch (_) {
      if (!context.mounted) return;
      showAppToast(context, '삭제에 실패했어요. 다시 시도해 주세요.');
    }
  }

  // -------------------------------------------------------------------------
  // build
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(symptomDetailControllerProvider(symptomId));
    final sessionAsync = ref.watch(authControllerProvider);
    final displayName = sessionAsync.valueOrNull?.displayName ?? '회원';
    // 음식 연결 저장 중 autoDispose 컨트롤러가 해제되지 않도록 구독을 유지한다.
    ref.watch(symptomWriteControllerProvider(symptomId));

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(onClose: () => context.pop()),
            Expanded(
              child: detailAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                    strokeWidth: 2.5,
                  ),
                ),
                error: (err, _) => _ErrorView(
                  onRetry: () => ref.invalidate(
                    symptomDetailControllerProvider(symptomId),
                  ),
                ),
                data: (symptom) => _Body(
                  symptom: symptom,
                  // 타임라인 탭 진입(extra)이 없어도 서버 linkedMeal 값으로 표시.
                  afterMealMinutes:
                      afterMealMinutes ?? symptom.linkedMeal?.afterMealMinutes,
                  occurredAtLabel: _formatOccurredAt(symptom.occurredAt),
                  displayName: displayName,
                  onLinkMeal: () => _linkMeal(context, ref, symptom),
                ),
              ),
            ),
            if (detailAsync.hasValue)
              _BottomCta(
                onDelete: () => _showDeleteDialog(context, ref),
                onEdit: () async {
                  final symptom = detailAsync.value!;
                  final saved = await context.push<bool>(
                    '/symptom/record',
                    extra: symptom,
                  );
                  if (saved != true || !context.mounted) return;
                  // 전역 로딩 표시 후 상세 재조회 — 변경 사항이 반영될 때까지 차단.
                  await _refreshDetail(ref);
                },
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _TopBar
// ---------------------------------------------------------------------------

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 64,
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.surfaceBackground, width: 1),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 16,
            child: IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              visualDensity: VisualDensity.compact,
              icon: const AppIcon(
                AppIcons.close,
                size: AppIconSizes.s32,
                color: AppColors.textPrimary,
                semanticsLabel: '닫기',
              ),
              onPressed: onClose,
            ),
          ),
          Text(
            '증상 상세 정보',
            style: AppTextStyles.body1Medium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _Body
// ---------------------------------------------------------------------------

class _Body extends StatelessWidget {
  const _Body({
    required this.symptom,
    required this.afterMealMinutes,
    required this.occurredAtLabel,
    required this.displayName,
    required this.onLinkMeal,
  });

  final Symptom symptom;
  final int? afterMealMinutes;
  final String occurredAtLabel;
  final String displayName;
  final VoidCallback onLinkMeal;

  /// 증상 유형 → 한국어 join. 비어있으면 기본 문구.
  String get _symptomTypesLabel {
    if (symptom.symptomTypes.isEmpty) {
      return symptom.symptomState.noSymptomHeadline;
    }
    return symptom.symptomTypes.map((t) => t.label).join(', ');
  }

  /// 식사 대비 경과 분 라벨. 음수 → "식사 전 …", 그 외 "식후 …".
  String _afterMealLabel(int minutes) {
    if (minutes < 0) {
      return _formatRelativeMinutes(minutes.abs(), prefix: '식사 전');
    }
    return _formatRelativeMinutes(minutes, prefix: '식후');
  }

  String _formatRelativeMinutes(int minutes, {required String prefix}) {
    if (minutes < 60) return '$prefix $minutes분';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '$prefix $h시간' : '$prefix $h시간 $m분';
  }

  /// linkedMeal foods → 표시명.
  String _foodsLabel(SymptomLinkedMeal meal) {
    if (meal.foods.isEmpty) return '연결된 음식';
    final first = meal.foods.first.name;
    if (meal.foods.length == 1) return first;
    return '$first 외 ${meal.foods.length - 1}개';
  }

  @override
  Widget build(BuildContext context) {
    final afterMeal = afterMealMinutes;
    final subLabel = afterMeal != null
        ? '$occurredAtLabel · ${_afterMealLabel(afterMeal)}'
        : occurredAtLabel;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        16,
        AppSpacing.screenPadding,
        16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---------------------------------------------------------------
          // 헤더 (이모지 + 제목 + 부제)
          // ---------------------------------------------------------------
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              MoodFace(state: symptom.symptomState, size: 32),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _symptomTypesLabel,
                      style: AppTextStyles.header2Bold.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      subLabel,
                      style: AppTextStyles.body2Medium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.contentGap),

          // ---------------------------------------------------------------
          // "이 식사를 먹고 기록했어요" 섹션
          // ---------------------------------------------------------------
          Text(
            '이 식사를 먹고 기록했어요',
            style: AppTextStyles.body1Bold.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.itemGap),
          if (symptom.linkedMeal != null)
            _MealCard(
              foodsLabel: _foodsLabel(symptom.linkedMeal!),
              categoryCode: symptom.linkedMeal!.foods.isNotEmpty
                  ? symptom.linkedMeal!.foods.first.category
                  : null,
            )
          else
            _NoMealRow(onLink: onLinkMeal),

          // ---------------------------------------------------------------
          // 추가 메모 기록 (없어도 항상 표시: "메모가 없어요." + 0 / 200)
          // ---------------------------------------------------------------
          const SizedBox(height: AppSpacing.contentGap),
          Text(
            '추가 메모 기록',
            style: AppTextStyles.body1Bold.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.itemGap),
          _MemoCard(memo: symptom.memo),

          // ---------------------------------------------------------------
          // AI 분석 섹션 (analysis null 또는 빈 목록이면 숨김)
          // ---------------------------------------------------------------
          if (symptom.analysisItems.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.contentGap),
            _AnalysisSection(
              items: symptom.analysisItems,
              displayName: displayName,
            ),
          ],

          const SizedBox(height: 16),

          // ---------------------------------------------------------------
          // 면책 고지
          // ---------------------------------------------------------------
          Text(
            '구체적인 진단은 병원을 방문하여 의사와 상담하세요.',
            style: AppTextStyles.caption1Medium.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _MealCard
// ---------------------------------------------------------------------------

class _MealCard extends StatelessWidget {
  const _MealCard({
    required this.foodsLabel,
    required this.categoryCode,
  });

  final String foodsLabel;

  /// 서버 음식 카테고리 코드. null/미매핑 → CategoryIcon regular 폴백.
  final String? categoryCode;

  @override
  Widget build(BuildContext context) {
    // Figma 1324:13865: 흰 배경 + 연회색 테두리 카드(surfaceBackground 회색 fill 아님).
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(color: AppColors.borderCard),
      ),
      child: Row(
        children: [
          CategoryIcon(code: categoryCode, size: 32),
          const SizedBox(width: AppSpacing.itemGap),
          Expanded(
            child: Text(
              foodsLabel,
              style: AppTextStyles.body1Bold.copyWith(
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _MemoCard
// ---------------------------------------------------------------------------

class _MemoCard extends StatelessWidget {
  const _MemoCard({required this.memo});

  /// 추가 메모. null/빈 문자열이면 "메모가 없어요." 표시.
  final String? memo;

  static const int _maxLength = 200;

  @override
  Widget build(BuildContext context) {
    final text = memo ?? '';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(color: AppColors.borderCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text.isEmpty ? '메모가 없어요.' : text,
            style: AppTextStyles.body2Medium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.itemGap),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${text.characters.length} / $_maxLength',
              style: AppTextStyles.caption1Medium.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _NoMealRow
// ---------------------------------------------------------------------------

class _NoMealRow extends StatelessWidget {
  const _NoMealRow({this.onLink});

  final VoidCallback? onLink;

  @override
  Widget build(BuildContext context) {
    // Figma 554:7337: 흰 배경 + 연회색 테두리 카드(surfaceBackground 회색 fill 아님).
    return GestureDetector(
      onTap: onLink,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          border: Border.all(color: AppColors.borderCard),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '연결된 음식이 없어요',
                style: AppTextStyles.body2Medium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Text(
              '음식 연결하기',
              style: AppTextStyles.body2Medium.copyWith(
                color: AppColors.textStrong,
              ),
            ),
            const SizedBox(width: AppSpacing.itemGap),
            const AppIcon(
              AppIcons.chevronRight,
              size: AppIconSizes.s24,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _AnalysisSection
// ---------------------------------------------------------------------------

class _AnalysisSection extends StatelessWidget {
  const _AnalysisSection({required this.items, required this.displayName});

  final List<SymptomAnalysisItem> items;
  final String displayName;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.xs,
            horizontal: AppSpacing.itemGap,
          ),
          child: Row(
            children: [
              const _AiAnalysisBadge(),
              const SizedBox(width: AppSpacing.itemGap),
              Expanded(
                child: Text(
                  '$displayName 님을 위한 맞춤 분석이에요',
                  style: AppTextStyles.body1Bold.copyWith(
                    color: const Color(0xFF000000),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.itemGap),
        ...items.map((item) => _AnalysisCard(item: item)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// _AiAnalysisBadge — "AI 분석" 칩 (verdict_detail_card.dart AI칩 참고)
// ---------------------------------------------------------------------------

class _AiAnalysisBadge extends StatelessWidget {
  const _AiAnalysisBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.itemGap,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.aiAccentSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppIcon(AppIcons.sparkle, size: AppIconSizes.s16),
          const SizedBox(width: AppSpacing.xs),
          Text(
            'AI 분석',
            style: AppTextStyles.caption1Bold.copyWith(
              color: const Color(0xFF9747FF),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _AnalysisCard
// ---------------------------------------------------------------------------

class _AnalysisCard extends StatelessWidget {
  const _AnalysisCard({required this.item});

  final SymptomAnalysisItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      // 부모 Column 이 crossAxisAlignment.start 라 텍스트 폭만큼 줄어들던 것을 방지.
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSpacing.itemGap),
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: const Color(0xFFFEFEFE),
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.emphasis,
            style: AppTextStyles.body2Bold.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            item.body,
            style: AppTextStyles.body2Medium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _ErrorView
// ---------------------------------------------------------------------------

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '증상 정보를 불러오지 못했어요.',
            style: AppTextStyles.body2Regular.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.itemGap),
          TextButton(
            onPressed: onRetry,
            child: Text(
              '다시 시도',
              style: AppTextStyles.body2Medium.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _BottomCta
// ---------------------------------------------------------------------------

class _BottomCta extends StatelessWidget {
  const _BottomCta({required this.onDelete, required this.onEdit});

  final VoidCallback onDelete;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        0,
        AppSpacing.screenPadding,
        AppSpacing.contentGap,
      ),
      child: Row(
        children: [
          Expanded(
            child: AppButton.tertiary(
              label: '기록 삭제하기',
              onPressed: onDelete,
              isExpanded: true,
            ),
          ),
          const SizedBox(width: AppSpacing.itemGap),
          Expanded(
            child: ElevatedButton(
              onPressed: onEdit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.cardPadding,
                ),
                elevation: 0,
              ),
              child: Text(
                '수정하기',
                style: AppTextStyles.body1Bold.copyWith(
                  color: AppColors.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
