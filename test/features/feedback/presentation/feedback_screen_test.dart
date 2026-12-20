import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:can_i_eat_it/app/widgets/app_button.dart';
import 'package:can_i_eat_it/features/feedback/data/feedback_providers.dart';
import 'package:can_i_eat_it/features/feedback/domain/entities/feedback.dart';
import 'package:can_i_eat_it/features/feedback/domain/repositories/feedback_repository.dart';
import 'package:can_i_eat_it/features/feedback/presentation/screens/feedback_screen.dart';

class _FakeRepository implements FeedbackRepository {
  @override
  Future<void> submit(FeedbackSubmission submission) async {}
}

void main() {
  /// [origin]에서 의견 보내기를 열고 제출까지 마친다.
  Future<void> submitFrom(WidgetTester tester, String origin) async {
    final router = GoRouter(
      initialLocation: origin,
      routes: [
        GoRoute(path: '/', builder: (_, __) => const Text('홈 화면')),
        GoRoute(path: '/mypage', builder: (_, __) => const Text('마이 화면')),
        GoRoute(
          path: FeedbackScreen.routePath,
          builder: (_, __) => const FeedbackScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // ignore: scoped_providers_should_specify_dependencies
          feedbackRepositoryProvider.overrideWithValue(_FakeRepository()),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.push(FeedbackScreen.routePath);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '의견');
    await tester.pump();
    await tester.tap(find.widgetWithText(AppButton, '의견 보내기'));
    await tester.pumpAndSettle();
    expect(find.text('소중한 의견 감사해요.'), findsOneWidget);
  }

  for (final origin in ['/', '/mypage']) {
    testWidgets('$origin에서 열어도 나가기를 누르면 마이페이지로 간다', (tester) async {
      await submitFrom(tester, origin);

      await tester.tap(find.text('나가기'));
      await tester.pumpAndSettle();

      expect(find.byType(FeedbackScreen), findsNothing);
      expect(find.text('마이 화면'), findsOneWidget);
    });
  }

  testWidgets('계속 작성을 누르면 화면에 남아 입력을 비운다', (tester) async {
    await submitFrom(tester, '/');

    await tester.tap(find.text('계속 작성'));
    await tester.pumpAndSettle();

    expect(find.byType(FeedbackScreen), findsOneWidget);
    expect(find.text('의견'), findsNothing);
  });
}
