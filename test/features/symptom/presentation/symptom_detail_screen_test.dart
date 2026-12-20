import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:can_i_eat_it/app/theme/app_theme.dart';
import 'package:can_i_eat_it/core/utils/kst_time.dart';
import 'package:can_i_eat_it/features/meal_log/data/meal_log_providers.dart';
import 'package:can_i_eat_it/features/meal_log/domain/entities/meal_entities.dart';
import 'package:can_i_eat_it/features/meal_log/domain/entities/symptom_state.dart';
import 'package:can_i_eat_it/features/meal_log/domain/repositories/meal_repository.dart';
import 'package:can_i_eat_it/features/symptom/data/symptom_providers.dart';
import 'package:can_i_eat_it/features/symptom/domain/entities/symptom.dart';
import 'package:can_i_eat_it/features/symptom/domain/repositories/symptom_repository.dart';
import 'package:can_i_eat_it/features/symptom/presentation/screens/symptom_detail_screen.dart';
import 'package:can_i_eat_it/features/symptom/presentation/screens/symptom_meal_pick_screen.dart';

// ---------------------------------------------------------------------------
// 목 저장소
// ---------------------------------------------------------------------------

class _MockSymptomRepository implements SymptomRepository {
  _MockSymptomRepository({
    required this.symptom,
    List<Symptom>? detailResponses,
    this.failUpdate = false,
  }) : _detailResponses = detailResponses ?? [symptom];

  final Symptom symptom;
  final List<Symptom> _detailResponses;
  final bool failUpdate;
  final List<String> deletedIds = [];
  final List<(String, SymptomDraft)> updates = [];
  int detailCallCount = 0;

  @override
  Future<Symptom> detail(String symptomId) async {
    final index = detailCallCount++;
    return _detailResponses[index.clamp(0, _detailResponses.length - 1)];
  }

  @override
  Future<void> delete(String symptomId) async {
    deletedIds.add(symptomId);
  }

  @override
  Future<Symptom> create(SymptomDraft draft) async =>
      throw UnimplementedError();

  @override
  Future<void> update(String symptomId, SymptomDraft draft) async {
    if (failUpdate) throw Exception('update failed');
    updates.add((symptomId, draft));
  }

  @override
  Future<void> updateMemo(String symptomId, String? memo) async =>
      throw UnimplementedError();
}

class _MockMealRepository implements MealRepository {
  @override
  Future<List<MealCandidatesDay>> candidates() async => const [
        MealCandidatesDay(
          date: '2026-06-17',
          meals: [
            MealCandidate(
              mealRecordId: 'record-002',
              representativeFoodName: '비빔밥',
              eatenAt: '2026-06-17T12:00:00+09:00',
            ),
          ],
        ),
      ];

  @override
  Future<MealRecord> mealDetail(String mealRecordId) async =>
      throw UnimplementedError();

  @override
  Future<void> deleteMeal(String mealRecordId) async =>
      throw UnimplementedError();

  @override
  Future<MealFood> appendFood({
    required String foodExternalId,
    DateTime? eatenAt,
    String? mealRecordId,
  }) async =>
      throw UnimplementedError();

  @override
  Future<MealFood> appendFoodByText({
    required String foodTextInput,
    DateTime? eatenAt,
    String? mealRecordId,
  }) async =>
      throw UnimplementedError();

  @override
  Future<MealFood> foodDetail(String mealFoodId) async =>
      throw UnimplementedError();

  @override
  Future<void> deleteFood(String mealFoodId) async =>
      throw UnimplementedError();

  @override
  Future<List<TimelineItem>> timeline(DateTime date) async => [];

  @override
  Future<List<MonthlyDay>> getMonthly(DateTime month) async => [];
}

// ---------------------------------------------------------------------------
// 샘플 데이터
// ---------------------------------------------------------------------------

const _kOccurredAt = '2026-06-17T14:30:00+09:00';

