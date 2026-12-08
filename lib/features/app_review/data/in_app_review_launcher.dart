import 'package:in_app_review/in_app_review.dart';

import 'package:can_i_eat_it/features/app_review/domain/review_launcher.dart';

/// `in_app_review` 기반 [ReviewLauncher].
class InAppReviewLauncher implements ReviewLauncher {
  InAppReviewLauncher({InAppReview? inAppReview})
      : _inAppReview = inAppReview ?? InAppReview.instance;

  final InAppReview _inAppReview;

  @override
  Future<bool> isAvailable() => _inAppReview.isAvailable();

  @override
  Future<void> requestReview() => _inAppReview.requestReview();
}
