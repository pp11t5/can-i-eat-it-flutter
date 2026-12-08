import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:can_i_eat_it/core/analytics/analytics_event.dart';
import 'package:can_i_eat_it/core/analytics/analytics_providers.dart';
import 'package:can_i_eat_it/core/analytics/analytics_service.dart';
import 'package:can_i_eat_it/features/food_check/data/food_check_providers.dart';
import 'package:can_i_eat_it/features/food_check/data/repositories/mock_food_repository.dart';
import 'package:can_i_eat_it/features/food_check/domain/entities/food_summary.dart';
import 'package:can_i_eat_it/features/food_check/domain/entities/food_search_result.dart';
import 'package:can_i_eat_it/features/food_check/domain/entities/recent_food.dart';
import 'package:can_i_eat_it/features/food_check/presentation/models/verdict_args.dart';
import 'package:can_i_eat_it/features/food_check/presentation/screens/food_check_screen.dart';

/// 최소 GoRouter: /check → FoodCheckScreen, / → home stub, /verdict → verdict stub.
GoRouter _testRouter() => GoRouter(
      initialLocation: '/check',
      routes: [
        GoRoute(
          path: '/check',
          builder: (_, __) => const FoodCheckScreen(),
        ),
        GoRoute(
          path: '/',
          builder: (_, __) => const Scaffold(body: Text('home stub')),
        ),
        GoRoute(
          path: '/verdict',
          builder: (_, state) {
            // extra는 VerdictArgs — text를 표시해 진입 확인
            final args = state.extra as VerdictArgs?;
            return Scaffold(
              body: Text('verdict:${args?.text ?? ''}'),
            );
          },
        ),
      ],
    );

Widget _wrap(List<Override> overrides) => ProviderScope(
      // ignore: scoped_providers_should_specify_dependencies
      overrides: overrides,
      child: MaterialApp.router(routerConfig: _testRouter()),
    );

