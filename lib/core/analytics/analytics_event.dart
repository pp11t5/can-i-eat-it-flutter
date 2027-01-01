/// GA 키. [eventName] 문자열은 대시보드 키이므로 임의 변경 금지.
///
/// [firstVerdictChecked]는 판정 성공마다, [firstMealRecorded]는 신규 식사
/// 저장마다 보낸다.
/// 계정당 첫 횟수는 [accountFirstVerdictChecked], [accountFirstMealRecorded].
///
/// [allowedParams]에 없는 파라미터는 전송 전에 버려진다. 음식명·메모·이메일처럼
/// 사용자가 입력한 값의 키는 추가하지 않는다.
enum FunnelEvent {
  signUp('sign_up', allowedParams: {'provider'}),
  onboardingCompleted('onboarding_completed'),
  firstVerdictChecked('first_verdict_checked', allowedParams: {'level'}),
  firstMealRecorded('first_meal_recorded'),
  accountFirstVerdictChecked(
    'account_first_verdict_checked',
    allowedParams: {'level'},
  ),
  accountFirstMealRecorded('account_first_meal_recorded'),
  symptomResponse('symptom_response'),
  reportViewed('report_viewed');

  const FunnelEvent(this.eventName, {this.allowedParams = const {}});
  final String eventName;
  final Set<String> allowedParams;
}

/// 퍼널 밖의 계측 키. 문자열은 대시보드 키이므로 임의 변경 금지.
///
/// [allowedParams] 규칙은 [FunnelEvent]와 같다.
enum AnalyticsEvent {
  searchScreenViewed(
    'search_screen_viewed',
    allowedParams: {'from_meal_record'},
  ),
  mealRecordFailed(
    'meal_record_failed',
    allowedParams: {'reason', 'is_new_meal'},
  ),

  // 사진 인식 퍼널: 진입 → 촬영 → 인식 결과 → 후보 선택 / 직접 검색 이탈.
  photoScreenViewed(
    'photo_screen_viewed',
    allowedParams: {'from_meal_record'},
  ),
  photoCaptured('photo_captured', allowedParams: {'from_meal_record'}),
  photoRecognized(
    'photo_recognized',
    allowedParams: {'result', 'candidate_count'},
  ),
  photoCandidateSelected(
    'photo_candidate_selected',
    allowedParams: {'from_meal_record', 'rank', 'candidate_count'},
  ),
  photoSearchFallback(
    'photo_search_fallback',
    allowedParams: {'from_meal_record', 'after'},
  );

  const AnalyticsEvent(this.eventName, {this.allowedParams = const {}});
  final String eventName;
  final Set<String> allowedParams;
}
