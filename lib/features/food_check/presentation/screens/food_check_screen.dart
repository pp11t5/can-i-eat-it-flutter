import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import 'package:can_i_eat_it/app/theme/app_colors.dart';
import 'package:can_i_eat_it/app/theme/app_icon_sizes.dart';
import 'package:can_i_eat_it/app/theme/app_icons.dart';
import 'package:can_i_eat_it/app/theme/app_spacing.dart';
import 'package:can_i_eat_it/app/theme/app_text_styles.dart';
import 'package:can_i_eat_it/app/widgets/app_icon.dart';
import 'package:can_i_eat_it/app/widgets/category_icon.dart';
import 'package:can_i_eat_it/core/analytics/analytics_event.dart';
import 'package:can_i_eat_it/core/analytics/analytics_providers.dart';
import 'package:can_i_eat_it/features/food_check/data/food_check_providers.dart';
import 'package:can_i_eat_it/features/food_check/data/recent_food_providers.dart';
import 'package:can_i_eat_it/features/food_check/domain/entities/food_search_result.dart';
import 'package:can_i_eat_it/features/food_check/domain/entities/food_summary.dart';
import 'package:can_i_eat_it/features/food_check/domain/entities/recent_food.dart';
import 'package:can_i_eat_it/features/food_check/presentation/models/verdict_args.dart';
import 'package:can_i_eat_it/features/food_check/presentation/widgets/clear_search_history_dialog.dart';

/// 음식 검색 진입 화면 (Figma 554:5328 / 554:5329 / 554:5322).
///
/// W3 범위:
/// - 디바운스(1초)+Submit 검색 → 결과 패널(FoodSummary 리스트)
/// - 결과 셀 탭 → 판정 화면 present-modal
/// - 매칭 없음 → raw text 직접 분석 진입 (Figma 365-1849)
/// - 최근검색 RecentFood 엔티티 기반 (String 기반 SearchHistoryRepository 흡수)
///
/// [recordContext]: 식사 기록 흐름에서 진입 시 전달 (FAB→시간선택→검색). null이면 단순 판정.
class FoodCheckScreen extends ConsumerStatefulWidget {
  const FoodCheckScreen({super.key, this.recordContext, this.initialQuery});

  /// 식사 기록 컨텍스트. null이면 단순 판정 흐름.
  final MealRecordContext? recordContext;

  /// 홈 인기 검색어 등 외부 진입 시 자동으로 조회할 초기 검색어.
  final String? initialQuery;

  @override
  ConsumerState<FoodCheckScreen> createState() => _FoodCheckScreenState();
}

class _FoodCheckScreenState extends ConsumerState<FoodCheckScreen> {
  final TextEditingController _textController = TextEditingController();
  Timer? _debounce;

  /// 현재 검색 쿼리 (디바운스 후 갱신).
  String _query = '';

  /// 검색 결과 로딩 중 여부.
  bool _searchLoading = false;

  /// 검색 결과. null = 결과 패널 미표시(초기/입력 없음).
  FoodSearchResult? _searchResult;

  /// 검색 에러 메시지. null = 에러 없음.
  String? _searchError;

  /// 판정 화면 진입 in-flight 가드 (다중 탭 중복 push 방지).
  bool _navigating = false;

  /// 이 화면 인스턴스에서 search_screen_viewed 를 1회만 보낸다.
  bool _loggedSearchEntry = false;

  @override
  void initState() {
    super.initState();
    final initialQuery = widget.initialQuery?.trim();
    if (initialQuery == null || initialQuery.isEmpty) return;

    _textController.text = initialQuery;
    _query = initialQuery;
    _searchLoading = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _runSearch(initialQuery);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _textController.dispose();
    super.dispose();
  }