const _symptomWithMealAndAnalysis = Symptom(
  symptomId: 'symptom-001',
  symptomState: SymptomState.uncomfortable,
  stateTitle: '조금 불편해요',
  symptomTypes: [SymptomType.acidReflux, SymptomType.cough],
  occurredAt: _kOccurredAt,
  linkedMeal: SymptomLinkedMeal(
    mealRecordId: 'record-001',
    foods: [
      SymptomLinkedFood(
        mealFoodId: 'food-001',
        name: '된장찌개',
        category: '한식',
      ),
      SymptomLinkedFood(
        mealFoodId: 'food-002',
        name: '커피',
        category: '음료',
      ),
    ],
  ),
  analysisItems: [
    SymptomAnalysisItem(
      emphasis: '카페인이 위산을 자극해요',
      body: '커피는 하부식도괄약근을 이완시켜 역류를 악화할 수 있어요.',
    ),
  ],
);

const _symptomNoMealNoAnalysis = Symptom(
  symptomId: 'symptom-002',
  symptomState: SymptomState.good,
  stateTitle: '컨디션이 좋아요',
  symptomTypes: [],
  occurredAt: _kOccurredAt,
  linkedMeal: null,
  analysisItems: [],
);

const _symptomNoMealWithMemo = Symptom(
  symptomId: 'symptom-002',
  symptomState: SymptomState.uncomfortable,
  stateTitle: '조금 불편해요',
  symptomTypes: [SymptomType.acidReflux],
  occurredAt: _kOccurredAt,
  linkedMeal: null,
  memo: '점심 이후 속쓰림',
  analysisItems: [],
);

// ---------------------------------------------------------------------------
// 헬퍼
// ---------------------------------------------------------------------------

/// 최소 GoRouter: /symptom/:id → SymptomDetailScreen, /symptom/record → stub.
/// [afterMealMinutes] 를 직접 위젯에 주입하기 위해 builder에서 override 한다.
GoRouter _testRouter({
  required String symptomId,
  int? afterMealMinutes,
}) =>
    GoRouter(
      initialLocation: '/symptom/$symptomId',
      routes: [
        GoRoute(
          path: '/symptom/record',
          builder: (_, __) => const Scaffold(body: Text('write-stub')),
        ),
        GoRoute(
          path: '/symptom/:symptomId',
          builder: (_, state) {
            final id = state.pathParameters['symptomId']!;
            return SymptomDetailScreen(
              symptomId: id,
              afterMealMinutes: afterMealMinutes,
            );
          },
        ),
      ],
    );

