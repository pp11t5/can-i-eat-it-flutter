import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:can_i_eat_it/app/theme/app_colors.dart';
import 'package:can_i_eat_it/app/theme/app_text_styles.dart';
import 'package:can_i_eat_it/app/widgets/confirm_modal.dart';
import 'package:can_i_eat_it/core/monitoring/error_reporter.dart';
import 'package:can_i_eat_it/features/auth/presentation/providers/auth_providers.dart';
import 'package:can_i_eat_it/features/feedback/data/feedback_providers.dart';
import 'package:can_i_eat_it/features/feedback/presentation/screens/feedback_screen.dart';

/// 홈 진입 시 "의견 보내기" 안내를 계정당 한 번 띄운다.
///
/// 띄우기 전에 본 것으로 기록한다 — 안내 도중 앱이 종료돼도 다시 뜨지 않는다.
/// `바로 작성하기`를 누르면 의견 보내기 화면으로 이동한다.
Future<void> showFeedbackGuideOnce(BuildContext context, WidgetRef ref) async {
  final userId = ref.read(authControllerProvider).valueOrNull?.userId;
  if (userId == null || userId.isEmpty) return;

  final store = ref.read(feedbackGuideStoreProvider);
  try {
    if (await store.hasSeen(userId)) return;
    await store.markSeen(userId);
  } catch (e, st) {
    ref.read(errorReporterProvider).recordNonFatal(
          e,
          st,
          reason: 'feedback.home_guide_store',
        );
    return;
  }
  if (!context.mounted) return;

  final action = await showConfirmModal(
    context,
    title: '이제 의견을 제출할 수 있어요!',
    body: '마이페이지에 있는\n의견 보내기를 활용해주세요.',
    bodyStyle: AppTextStyles.body2Medium,
    primaryLabel: '바로 작성하기',
    primaryColor: AppColors.primary,
    secondaryLabel: '확인',
    layout: ConfirmModalLayout.horizontal,
  );
  if (action == ConfirmModalAction.primary && context.mounted) {
    await context.push(FeedbackScreen.routePath);
  }
}