  void _handleClose() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  /// 텍스트 필드 변경 핸들러 — 디바운스 1초 후 검색 실행.
  void _onTextChanged(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _query = '';
        _searchResult = null;
        _searchError = null;
        _searchLoading = false;
      });
      return;
    }
    setState(() {
      _searchLoading = true;
      _searchError = null;
    });
    _debounce = Timer(const Duration(seconds: 1), () => _runSearch(trimmed));
  }

  /// Submit(엔터) 핸들러 — 디바운스 취소 후 즉시 검색.
  void _onSubmit(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    _runSearch(trimmed);
  }

  /// 최근 검색어 탭 핸들러 — 검색어를 반영하고 즉시 다시 검색한다.
  void _onRecentSearchTap(String query) {
    _debounce?.cancel();
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    _textController.text = trimmed;
    _runSearch(trimmed);
  }

  Future<void> _runSearch(String q) async {
    if (!mounted) return;
    setState(() {
      _query = q;
      _searchLoading = true;
      _searchError = null;
    });
    try {
      final result = await ref.read(foodRepositoryProvider).search(q);
      // staleness 가드: 응답 도착 사이 더 최신 쿼리가 시작됐으면 덮어쓰지 않는다.
      if (!mounted || _query != q) return;
      setState(() {
        _searchResult = result;
        _searchLoading = false;
      });
    } catch (_) {
      if (!mounted || _query != q) return;
      setState(() {
        _searchResult = null;
        _searchError = '검색 중 오류가 발생했어요.';
        _searchLoading = false;
      });
    }
  }

  /// 검색 결과 항목 탭 핸들러.
  ///
  /// 판정 화면을 present-modal로 연다 (go_router /verdict).
  Future<void> _onResultTap(FoodSummary food) async {
    // in-flight 가드: 다른 셀 탭으로 /verdict 중복 push 방지.
    if (_navigating) return;
    _navigating = true;
    try {
      if (!mounted) return;
      // 판정 화면 present-modal — by-id 진입 (externalId 보유)
      // await: 화면이 닫힐 때까지 가드 유지 (미대기 시 즉시 해제되어 중복 push)
      await _pushVerdict(
        VerdictArgs(
          externalId: food.externalId,
          text: food.name,
          recordContext: widget.recordContext,
        ),
      );
    } finally {
      _navigating = false;
    }
  }

  /// 매칭 없음 → raw text 직접 분석 진입 (by-text).
  ///
  Future<void> _onDirectAnalyze() async {
    if (_navigating) return;
    final q = _query.trim();
    if (q.isEmpty) return;
    _navigating = true;
    try {
      await _pushVerdict(
        VerdictArgs(text: q, recordContext: widget.recordContext),
      );
    } finally {
      _navigating = false;
    }
  }

  /// 판정 화면을 연다. 검색창 포커스를 먼저 해제한다.
  ///
  /// 포커스가 남아 있으면 판정 화면 위 화면에서 뒤로 제스처(Android 예측형
  /// 뒤로·iOS 스와이프)로 돌아올 때 포커스가 검색창으로 복원돼 판정 화면
  /// 위에 키보드가 올라온다 (#275).
  Future<void> _pushVerdict(VerdictArgs args) {
    FocusManager.instance.primaryFocus?.unfocus();
    return context.push('/verdict', extra: args);
  }

  @override
  Widget build(BuildContext context) {
    if (!_loggedSearchEntry) {
      _loggedSearchEntry = true;
      unawaited(
        ref.read(analyticsServiceProvider).logEvent(
          AnalyticsEvent.searchScreenViewed.eventName,
          params: {
            'from_meal_record': widget.recordContext != null ? 1 : 0,
          },
        ),
      );
    }
    final bool showResults = _query.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TopBar(
              controller: _textController,
              onClose: _handleClose,
              // Figma 1398:16659: 식사기록 흐름(시간선택→검색) 진입이면 leading이
              // 뒤로(chevron) — pop 시 시간선택 화면으로 복귀(선택시간 보존).
              leadingIsBack: widget.recordContext != null,
              onChanged: _onTextChanged,
              onSubmit: _onSubmit,
            ),
            Expanded(
              child: showResults
                  ? _SearchResultPanel(
                      query: _query,
                      loading: _searchLoading,
                      result: _searchResult,
                      error: _searchError,
                      onTap: _onResultTap,
                      onDirectAnalyze: _onDirectAnalyze,
                    )
                  : _HistoryContent(
                      ref: ref,
                      onRecentSearchTap: _onRecentSearchTap,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// TopBar
// ---------------------------------------------------------------------------

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.controller,
    required this.onClose,
    required this.onChanged,
    required this.onSubmit,
    this.leadingIsBack = false,
  });

  final TextEditingController controller;
  final VoidCallback onClose;

  /// true면 leading을 뒤로(chevron)로, false면 닫기(X)로 렌더.
  final bool leadingIsBack;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmit;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
        child: Row(
          children: [
            // 뒤로(chevron) 또는 닫기(X) — 진입 흐름에 따라 결정.
            GestureDetector(
              onTap: onClose,
              behavior: HitTestBehavior.opaque,
              child: SvgPicture.asset(
                leadingIsBack
                    ? 'assets/figma_extracted/chevron_left.svg'
                    : 'assets/figma_extracted/icon_close.svg',
                width: 32,
                height: 32,
                colorFilter: const ColorFilter.mode(
                  AppColors.textPrimary,
                  BlendMode.srcIn,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.itemGap),
            // 검색 필드 — 가로 나머지 공간 전부.
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                onSubmitted: onSubmit,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: '음식을 검색해주세요',
                  hintStyle: AppTextStyles.body1Medium.copyWith(
                    color: AppColors.textTertiary,
                  ),
                  filled: true,
                  fillColor: AppColors.surfaceMuted,
                  contentPadding: const EdgeInsets.all(AppSpacing.cardPadding),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                    borderSide: BorderSide.none,
                  ),
                ),
                style: AppTextStyles.body1Medium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 검색 결과 패널 (Figma 554:5322)
// ---------------------------------------------------------------------------

class _SearchResultPanel extends StatelessWidget {
  const _SearchResultPanel({
    required this.query,
    required this.loading,
    required this.result,
    required this.error,
    required this.onTap,
    required this.onDirectAnalyze,
  });

  final String query;
  final bool loading;
  final FoodSearchResult? result;
  final String? error;
  final Future<void> Function(FoodSummary) onTap;
  final VoidCallback onDirectAnalyze;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null) {
      return _SearchErrorState(
        message: error!,
        query: query,
        onDirectAnalyze: onDirectAnalyze,
      );
    }
    final searchResult = result;
    final foods = searchResult?.foods ?? const <FoodSummary>[];
    return _ResultList(
      query: query,
      items: foods,
      showDirectAnalyze: searchResult?.hasExactMatch == false,
      onTap: onTap,
      onDirectAnalyze: onDirectAnalyze,
    );
  }
}

/// 검색 결과 카드 리스트와, 정확 일치가 없을 때의 직접분석 CTA.
class _ResultList extends StatelessWidget {
  const _ResultList({
    required this.query,
    required this.items,
    required this.showDirectAnalyze,
    required this.onTap,
    required this.onDirectAnalyze,
  });

  final String query;
  final List<FoodSummary> items;
  final bool showDirectAnalyze;
  final Future<void> Function(FoodSummary) onTap;
  final VoidCallback onDirectAnalyze;

  @override
  Widget build(BuildContext context) {
    final itemCount = 1 + items.length + (showDirectAnalyze ? 1 : 0);

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.itemGap,
        AppSpacing.screenPadding,
        AppSpacing.screenPadding,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        // 0: 헤더
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(
              bottom: AppSpacing.itemGap,
            ),
            child: Text(
              '검색 결과',
              style: AppTextStyles.body1Medium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          );
        }
        // 1 ~ items.length: 결과 카드
        if (index <= items.length) {
          final food = items[index - 1];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _ResultCard(food: food, onTap: () => onTap(food)),
          );
        }
        // 마지막: 직접분석 CTA 카드 (hasExactMatch=false일 때만).
        return _DirectAnalyzeCta(
          query: query,
          onTap: onDirectAnalyze,
        );
      },
    );
  }
}

