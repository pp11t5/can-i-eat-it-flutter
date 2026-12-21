import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:can_i_eat_it/features/food_dictionary/presentation/controllers/dictionary_list_controller.dart';
import 'package:can_i_eat_it/features/home/data/home_providers.dart';
import 'package:can_i_eat_it/features/home_widget/data/home_widget_providers.dart';
import 'package:can_i_eat_it/features/meal_log/data/meal_log_providers.dart';

/// 앱 밖(리치 푸시)에서 증상이 저장된 뒤 홈·타임라인·도감 데이터를 다시 불러온다.
void refreshAfterExternalSymptomSubmit(WidgetRef ref) {
  ref.invalidate(timelineControllerProvider);
  ref.invalidate(monthlyControllerProvider);
  ref.invalidate(myStreakProvider);
  ref.invalidate(recentMealsProvider);
  ref.invalidate(unrecordedMealCountProvider);
  ref.invalidate(mealRecordDetailControllerProvider);
  invalidateDictionaryCaches(ref.invalidate);
  scheduleHomeWidgetSync(ref.read(homeWidgetControllerProvider));
}