Widget _wrap({
  required Symptom symptom,
  required String symptomId,
  int? afterMealMinutes,
  _MockSymptomRepository? repository,
  List<Override> extraOverrides = const [],
}) {
  final repo = repository ?? _MockSymptomRepository(symptom: symptom);
  return ProviderScope(
    overrides: [
      // ignore: scoped_providers_should_specify_dependencies
      symptomRepositoryProvider.overrideWithValue(repo),
      // ignore: scoped_providers_should_specify_dependencies
      mealRepositoryProvider.overrideWithValue(_MockMealRepository()),
      ...extraOverrides,
    ],
    child: MaterialApp.router(
      theme: AppTheme.light,
      routerConfig: _testRouter(
        symptomId: symptomId,
        afterMealMinutes: afterMealMinutes,
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// 테스트
// ---------------------------------------------------------------------------

void main() {
  // -------------------------------------------------------------------------
  group('SymptomDetailScreen — linkedMeal 有 + analysis 有', () {
    testWidgets('증상 유형 한국어 join 렌더', (tester) async {
      await tester.pumpWidget(
        _wrap(
          symptom: _symptomWithMealAndAnalysis,
          symptomId: 'symptom-001',
        ),
      );
      await tester.pumpAndSettle();

      // 증상 유형 join (신물, 기침)
      expect(find.text('신물, 기침'), findsOneWidget);
    });

    testWidgets('linkedMeal 식사 카드 렌더 (된장찌개 외 1개)', (tester) async {
      await tester.pumpWidget(
        _wrap(
          symptom: _symptomWithMealAndAnalysis,
          symptomId: 'symptom-001',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('된장찌개 외 1개'), findsOneWidget);
    });

    testWidgets('AI 분석 섹션 렌더 (emphasis 굵게)', (tester) async {
      await tester.pumpWidget(
        _wrap(
          symptom: _symptomWithMealAndAnalysis,
          symptomId: 'symptom-001',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('카페인이 위산을 자극해요'), findsOneWidget);
      expect(
        find.text('커피는 하부식도괄약근을 이완시켜 역류를 악화할 수 있어요.'),
        findsOneWidget,
      );
    });

    testWidgets('afterMealMinutes 인자 있으면 "식후 N분" 부제에 포함', (tester) async {
      await tester.pumpWidget(
        _wrap(
          symptom: _symptomWithMealAndAnalysis,
          symptomId: 'symptom-001',
          afterMealMinutes: 30,
        ),
      );
      await tester.pumpAndSettle();

      // 부제에 "식후 30분" 포함
      expect(
        find.textContaining('식후 30분'),
        findsOneWidget,
      );
    });

    testWidgets('extra 가 없어도 linkedMeal.afterMealMinutes 로 "식후 N분" 표시',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          symptom: _symptomWithMealAndAnalysis.copyWith(
            linkedMeal: const SymptomLinkedMeal(
              mealRecordId: 'record-001',
              afterMealMinutes: 90,
              foods: [
                SymptomLinkedFood(
                  mealFoodId: 'food-001',
                  name: '된장찌개',
                  category: '한식',
                ),
              ],
            ),
          ),
          symptomId: 'symptom-001',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('식후 1시간 30분'), findsOneWidget);
    });

    testWidgets('afterMealMinutes 없으면 "식후" 문구 미노출', (tester) async {
      await tester.pumpWidget(
        _wrap(
          symptom: _symptomWithMealAndAnalysis,
          symptomId: 'symptom-001',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('식후'), findsNothing);
    });
  });

  // -------------------------------------------------------------------------
  group('SymptomDetailScreen — 추가 메모', () {
    testWidgets('memo 가 있으면 메모와 글자 수를 표시한다', (tester) async {
      await tester.pumpWidget(
        _wrap(
          symptom: _symptomNoMealNoAnalysis.copyWith(memo: '가슴이 답답했음'),
          symptomId: 'symptom-002',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('추가 메모 기록'), findsOneWidget);
      expect(find.text('가슴이 답답했음'), findsOneWidget);
      expect(find.text('8 / 200'), findsOneWidget);
    });

    testWidgets('memo 가 없으면 "메모가 없어요." 와 0 / 200 을 표시한다', (tester) async {
      await tester.pumpWidget(
        _wrap(
          symptom: _symptomNoMealNoAnalysis,
          symptomId: 'symptom-002',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('메모가 없어요.'), findsOneWidget);
      expect(find.text('0 / 200'), findsOneWidget);
    });
  });

  // -------------------------------------------------------------------------
  group('SymptomDetailScreen — linkedMeal 無 + analysis 無', () {
    testWidgets('symptomTypes 비어있으면 "특별한 불편이 없었어요" 렌더', (tester) async {
      await tester.pumpWidget(
        _wrap(
          symptom: _symptomNoMealNoAnalysis,
          symptomId: 'symptom-002',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('특별한 불편이 없었어요'), findsOneWidget);
    });

    testWidgets('linkedMeal null → "연결된 음식이 없어요" 렌더', (tester) async {
      await tester.pumpWidget(
        _wrap(
          symptom: _symptomNoMealNoAnalysis,
          symptomId: 'symptom-002',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('연결된 음식이 없어요'), findsOneWidget);
    });

    testWidgets('analysis 빈 목록 → AI 분석 섹션 미표시', (tester) async {
      await tester.pumpWidget(
        _wrap(
          symptom: _symptomNoMealNoAnalysis,
          symptomId: 'symptom-002',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('AI 맞춤 분석이에요'), findsNothing);
    });

    testWidgets('음식 연결하기 탭 → 원인 식사 화면으로 이동', (tester) async {
      await tester.pumpWidget(
        _wrap(
          symptom: _symptomNoMealNoAnalysis,
          symptomId: 'symptom-002',
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('음식 연결하기'));
      await tester.pumpAndSettle();

      expect(find.byType(SymptomMealPickScreen), findsOneWidget);
      expect(find.text('write-stub'), findsNothing);
    });

    testWidgets('식사를 고르면 연결 식사만 바꿔 저장하고 상세를 다시 표시', (tester) async {
      const updatedSymptom = Symptom(
        symptomId: 'symptom-002',
        symptomState: SymptomState.uncomfortable,
        stateTitle: '조금 불편해요',
        symptomTypes: [SymptomType.acidReflux],
        occurredAt: _kOccurredAt,
        linkedMeal: SymptomLinkedMeal(
          mealRecordId: 'record-002',
          foods: [
            SymptomLinkedFood(
              mealFoodId: 'food-003',
              name: '비빔밥',
              category: '한식',
            ),
          ],
        ),
        memo: '점심 이후 속쓰림',
        analysisItems: [],
      );
      final repo = _MockSymptomRepository(
        symptom: _symptomNoMealWithMemo,
        detailResponses: [_symptomNoMealWithMemo, updatedSymptom],
      );
      await tester.pumpWidget(
        _wrap(
          symptom: _symptomNoMealWithMemo,
          symptomId: 'symptom-002',
          repository: repo,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('음식 연결하기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('비빔밥'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('확인'));
      await tester.pumpAndSettle();

      expect(repo.updates, hasLength(1));
      final (id, draft) = repo.updates.single;
      expect(id, 'symptom-002');
      expect(draft.mealRecordId, 'record-002');
      expect(draft.symptomState, SymptomState.uncomfortable);
      expect(draft.symptomTypes, [SymptomType.acidReflux]);
      expect(draft.occurredAt, parseKst(_kOccurredAt));
      expect(draft.memo, '점심 이후 속쓰림');

      expect(find.byType(SymptomMealPickScreen), findsNothing);
      expect(repo.detailCallCount, 2);
      expect(find.text('비빔밥'), findsOneWidget);
      expect(find.text('연결된 음식이 없어요'), findsNothing);
    });

    testWidgets('"선택 안 할래요"로 확인하면 저장하지 않음', (tester) async {
      final repo = _MockSymptomRepository(symptom: _symptomNoMealNoAnalysis);
      await tester.pumpWidget(
        _wrap(
          symptom: _symptomNoMealNoAnalysis,
          symptomId: 'symptom-002',
          repository: repo,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('음식 연결하기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('확인'));
      await tester.pumpAndSettle();

      expect(repo.updates, isEmpty);
      expect(repo.detailCallCount, 1);
      expect(find.text('연결된 음식이 없어요'), findsOneWidget);
    });

    testWidgets('뒤로 가기로 나오면 저장하지 않음', (tester) async {
      final repo = _MockSymptomRepository(symptom: _symptomNoMealNoAnalysis);
      await tester.pumpWidget(
        _wrap(
          symptom: _symptomNoMealNoAnalysis,
          symptomId: 'symptom-002',
          repository: repo,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('음식 연결하기'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('뒤로'));
      await tester.pumpAndSettle();

      expect(repo.updates, isEmpty);
      expect(repo.detailCallCount, 1);
      expect(find.text('연결된 음식이 없어요'), findsOneWidget);
    });

    testWidgets('음식 연결 저장 실패 시 토스트를 띄우고 상세를 다시 조회하지 않음',
        (tester) async {
      final repo = _MockSymptomRepository(
        symptom: _symptomNoMealNoAnalysis,
        failUpdate: true,
      );
      await tester.pumpWidget(
        _wrap(
          symptom: _symptomNoMealNoAnalysis,
          symptomId: 'symptom-002',
          repository: repo,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('음식 연결하기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('비빔밥'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('확인'));
      await tester.pump();

      expect(find.text('음식을 연결하지 못했어요. 다시 시도해 주세요.'), findsOneWidget);
      // 토스트 등장 애니메이션 후 시작되는 2.5s 타이머까지 흘려보낸다.
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(repo.detailCallCount, 1);
      expect(find.text('연결된 음식이 없어요'), findsOneWidget);
    });
  });

  // -------------------------------------------------------------------------
  group('SymptomDetailScreen — 삭제 다이얼로그', () {
    testWidgets('삭제 버튼 탭 → 다이얼로그 표시', (tester) async {
      await tester.pumpWidget(
        _wrap(
          symptom: _symptomWithMealAndAnalysis,
          symptomId: 'symptom-001',
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('기록 삭제하기'));
      await tester.pumpAndSettle();

      expect(find.text('기록을 삭제하시겠어요?'), findsOneWidget);
      // showConfirmModal: Primary(채움 green)='취소하기', Secondary(빨강 텍스트)='삭제하기'.
      expect(find.text('취소하기'), findsOneWidget);
      expect(find.text('삭제하기'), findsOneWidget);
    });

    testWidgets('다이얼로그 취소 → 다이얼로그 닫힘', (tester) async {
      await tester.pumpWidget(
        _wrap(
          symptom: _symptomWithMealAndAnalysis,
          symptomId: 'symptom-001',
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('기록 삭제하기'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('취소하기'));
      await tester.pumpAndSettle();

      expect(find.text('기록을 삭제하시겠어요?'), findsNothing);
    });

    testWidgets('다이얼로그 삭제 확인 → repository.delete 호출', (tester) async {
      late _MockSymptomRepository capturedRepo;

      await tester.pumpWidget(
        ProviderScope(
          // ignore: scoped_providers_should_specify_dependencies
          overrides: [
            symptomRepositoryProvider.overrideWith((ref) {
              capturedRepo = _MockSymptomRepository(
                symptom: _symptomWithMealAndAnalysis,
              );
              return capturedRepo;
            }),
            mealRepositoryProvider.overrideWithValue(_MockMealRepository()),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: _testRouter(symptomId: 'symptom-001'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('기록 삭제하기'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('삭제하기'));
      // showAppToast 가 2.5s 타이머를 생성하므로 pumpAndSettle 대신 pump 사용.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(capturedRepo.deletedIds, contains('symptom-001'));
    });

    testWidgets('취소하기 탭 → repository.delete 미호출 (매핑 반전 회귀 가드)', (tester) async {
      late _MockSymptomRepository capturedRepo;

      await tester.pumpWidget(
        ProviderScope(
          // ignore: scoped_providers_should_specify_dependencies
          overrides: [
            symptomRepositoryProvider.overrideWith((ref) {
              capturedRepo = _MockSymptomRepository(
                symptom: _symptomWithMealAndAnalysis,
              );
              return capturedRepo;
            }),
            mealRepositoryProvider.overrideWithValue(_MockMealRepository()),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: _testRouter(symptomId: 'symptom-001'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('기록 삭제하기'));
      await tester.pumpAndSettle();

      // Primary(green) '취소하기' 탭 → ConfirmModalAction.primary → 삭제 안 함.
      // 매핑이 반전돼 취소가 삭제를 트리거하면 이 단언이 실패한다(안전 가드).
      await tester.tap(find.text('취소하기'));
      await tester.pumpAndSettle();

      expect(capturedRepo.deletedIds, isEmpty);
      expect(find.text('기록을 삭제하시겠어요?'), findsNothing);
    });
  });

  // -------------------------------------------------------------------------
  group('SymptomDetailScreen — 수정 버튼', () {
    testWidgets('수정하기 탭 → /symptom/record 라우트로 이동', (tester) async {
      await tester.pumpWidget(
        _wrap(
          symptom: _symptomWithMealAndAnalysis,
          symptomId: 'symptom-001',
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('수정하기'));
      await tester.pumpAndSettle();

      // write-stub 화면이 나타나야 함
      expect(find.text('write-stub'), findsOneWidget);
    });
  });
}