/// 검색 결과 단일 카드 (Figma 554-5322 결과 항목).
///
/// - 흰 배경, borderCard(#EDEDF5) 1px 테두리, radius 8, 내부 패딩 16
/// - 좌측 음식 카테고리 leading 아이콘 (미지원 카테고리는 regular 폴백)
/// - 이름 body1Bold/textPrimary
/// - chevron 없음, category 서브텍스트 없음
class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.food, required this.onTap});

  final FoodSummary food;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(
            color: AppColors.borderCard,
          ),
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        ),
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Row(
          children: [
            CategoryIcon(code: food.category, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                food.name,
                style: AppTextStyles.body1Bold.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 직접분석 CTA 카드 (Figma 365-1849).
///
/// 결과 리스트 맨 아래 항상 표시 — 결과가 있을 때도, 없을 때도.
/// 탭 → raw query 직접 분석 (/verdict, externalId 없으니 addRecent 생략).
///
/// - surfaceMuted(#F4F4F5) 배경, border(#EAEAEA), radius 8, 내부 패딩 16
/// - 좌측 placeholder icon (슬픈 표정 아이콘)
/// - 제목 "찾는 음식이 없어요" body1Bold/textPrimary
/// - 부제 "'<query>'로 검색하기" + chevron(>) body2Medium/textSecondary
class _DirectAnalyzeCta extends StatelessWidget {
  const _DirectAnalyzeCta({required this.query, required this.onTap});

  final String query;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        ),
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Row(
          children: [
            // Figma 554:5322 "찾는 음식이 없어요" — 고정 주황 distress 이모지(mood_uncomfortable, 32).
            Image.asset(
              AppImages.moodUncomfortable,
              width: AppIconSizes.s32,
              height: AppIconSizes.s32,
            ),
            const SizedBox(width: AppSpacing.cardPadding),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '찾는 음식이 없어요',
                    style: AppTextStyles.body1Medium.copyWith(
                      color: AppColors.textStrong,
                    ),
                  ),
                  const SizedBox(height: 0),
                  Text(
                    // Figma 554:5322/365-1849: 탭 시 raw text 판정(분석)이므로 "분석하기".
                    "'$query'로 분석하기",
                    style: AppTextStyles.body2Medium.copyWith(
                      color: AppColors.textStrong,
                    ),
                  ),
                ],
              ),
            ),
            const AppIcon(
              AppIcons.chevronRight,
              size: AppIconSizes.s16,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchErrorState extends StatelessWidget {
  const _SearchErrorState({
    required this.message,
    required this.query,
    required this.onDirectAnalyze,
  });

  final String message;
  final String query;
  final VoidCallback onDirectAnalyze;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.body1Regular.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          _DirectAnalyzeCta(query: query, onTap: onDirectAnalyze),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 최근검색 영역 (RecentFood 엔티티 기반)
// ---------------------------------------------------------------------------

/// 최근 검색 기록 영역. [recentFoodControllerProvider] 상태를 watch한다.
class _HistoryContent extends StatelessWidget {
  const _HistoryContent({
    required this.ref,
    required this.onRecentSearchTap,
  });

  final WidgetRef ref;
  final ValueChanged<String> onRecentSearchTap;

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(recentFoodControllerProvider);

    return historyAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const SizedBox.shrink(),
      data: (items) {
        if (items.isEmpty) {
          return const _EmptyState();
        }
        return _RecentSection(
          items: items,
          ref: ref,
          onRecentSearchTap: onRecentSearchTap,
        );
      },
    );
  }
}

class _RecentSection extends StatelessWidget {
  const _RecentSection({
    required this.items,
    required this.ref,
    required this.onRecentSearchTap,
  });

  final List<RecentFood> items;
  final WidgetRef ref;
  final ValueChanged<String> onRecentSearchTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.itemGap,
        AppSpacing.screenPadding,
        AppSpacing.screenPadding,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.itemGap),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 헤더 행: "최근 검색" + "전체 삭제"
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.itemGap),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '최근 검색',
                    style: AppTextStyles.body1Medium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => showClearSearchHistoryDialog(context, ref),
                    child: Text(
                      '전체 삭제',
                      style: AppTextStyles.body1Medium.copyWith(
                        color: AppColors.danger,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.itemGap),
            // 최근 검색 목록 — 항목이 화면을 넘겨도 오버플로 없이 스크롤한다.
            // (검색결과 패널의 ListView.builder 와 동일하게 스크롤 처리.)
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.zero,
                itemCount: items.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.itemGap),
                itemBuilder: (context, i) => _HistoryRow(
                  key: ValueKey(items[i].id),
                  item: items[i],
                  onTap: () => onRecentSearchTap(items[i].query),
                  onRemove: () => ref
                      .read(recentFoodControllerProvider.notifier)
                      .removeRecent(items[i].id),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryRow extends StatefulWidget {
  const _HistoryRow({
    super.key,
    required this.item,
    required this.onTap,
    required this.onRemove,
  });

  final RecentFood item;
  final VoidCallback onTap;
  final Future<void> Function() onRemove;

  @override
  State<_HistoryRow> createState() => _HistoryRowState();
}

class _HistoryRowState extends State<_HistoryRow> {
  bool _isRemoving = false;

  Future<void> _remove() async {
    if (_isRemoving) return;
    setState(() => _isRemoving = true);

    try {
      await widget.onRemove();
    } catch (_) {
      // 삭제 실패 시 항목을 유지하고 삭제 버튼만 다시 활성화한다.
      if (mounted) setState(() => _isRemoving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.itemGap),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: GestureDetector(
              onTap: _isRemoving ? null : widget.onTap,
              behavior: HitTestBehavior.opaque,
              child: Text(
                widget.item.query,
                style: AppTextStyles.body1Medium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          if (_isRemoving)
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            )
          else
            GestureDetector(
              onTap: _remove,
              behavior: HitTestBehavior.opaque,
              child: SvgPicture.asset(
                'assets/figma_extracted/icon_close_small.svg',
                width: 16,
                height: 16,
                colorFilter: const ColorFilter.mode(
                  AppColors.textSecondary,
                  BlendMode.srcIn,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 빈 상태
// ---------------------------------------------------------------------------

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            'assets/figma_extracted/icon_food_empty.svg',
            width: 48,
            height: 48,
            colorFilter: const ColorFilter.mode(
              AppColors.navInactive,
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '아직 검색 기록이 없어요',
            textAlign: TextAlign.center,
            style: AppTextStyles.body1Regular.copyWith(
              fontSize: 20,
              height: 1.2,
              color: AppColors.navInactive,
            ),
          ),
        ],
      ),
    );
  }
}
