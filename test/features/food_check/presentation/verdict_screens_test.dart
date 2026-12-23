import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:can_i_eat_it/app/theme/app_theme.dart';
import 'package:can_i_eat_it/app/widgets/medical_disclaimer.dart';
import 'package:can_i_eat_it/app/widgets/medical_sources_link.dart';
import 'package:can_i_eat_it/features/food_check/domain/entities/eat_verdict.dart';
import 'package:can_i_eat_it/features/food_check/presentation/screens/verdict_loading_screen.dart';
import 'package:can_i_eat_it/features/food_check/presentation/screens/verdict_result_screen.dart';
import 'package:can_i_eat_it/features/food_check/presentation/screens/verdict_unknown_screen.dart';
import 'package:can_i_eat_it/features/food_check/presentation/widgets/verdict_detail_card.dart';

Widget _wrap(Widget child) {
  return ProviderScope(
    child: MaterialApp(
      theme: AppTheme.light,
      home: child,
    ),
  );
}

/// 식사 가이드 하단 고정 영역의 페이드 그라데이션.
final _fadeOverlay = find.byWidgetPredicate(
  (w) =>
      w is DecoratedBox &&
      w.decoration is BoxDecoration &&
      (w.decoration as BoxDecoration).gradient != null,
);

void main() {
  // ---------------------------------------------------------------------------
  // VerdictLoadingScreen
  // ---------------------------------------------------------------------------

  group('VerdictLoadingScreen', () {
    testWidgets('캐릭터 GIF와 닉네임 텍스트를 렌더한다', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const VerdictLoadingScreen(nickname: '철수', messageIndex: 0),
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(Image), findsOneWidget);
      expect(find.text('철수님에게 맞는 음식 분석 중..'), findsOneWidget);
    });

    testWidgets('messageIndex 1이면 대체 카피를 렌더한다', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const VerdictLoadingScreen(nickname: '철수', messageIndex: 1),
        ),
      );
      await tester.pump();

      expect(find.text('철수님이 먹어도 되...려나?'), findsOneWidget);
    });

    testWidgets('닉네임 없을 때 기본값 "회원"을 사용한다', (tester) async {
      await tester.pumpWidget(
        _wrap(const VerdictLoadingScreen(messageIndex: 0)),
      );
      await tester.pump();

      expect(find.text('회원님에게 맞는 음식 분석 중..'), findsOneWidget);
    });

    testWidgets('빈 닉네임일 때 기본값 "회원"을 사용한다', (tester) async {
      await tester.pumpWidget(
        _wrap(const VerdictLoadingScreen(nickname: '', messageIndex: 0)),
      );
      await tester.pump();

      expect(find.text('회원님에게 맞는 음식 분석 중..'), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // VerdictUnknownScreen
  // ---------------------------------------------------------------------------

  group('VerdictUnknownScreen', () {
    testWidgets('제목·팁·다시검색 버튼을 렌더한다', (tester) async {
      await tester.pumpWidget(
        _wrap(VerdictUnknownScreen(onRetry: () {})),
      );
      await tester.pump();

      expect(find.text('확인할 수 없어요'), findsOneWidget);
      expect(find.text('짧게 핵심 재료만 검색해보세요'), findsOneWidget);
      expect(find.text('영문이 아닌 한글로 검색해보세요'), findsOneWidget);
      expect(find.text('등록되지 않은 음식은 직접 추가해보세요'), findsOneWidget);
      expect(find.text('다시 검색'), findsOneWidget);
      expect(find.byType(MedicalSourcesLink), findsOneWidget);
    });

    testWidgets('"다시 검색" 버튼 탭 시 onRetry 콜백 호출', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        _wrap(VerdictUnknownScreen(onRetry: () => tapped = true)),
      );
      await tester.pump();

      await tester.tap(find.text('다시 검색'));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('면책 고지를 표시하지 않는다', (tester) async {
      await tester.pumpWidget(
        _wrap(VerdictUnknownScreen(onRetry: () {})),
      );
      await tester.pump();

      expect(find.byType(MedicalDisclaimer), findsNothing);
    });

    testWidgets('오타 교정: "집접"이 아닌 "직접"을 표시한다', (tester) async {
      await tester.pumpWidget(
        _wrap(VerdictUnknownScreen(onRetry: () {})),
      );
      await tester.pump();

      expect(find.textContaining('직접'), findsWidgets);
      expect(find.textContaining('집접'), findsNothing);
    });
  });

  // ---------------------------------------------------------------------------
  // VerdictResultScreen — recommend
  // ---------------------------------------------------------------------------

  group('VerdictResultScreen recommend', () {
    testWidgets('권장 상태에서 VerdictDetailCard를 렌더한다', (tester) async {
      final verdict = EatVerdict.recommend(foodName: '두부');
      await tester.pumpWidget(
        _wrap(VerdictResultScreen(verdict: verdict, onRetry: () {})),
      );
      await tester.pump();

      // Figma 재정합: VerdictDetailCard 존재 확인 (VerdictBadge는 새 HeroSection에서 제거됨)
      expect(find.byType(VerdictDetailCard), findsOneWidget);
    });

    testWidgets('음식명을 표시한다', (tester) async {
      final verdict = EatVerdict.recommend(foodName: '두부');
      await tester.pumpWidget(
        _wrap(VerdictResultScreen(verdict: verdict, onRetry: () {})),
      );
      await tester.pump();

      expect(find.text('두부'), findsWidgets);
    });

    testWidgets('items[0] emphasis 텍스트를 표시한다', (tester) async {
      final verdict = EatVerdict.recommend(foodName: '두부');
      await tester.pumpWidget(
        _wrap(VerdictResultScreen(verdict: verdict, onRetry: () {})),
      );
      await tester.pump();

      expect(find.text('트리거/증상 분석'), findsOneWidget);
    });

    testWidgets('등급 헤드라인 문구를 표시한다', (tester) async {
      final verdict = EatVerdict.recommend(foodName: '두부');
      await tester.pumpWidget(
        _wrap(VerdictResultScreen(verdict: verdict, onRetry: () {})),
      );
      await tester.pump();

      // Figma 재정합: personalTitle 대신 등급별 헤드라인 문구 표시
      expect(find.text('좋은 선택이에요!'), findsOneWidget);
      expect(find.byType(MedicalSourcesLink), findsOneWidget);
    });

    testWidgets('CTA "다시 검색" 버튼이 존재한다', (tester) async {
      final verdict = EatVerdict.recommend(foodName: '두부');
      await tester.pumpWidget(
        _wrap(VerdictResultScreen(verdict: verdict, onRetry: () {})),
      );
      await tester.pump();

      expect(find.text('다시 검색'), findsOneWidget);
    });

    testWidgets('CTA "내 식단에 추가" 버튼이 존재한다', (tester) async {
      final verdict = EatVerdict.recommend(foodName: '두부');
      await tester.pumpWidget(
        _wrap(VerdictResultScreen(verdict: verdict, onRetry: () {})),
      );
      await tester.pump();

      expect(find.text('내 식단에 추가'), findsOneWidget);
    });

    testWidgets('스크롤해도 면책 고지와 CTA가 화면 하단에 고정된다', (tester) async {
      final verdict = EatVerdict.caution(foodName: '된장찌개');
      await tester.pumpWidget(
        _wrap(VerdictResultScreen(verdict: verdict, onRetry: () {})),
      );
      await tester.pumpAndSettle();

      final disclaimerTopBefore =
          tester.getTopLeft(find.byType(MedicalDisclaimer)).dy;
      final retryButtonTopBefore = tester.getTopLeft(find.text('다시 검색')).dy;

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.byType(MedicalDisclaimer)).dy,
        closeTo(disclaimerTopBefore, 0.1),
      );
      expect(
        tester.getTopLeft(find.text('다시 검색')).dy,
        closeTo(retryButtonTopBefore, 0.1),
      );
      expect(find.text('내 식단에 추가'), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // VerdictResultScreen — caution
  // ---------------------------------------------------------------------------

  group('VerdictResultScreen caution', () {
    testWidgets('서버가 제공한 증상 기록 시간을 그대로 표시한다', (tester) async {
      final verdict = EatVerdict.caution(foodName: '된장찌개');
      await tester.pumpWidget(
        _wrap(VerdictResultScreen(verdict: verdict, onRetry: () {})),
      );
      await tester.pump();

      expect(find.text('2026-06-10 · 식후 30분'), findsOneWidget);
    });

    testWidgets('주의 상태에서 대체 음식을 표시한다', (tester) async {
      final verdict = EatVerdict.caution(foodName: '된장찌개');
      await tester.pumpWidget(
        _wrap(VerdictResultScreen(verdict: verdict, onRetry: () {})),
      );
      await tester.pump();

      expect(find.text('저염 된장찌개'), findsOneWidget);
      expect(find.text('두부국'), findsOneWidget);
    });

    testWidgets('대체 음식 탭 시 선택한 음식을 상위로 전달한다', (tester) async {
      VerdictSubstitute? selected;
      final verdict = EatVerdict.caution(foodName: '된장찌개');
      await tester.pumpWidget(
        _wrap(
          VerdictResultScreen(
            verdict: verdict,
            onRetry: () {},
            onSubstituteTap: (substitute) => selected = substitute,
          ),
        ),
      );
      await tester.pump();

      final substitute = find.text('저염 된장찌개');
      await tester.ensureVisible(substitute);
      // 하단 고정 영역은 본문 위에 투명하게 겹쳐진다. 실제 사용자처럼
      // 대체 음식을 면책 고지 위쪽으로 스크롤한 뒤 탭한다.
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel('저염 된장찌개 식사 가이드 보기'),
        findsOneWidget,
      );

      await tester.tap(substitute);
      await tester.pump();

      expect(selected?.foodExternalId, 'sub-1');
      expect(selected?.name, '저염 된장찌개');
    });

    testWidgets('주의 상태에서 stateRecords 기록이 있으면 "모두 보기" 버튼 노출', (tester) async {
      final verdict = EatVerdict.caution(foodName: '된장찌개');
      // caution 샘플은 total=2
      await tester.pumpWidget(
        _wrap(VerdictResultScreen(verdict: verdict, onRetry: () {})),
      );
      await tester.pump();

      // Figma 정합: "모두 보기" 텍스트 + chevron 에셋 아이콘.
      expect(find.text('모두 보기'), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // VerdictResultScreen — risk (구 danger)
  // ---------------------------------------------------------------------------

  group('VerdictResultScreen risk', () {
    testWidgets('위험 상태에서 대체 음식을 표시한다', (tester) async {
      final verdict = EatVerdict.risk(foodName: '커피');
      await tester.pumpWidget(
        _wrap(VerdictResultScreen(verdict: verdict, onRetry: () {})),
      );
      await tester.pump();

      expect(find.text('디카페인 커피'), findsOneWidget);
      expect(find.text('보리차'), findsOneWidget);
    });

    testWidgets('위험 상태에서 등급 헤드라인 문구를 표시한다', (tester) async {
      final verdict = EatVerdict.risk(foodName: '커피');
      await tester.pumpWidget(
        _wrap(VerdictResultScreen(verdict: verdict, onRetry: () {})),
      );
      await tester.pump();

      // App Store 1.4.1 대응: 위험 단정을 피한 확정 헤드라인 문구
      expect(find.text('오늘은 피하시는 게 편할 수 있어요'), findsOneWidget);
    });

    testWidgets('위험 상태에서 CTA 2개("다시 검색" + "내 식단에 추가") 모두 존재', (tester) async {
      final verdict = EatVerdict.risk(foodName: '커피');
      await tester.pumpWidget(
        _wrap(VerdictResultScreen(verdict: verdict, onRetry: () {})),
      );
      await tester.pump();

      expect(find.text('다시 검색'), findsOneWidget);
      expect(find.text('내 식단에 추가'), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // VerdictResultScreen — unknown은 VerdictUnknownScreen으로 위임
  // ---------------------------------------------------------------------------

  group('VerdictResultScreen unknown 위임', () {
    testWidgets('unknown 상태에서 VerdictUnknownScreen을 렌더한다', (tester) async {
      final verdict = EatVerdict.unknown(foodName: '정체불명');
      await tester.pumpWidget(
        _wrap(VerdictResultScreen(verdict: verdict, onRetry: () {})),
      );
      await tester.pump();

      expect(find.byType(VerdictUnknownScreen), findsOneWidget);
      expect(find.text('확인할 수 없어요'), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // VerdictDetailCard — 신 구조
  // ---------------------------------------------------------------------------

  group('VerdictDetailCard 신 구조', () {
    testWidgets('items 2개의 emphasis가 렌더된다', (tester) async {
      final verdict = EatVerdict.recommend(foodName: '두부');
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SizedBox(
              width: 343,
              child: VerdictDetailCard(verdict: verdict),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('트리거/증상 분석'), findsOneWidget);
      expect(find.text('알레르기 분석'), findsOneWidget);
    });

    testWidgets('stateRecords total==0이면 기록 섹션 숨김', (tester) async {
      final verdict = EatVerdict.recommend(foodName: '두부');
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SizedBox(
              width: 343,
              child: VerdictDetailCard(verdict: verdict),
            ),
          ),
        ),
      );
      await tester.pump();

      // Figma 재정합: 헤더 텍스트 "N개의 증상 기록" 형식으로 변경
      expect(find.textContaining('증상 기록'), findsNothing);
    });

    testWidgets('stateRecords total>0이면 기록 섹션 표시', (tester) async {
      final verdict = EatVerdict.caution(foodName: '된장찌개');
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SingleChildScrollView(
              child: SizedBox(
                width: 343,
                child: VerdictDetailCard(verdict: verdict),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      // Figma 재정합: "N개의 증상 기록" 형식 (caution 샘플 total=2)
      expect(find.text('2개의 증상 기록'), findsOneWidget);
    });

    testWidgets('substitutes 빈배열이면 대체음식 섹션 숨김', (tester) async {
      final verdict = EatVerdict.recommend(foodName: '두부');
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SizedBox(
              width: 343,
              child: VerdictDetailCard(verdict: verdict),
            ),
          ),
        ),
      );
      await tester.pump();

      // Figma 재정합: 헤더 텍스트 "대체 음식 추천"으로 변경
      expect(find.text('대체 음식 추천'), findsNothing);
    });

    testWidgets('substitutes 있으면 대체음식 섹션 표시', (tester) async {
      final verdict = EatVerdict.risk(foodName: '커피');
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SingleChildScrollView(
              child: SizedBox(
                width: 343,
                child: VerdictDetailCard(verdict: verdict),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      // Figma 재정합: 헤더 텍스트 "대체 음식 추천"으로 변경
      expect(find.text('대체 음식 추천'), findsOneWidget);
      expect(find.text('디카페인 커피'), findsOneWidget);
    });
  });

  group('VerdictResultScreen — 하단 여백 (#283)', () {
    testWidgets('끝까지 스크롤하면 근거 링크가 하단 고정 영역에 가려지지 않는다', (tester) async {
      // 3버튼 내비게이션 바(48)가 있는 edge-to-edge 기기를 흉내 낸다.
      tester.view.physicalSize = const Size(375, 600);
      tester.view.devicePixelRatio = 1.0;
      tester.view.padding = const FakeViewPadding(bottom: 48);
      tester.view.viewPadding = const FakeViewPadding(bottom: 48);
      addTearDown(tester.view.reset);

      final verdict = EatVerdict.caution(foodName: '된장찌개');
      await tester.pumpWidget(
        _wrap(VerdictResultScreen(verdict: verdict, onRetry: () {})),
      );
      await tester.pumpAndSettle();
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -5000),
      );
      await tester.pumpAndSettle();

      // 하단 고정 영역은 페이드 그라데이션부터 시작한다. 링크가 그 위에
      // 있어야 흐려지거나 가려지지 않는다.
      expect(_fadeOverlay, findsOneWidget);
      expect(
        tester.getBottomLeft(find.byType(MedicalSourcesLink)).dy,
        lessThanOrEqualTo(tester.getTopLeft(_fadeOverlay).dy),
      );
    });
  });

  group('VerdictResultScreen — 하단 그라데이션 터치 (#290)', () {
    // 대체 음식 카드의 중심이 [targetY]에 오도록 스크롤한 뒤 그 지점을 탭한다.
    Future<VerdictSubstitute?> tapSubstituteAt(
      WidgetTester tester,
      double Function() targetY,
    ) async {
      tester.view.physicalSize = const Size(375, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      VerdictSubstitute? selected;
      await tester.pumpWidget(
        _wrap(
          VerdictResultScreen(
            verdict: EatVerdict.caution(foodName: '된장찌개'),
            onRetry: () {},
            onSubstituteTap: (substitute) => selected = substitute,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final substitute = find.text('저염 된장찌개');
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position;
      position.jumpTo(
        position.pixels + tester.getCenter(substitute).dy - targetY(),
      );
      await tester.pump();
      expect(tester.getCenter(substitute).dy, closeTo(targetY(), 0.1));

      await tester.tapAt(tester.getCenter(substitute));
      await tester.pump();
      return selected;
    }

    testWidgets('페이드 구간에 걸친 대체 음식을 탭할 수 있다', (tester) async {
      final selected = await tapSubstituteAt(
        tester,
        () => tester.getTopLeft(_fadeOverlay).dy + 24,
      );

      expect(selected?.name, '저염 된장찌개');
    });

    testWidgets('면책 고지에 가려진 대체 음식은 탭되지 않는다', (tester) async {
      final selected = await tapSubstituteAt(
        tester,
        () => tester.getCenter(find.byType(MedicalDisclaimer)).dy,
      );

      expect(selected, isNull);
    });

    testWidgets('면책 고지와 CTA 사이에 가려진 대체 음식은 탭되지 않는다', (tester) async {
      final selected = await tapSubstituteAt(
        tester,
        () => tester.getBottomLeft(find.byType(MedicalDisclaimer)).dy + 12,
      );

      expect(selected, isNull);
    });

    testWidgets('페이드 구간에서 드래그해도 본문이 스크롤된다', (tester) async {
      tester.view.physicalSize = const Size(375, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _wrap(
          VerdictResultScreen(
            verdict: EatVerdict.caution(foodName: '된장찌개'),
            onRetry: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position;
      expect(position.pixels, 0);

      await tester.dragFrom(
        tester.getTopLeft(_fadeOverlay) + const Offset(187, 24),
        const Offset(0, -100),
      );
      await tester.pumpAndSettle();

      expect(position.pixels, greaterThan(0));
    });
  });
}