/// 실제 앱처럼 /check → /verdict(fullscreenDialog) → 근거 화면을 쌓는 라우터.
GoRouter _verdictStackRouter() => GoRouter(
      initialLocation: '/check',
      routes: [
        GoRoute(
          path: '/check',
          pageBuilder: (_, __) => const MaterialPage(
            fullscreenDialog: true,
            child: FoodCheckScreen(),
          ),
        ),
        GoRoute(
          path: '/verdict',
          pageBuilder: (_, state) {
            final args = state.extra as VerdictArgs?;
            return MaterialPage(
              key: state.pageKey,
              fullscreenDialog: true,
              child: Builder(
                builder: (context) => Scaffold(
                  body: Column(
                    children: [
                      Text('verdict:${args?.text ?? ''}'),
                      TextButton(
                        onPressed: () => context.push('/sources'),
                        child: const Text('근거 확인'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        GoRoute(
          path: '/sources',
          builder: (_, __) => const Scaffold(body: Text('의학 정보 출처')),
        ),
      ],
    );

Future<void> _sendBackGesture(WidgetTester tester, MethodCall call) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/backgesture',
    const StandardMethodCodec().encodeMethodCall(call),
    (_) {},
  );
  await tester.pump();
}

/// 플랫폼별 뒤로 제스처: Android 예측형 뒤로, iOS 왼쪽 가장자리 스와이프.
Future<void> _backGesture(WidgetTester tester) async {
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    final gesture = await tester.startGesture(const Offset(5, 300));
    await gesture.moveBy(const Offset(400, 0));
    await tester.pump();
    await gesture.up();
  } else {
    const start = <String, dynamic>{
      'touchOffset': <double>[5, 300],
      'progress': 0.0,
      'swipeEdge': 0,
    };
    const update = <String, dynamic>{
      'touchOffset': <double>[200, 300],
      'progress': 0.5,
      'swipeEdge': 0,
    };
    await _sendBackGesture(tester, const MethodCall('startBackGesture', start));
    await _sendBackGesture(
      tester,
      const MethodCall('updateBackGestureProgress', update),
    );
    await _sendBackGesture(tester, const MethodCall('commitBackGesture'));
  }
  await tester.pumpAndSettle();
}

// 샘플 최근검색 항목.
RecentFood _recentFood(int id, String query) => RecentFood(
      id: id,
      query: query,
      searchedAt: DateTime(2026, 6, 1),
    );

// 샘플 검색결과 항목.
FoodSummary _foodSummary(String id, String name, [String? category]) =>
    FoodSummary(externalId: id, name: name, category: category);

String _resultIconAssetName(WidgetTester tester, String foodName) {
  final resultCard = find.ancestor(
    of: find.text(foodName),
    matching: find.byType(GestureDetector),
  );
  final image = tester.widget<Image>(
    find.descendant(of: resultCard.first, matching: find.byType(Image)),
  );
  return (image.image as AssetImage).assetName;
}

class _FailingSearchRepository extends MockFoodRepository {
  _FailingSearchRepository({super.initialRecent});

  @override
  Future<FoodSearchResult> search(String q, {int size = 10}) async {
    throw Exception('network unavailable');
  }
}

class _PendingSearchRepository extends MockFoodRepository {
  _PendingSearchRepository({
    required super.initialRecent,
    required this.searchCompleter,
  });

  final Completer<FoodSearchResult> searchCompleter;

  @override
  Future<FoodSearchResult> search(String q, {int size = 10}) =>
      searchCompleter.future;
}

class _PendingRemoveRepository extends MockFoodRepository {
  _PendingRemoveRepository({
    required super.initialRecent,
    required this.removeCompleter,
  });

  final Completer<void> removeCompleter;

  @override
  Future<void> removeRecent(int id) async {
    await removeCompleter.future;
    await super.removeRecent(id);
  }
}

class _FailingRemoveRepository extends MockFoodRepository {
  _FailingRemoveRepository({required super.initialRecent});

  @override
  Future<void> removeRecent(int id) async {
    throw Exception('delete failed');
  }
}

class _PendingClearRepository extends MockFoodRepository {
  _PendingClearRepository({
    required super.initialRecent,
    required this.clearCompleter,
  });

  final Completer<void> clearCompleter;

  @override
  Future<void> clearRecent() async {
    await clearCompleter.future;
    await super.clearRecent();
  }
}

class _FailingClearRepository extends MockFoodRepository {
  _FailingClearRepository({required super.initialRecent});

  @override
  Future<void> clearRecent() async {
    throw Exception('clear failed');
  }
}

void main() {
  // -------------------------------------------------------------------------
  group('FoodCheckScreen — 빈 최근검색', () {
    testWidgets('검색 필드 placeholder와 빈 상태 문구가 렌더된다', (tester) async {
      await tester.pumpWidget(
        _wrap([
          foodRepositoryProvider.overrideWithValue(MockFoodRepository.empty()),
        ]),
      );
      await tester.pumpAndSettle();

      expect(find.text('음식을 검색해주세요'), findsOneWidget);
      expect(find.byType(SvgPicture), findsWidgets);
      expect(find.text('아직 검색 기록이 없어요'), findsOneWidget);
    });

    testWidgets('닫기 X 아이콘이 존재한다', (tester) async {
      await tester.pumpWidget(
        _wrap([
          foodRepositoryProvider.overrideWithValue(MockFoodRepository.empty()),
        ]),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SvgPicture), findsWidgets);
    });
  });

  // -------------------------------------------------------------------------
  group('FoodCheckScreen — 최근검색 있음 (RecentFood 엔티티)', () {
    late MockFoodRepository repo;

    setUp(() {
      repo = MockFoodRepository.withRecent([
        _recentFood(1, '된장찌개'),
        _recentFood(2, '오렌지주스'),
      ]);
    });

    testWidgets('최근검색 두 개와 전체 삭제 버튼이 렌더된다', (tester) async {
      await tester.pumpWidget(
        _wrap([foodRepositoryProvider.overrideWithValue(repo)]),
      );
      await tester.pumpAndSettle();

      expect(find.text('된장찌개'), findsOneWidget);
      expect(find.text('오렌지주스'), findsOneWidget);
      expect(find.text('전체 삭제'), findsOneWidget);
    });

    testWidgets('행의 X를 탭하면 해당 항목이 목록에서 사라진다', (tester) async {
      await tester.pumpWidget(
        _wrap([foodRepositoryProvider.overrideWithValue(repo)]),
      );
      await tester.pumpAndSettle();

      final termFinder = find.text('된장찌개');
      expect(termFinder, findsOneWidget);

      final rowFinder = find.ancestor(
        of: termFinder,
        matching: find.byType(Row),
      );
      final closeInRow = find.descendant(
        of: rowFinder.first,
        matching: find.byType(SvgPicture),
      );
      await tester.tap(closeInRow.first);
      await tester.pumpAndSettle();

      expect(find.text('된장찌개'), findsNothing);
      expect(find.text('오렌지주스'), findsOneWidget);
    });

    testWidgets('행 삭제 중에는 X 대신 로딩 인디케이터를 표시한다', (tester) async {
      final removeCompleter = Completer<void>();
      final repo = _PendingRemoveRepository(
        initialRecent: [_recentFood(1, '된장찌개')],
        removeCompleter: removeCompleter,
      );
      await tester.pumpWidget(
        _wrap([foodRepositoryProvider.overrideWithValue(repo)]),
      );
      await tester.pumpAndSettle();

      final rowFinder = find.ancestor(
        of: find.text('된장찌개'),
        matching: find.byType(Row),
      );
      await tester.tap(
        find.descendant(of: rowFinder.first, matching: find.byType(SvgPicture)),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        find.descendant(of: rowFinder.first, matching: find.byType(SvgPicture)),
        findsNothing,
      );

      removeCompleter.complete();
      await tester.pumpAndSettle();

      expect(find.text('된장찌개'), findsNothing);
    });

    testWidgets('행 삭제에 실패하면 X 버튼을 다시 표시한다', (tester) async {
      final repo = _FailingRemoveRepository(
        initialRecent: [_recentFood(1, '된장찌개')],
      );
      await tester.pumpWidget(
        _wrap([foodRepositoryProvider.overrideWithValue(repo)]),
      );
      await tester.pumpAndSettle();

      final rowFinder = find.ancestor(
        of: find.text('된장찌개'),
        matching: find.byType(Row),
      );
      await tester.tap(
        find.descendant(of: rowFinder.first, matching: find.byType(SvgPicture)),
      );
      await tester.pumpAndSettle();

      expect(find.text('된장찌개'), findsOneWidget);
      expect(
        find.descendant(of: rowFinder.first, matching: find.byType(SvgPicture)),
        findsOneWidget,
      );
    });

    testWidgets('검색어를 탭하면 검색창에 반영하고 즉시 조회한다', (tester) async {
      final searchCompleter = Completer<FoodSearchResult>();
      final repo = _PendingSearchRepository(
        initialRecent: [_recentFood(1, '된장찌개')],
        searchCompleter: searchCompleter,
      );
      await tester.pumpWidget(
        _wrap([foodRepositoryProvider.overrideWithValue(repo)]),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('된장찌개'));
      await tester.pump();

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.controller!.text, '된장찌개');
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      searchCompleter.complete(
        FoodSearchResult(
          foods: [_foodSummary('f-1', '된장찌개 결과')],
          hasExactMatch: true,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('된장찌개 결과'), findsOneWidget);
    });

    testWidgets('검색어를 탭한 뒤 검색에 실패하면 기존 오류 상태를 표시한다', (tester) async {
      final repo = _FailingSearchRepository(
        initialRecent: [_recentFood(1, '된장찌개')],
      );
      await tester.pumpWidget(
        _wrap([foodRepositoryProvider.overrideWithValue(repo)]),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('된장찌개'));
      await tester.pumpAndSettle();

      expect(find.text('검색 중 오류가 발생했어요.'), findsOneWidget);
      expect(find.text('찾는 음식이 없어요'), findsOneWidget);
    });
  });

  // -------------------------------------------------------------------------
  group('FoodCheckScreen — 전체 삭제 다이얼로그 (clearRecent)', () {
    testWidgets('전체 삭제 탭 시 확인 다이얼로그가 열린다', (tester) async {
      final repo = MockFoodRepository.withRecent([
        _recentFood(1, '된장찌개'),
        _recentFood(2, '오렌지주스'),
      ]);
      await tester.pumpWidget(
        _wrap([foodRepositoryProvider.overrideWithValue(repo)]),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('전체 삭제'));
      await tester.pumpAndSettle();

      expect(find.text('검색 기록을 삭제하시겠어요?'), findsOneWidget);
    });

    testWidgets('다이얼로그에서 삭제하기 탭 시 기록이 전부 사라진다', (tester) async {
      final repo = MockFoodRepository.withRecent([
        _recentFood(1, '된장찌개'),
        _recentFood(2, '오렌지주스'),
      ]);
      await tester.pumpWidget(
        _wrap([foodRepositoryProvider.overrideWithValue(repo)]),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('전체 삭제'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('삭제하기'));
      await tester.pumpAndSettle();

      expect(find.text('검색 기록을 삭제하시겠어요?'), findsNothing);
      expect(find.text('아직 검색 기록이 없어요'), findsOneWidget);
    });

    testWidgets('전체 삭제 중에는 삭제 버튼에 로딩 인디케이터를 표시한다', (tester) async {
      final clearCompleter = Completer<void>();
      final repo = _PendingClearRepository(
        initialRecent: [_recentFood(1, '된장찌개')],
        clearCompleter: clearCompleter,
      );
      await tester.pumpWidget(
        _wrap([foodRepositoryProvider.overrideWithValue(repo)]),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('전체 삭제'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('삭제하기'));
      await tester.pump();

      expect(find.text('삭제하기'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final cancel = tester.widget<InkWell>(
        find.ancestor(of: find.text('취소하기'), matching: find.byType(InkWell)),
      );
      expect(cancel.onTap, isNull);

      await tester.tapAt(Offset.zero);
      await tester.pump();
      expect(find.text('검색 기록을 삭제하시겠어요?'), findsOneWidget);

      clearCompleter.complete();
      await tester.pumpAndSettle();

      expect(find.text('검색 기록을 삭제하시겠어요?'), findsNothing);
      expect(find.text('아직 검색 기록이 없어요'), findsOneWidget);
    });

    testWidgets('전체 삭제에 실패하면 다이얼로그와 삭제 버튼을 복원한다', (tester) async {
      final repo = _FailingClearRepository(
        initialRecent: [_recentFood(1, '된장찌개')],
      );
      await tester.pumpWidget(
        _wrap([foodRepositoryProvider.overrideWithValue(repo)]),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('전체 삭제'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('삭제하기'));
      await tester.pumpAndSettle();

      expect(find.text('검색 기록을 삭제하시겠어요?'), findsOneWidget);
      expect(find.text('삭제하기'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('다이얼로그에서 취소 탭 시 기록이 그대로 유지된다', (tester) async {
      final repo = MockFoodRepository.withRecent([
        _recentFood(1, '된장찌개'),
        _recentFood(2, '오렌지주스'),
      ]);
      await tester.pumpWidget(
        _wrap([foodRepositoryProvider.overrideWithValue(repo)]),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('전체 삭제'));
      await tester.pumpAndSettle();

      // Figma 554:5324: 보조(취소) 버튼 라벨은 "취소하기".
      await tester.tap(find.text('취소하기'));
      await tester.pumpAndSettle();

      expect(find.text('검색 기록을 삭제하시겠어요?'), findsNothing);
      expect(find.text('된장찌개'), findsOneWidget);
      expect(find.text('오렌지주스'), findsOneWidget);
    });
  });

  // -------------------------------------------------------------------------
  group('FoodCheckScreen — 검색 결과 패널', () {
    testWidgets('initialQuery가 검색 필드에 반영되고 자동으로 조회된다', (tester) async {
      final repo = MockFoodRepository.withSearchResults([
        _foodSummary('f-1', '두부조림'),
      ], hasExactMatch: true);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [foodRepositoryProvider.overrideWithValue(repo)],
          child: const MaterialApp(
            home: FoodCheckScreen(initialQuery: '두부'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.controller!.text, '두부');
      expect(find.text('두부조림'), findsOneWidget);
    });

    testWidgets('검색어 입력 후 Submit → 결과 셀이 렌더된다', (tester) async {
      final repo = MockFoodRepository.withSearchResults([
        _foodSummary('f-1', '두부'),
        _foodSummary('f-2', '두부조림'),
      ], hasExactMatch: true);
      await tester.pumpWidget(
        _wrap([foodRepositoryProvider.overrideWithValue(repo)]),
      );
      await tester.pumpAndSettle();

      // 검색어 입력 + 엔터 (Submit)
      await tester.enterText(find.byType(TextField), '두부');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(find.text('두부'), findsWidgets);
      expect(find.text('두부조림'), findsOneWidget);
      expect(find.text('찾는 음식이 없어요'), findsNothing);
    });

    testWidgets('지원 카테고리의 결과 셀은 해당 아이콘을 표시한다', (tester) async {
      final repo = MockFoodRepository.withSearchResults([
        _foodSummary('f-1', '된장찌개', 'soup_stew'),
      ], hasExactMatch: true);
      await tester.pumpWidget(
        _wrap([foodRepositoryProvider.overrideWithValue(repo)]),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '된장');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(
        _resultIconAssetName(tester, '된장찌개'),
        'assets/illustrations/food_icon_soup.png',
      );
    });

    testWidgets('없는 카테고리와 미지원 카테고리는 기본 아이콘으로 폴백한다', (tester) async {
      final repo = MockFoodRepository.withSearchResults([
        _foodSummary('f-1', '두부'),
        _foodSummary('f-2', '고등어구이', 'fish'),
      ], hasExactMatch: true);
      await tester.pumpWidget(
        _wrap([foodRepositoryProvider.overrideWithValue(repo)]),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '음식');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(
        _resultIconAssetName(tester, '두부'),
        'assets/illustrations/food_icon_regular.png',
      );
      expect(
        _resultIconAssetName(tester, '고등어구이'),
        'assets/illustrations/food_icon_regular.png',
      );
    });

    testWidgets('빈 결과 → 직접분석 CTA 카드(찾는 음식이 없어요) 렌더', (tester) async {
      final repo = MockFoodRepository.withSearchResults([]);
      await tester.pumpWidget(
        _wrap([foodRepositoryProvider.overrideWithValue(repo)]),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '없는음식xyz');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      // _DirectAnalyzeCta 카드: 제목 + 부제에 쿼리 포함
      expect(find.text('찾는 음식이 없어요'), findsOneWidget);
      expect(find.textContaining("'없는음식xyz'로 분석하기"), findsOneWidget);
    });

    testWidgets('부분 일치 결과는 직접분석 CTA를 함께 렌더한다', (tester) async {
      final repo = MockFoodRepository.withSearchResults([
        _foodSummary('f-1', '두부조림'),
      ]);
      await tester.pumpWidget(
        _wrap([foodRepositoryProvider.overrideWithValue(repo)]),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '두부');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(find.text('두부조림'), findsOneWidget);
      expect(find.text('찾는 음식이 없어요'), findsOneWidget);
    });

    testWidgets('결과 셀 탭 → /verdict 라우트 진입', (tester) async {
      final repo = MockFoodRepository.withSearchResults([
        _foodSummary('f-1', '두부'),
      ], hasExactMatch: true);
      await tester.pumpWidget(
        _wrap([foodRepositoryProvider.overrideWithValue(repo)]),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '두부');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      // 결과 셀 탭
      await tester.tap(find.text('두부').last);
      await tester.pumpAndSettle();

      // /verdict 라우트로 이동했음을 확인
      expect(find.textContaining('verdict:'), findsOneWidget);
    });

    testWidgets('매칭없음 CTA 카드 탭 → /verdict 진입 (externalId 없음)', (tester) async {
      final repo = MockFoodRepository.withSearchResults([]);
      await tester.pumpWidget(
        _wrap([foodRepositoryProvider.overrideWithValue(repo)]),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '특이한음식');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      // _DirectAnalyzeCta 카드 전체를 탭 (GestureDetector 영역)
      await tester.tap(find.text('찾는 음식이 없어요'));
      await tester.pumpAndSettle();

      // /verdict로 이동, extra = '특이한음식'
      expect(find.text('verdict:특이한음식'), findsOneWidget);
    });

    testWidgets('검색 실패 시에도 직접분석 CTA를 표시하고 판정 화면으로 이동한다', (tester) async {
      await tester.pumpWidget(
        _wrap([
          foodRepositoryProvider.overrideWithValue(_FailingSearchRepository()),
        ]),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '두부');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(find.text('검색 중 오류가 발생했어요.'), findsOneWidget);
      expect(find.text('찾는 음식이 없어요'), findsOneWidget);

      await tester.tap(find.text('찾는 음식이 없어요'));
      await tester.pumpAndSettle();

      expect(find.text('verdict:두부'), findsOneWidget);
    });
  });

  group('FoodCheckScreen — 판정 화면 복귀 시 키보드 (#275)', () {
    testWidgets(
      '판정 위 화면에서 뒤로 제스처로 돌아와도 검색창 키보드가 올라오지 않는다',
      (tester) async {
        final repo = MockFoodRepository.withSearchResults([
          _foodSummary('f-1', '두부'),
        ], hasExactMatch: true);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [foodRepositoryProvider.overrideWithValue(repo)],
            child: MaterialApp.router(routerConfig: _verdictStackRouter()),
          ),
        );
        await tester.pumpAndSettle();

        // 검색 키를 누르지 않고 디바운스 결과를 탭 — 검색창 포커스가 유지된 상태.
        await tester.enterText(find.byType(TextField), '두부');
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        expect(tester.testTextInput.isVisible, isTrue);

        await tester.tap(find.text('두부').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('근거 확인'));
        await tester.pumpAndSettle();

        await _backGesture(tester);

        expect(find.text('의학 정보 출처'), findsNothing);
        expect(find.text('verdict:두부'), findsOneWidget);
        expect(tester.testTextInput.isVisible, isFalse);
      },
      variant: const TargetPlatformVariant(
        <TargetPlatform>{TargetPlatform.android, TargetPlatform.iOS},
      ),
    );
  });

  // -------------------------------------------------------------------------
  group('FoodCheckScreen — foodRepositoryContract 통과 (MockFoodRepository)', () {
    // MockFoodRepository가 FoodRepository 계약을 통과하는지 확인.
    // 실 구현은 food_repository_impl_test.dart에서 검증.
    test('MockFoodRepository.empty search 빈 쿼리 → 빈 결과', () async {
      final repo = MockFoodRepository.empty();
      expect((await repo.search('')).foods, isEmpty);
    });

    test('MockFoodRepository withRecent → recentSearches에 포함됨', () async {
      final repo = MockFoodRepository.withRecent([_recentFood(1, '두부')]);
      final results = await repo.recentSearches();
      expect(results.map((r) => r.query), contains('두부'));
    });
  });

  group('FoodCheckScreen — search_screen_viewed', () {
    testWidgets('화면 진입 시 1회만 발화하고 식사 기록이 아니면 0이다', (tester) async {
      final analytics = _ScreenAnalytics();
      await tester.pumpWidget(
        _wrap([
          foodRepositoryProvider.overrideWithValue(MockFoodRepository.empty()),
          analyticsServiceProvider.overrideWithValue(analytics),
        ]),
      );
      await tester.pump();

      expect(analytics.events, hasLength(1));
      expect(
        analytics.events.single.name,
        AnalyticsEvent.searchScreenViewed.eventName,
      );
      expect(analytics.events.single.params['from_meal_record'], 0);

      await tester.pump();
      expect(analytics.events, hasLength(1));
    });

    testWidgets('식사 기록 흐름이면 from_meal_record 가 1이다', (tester) async {
      final analytics = _ScreenAnalytics();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            foodRepositoryProvider.overrideWithValue(
              MockFoodRepository.empty(),
            ),
            analyticsServiceProvider.overrideWithValue(analytics),
          ],
          child: MaterialApp(
            home: FoodCheckScreen(
              recordContext: MealRecordContext(
                eatenAt: DateTime(2026, 6, 1),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(analytics.events.single.params['from_meal_record'], 1);
    });
  });
}

class _ScreenAnalytics implements AnalyticsService {
  final List<({String name, Map<String, Object?> params})> events = [];

  @override
  Future<void> logFunnel(
    FunnelEvent event, {
    Map<String, Object?> params = const {},
  }) async {}

  @override
  Future<void> logEvent(
    String name, {
    Map<String, Object?> params = const {},
  }) async {
    events.add((name: name, params: params));
  }

  @override
  Future<void> setUserId(String? userId) async {}
}
