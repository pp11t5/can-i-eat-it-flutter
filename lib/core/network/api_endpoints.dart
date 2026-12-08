/// 서버 API 엔드포인트 경로 상수 (ADR-0007 §3-1 (5)).
///
/// placeholder 를 제거하고 실 경로로 교체했다.
/// provider 치환이 필요한 경로는 정적 메서드로 제공한다.
class ApiEndpoints {
  const ApiEndpoints._();

  // ---------------------------------------------------------------------------
  // Auth
  // ---------------------------------------------------------------------------

  /// 소셜 로그인. `{provider}` 는 [authLogin] 으로 치환.
  static const String _authLoginTemplate = '/auth/{provider}/login';

  /// `POST /auth/{provider}/login`
  static String authLogin(String provider) =>
      _authLoginTemplate.replaceFirst('{provider}', provider);

  /// `POST /auth/refresh`
  static const String authRefresh = '/auth/refresh';

  /// `GET /auth/me`
  static const String authMe = '/auth/me';

  /// `POST /auth/logout`
  static const String authLogout = '/auth/logout';

  /// `DELETE /auth/withdraw`
  static const String authWithdraw = '/auth/withdraw';

  /// 소셜 계정 복구. `{provider}` 는 [authRecover] 로 치환.
  static const String _authRecoverTemplate = '/auth/{provider}/recover';

  /// `POST /auth/{provider}/recover`
  static String authRecover(String provider) =>
      _authRecoverTemplate.replaceFirst('{provider}', provider);

  // ---------------------------------------------------------------------------
  // Gate (온보딩 · 약관)
  // ---------------------------------------------------------------------------

  /// `GET/POST /consent`
  static const String consent = '/consent';

  /// `GET /consent/terms` — 약관 목록(TermResponseDTO[]). termId 조인용.
  static const String consentTerms = '/consent/terms';

  /// `PATCH /consent/marketing/toggle` — 마케팅 정보 수신 동의 토글(바디 없는 flip).
  static const String consentMarketingToggle = '/consent/marketing/toggle';

  /// `POST /onboarding`
  static const String onboarding = '/onboarding';

  /// `GET /onboarding/status`
  static const String onboardingStatus = '/onboarding/status';

  // ---------------------------------------------------------------------------
  // Food
  // ---------------------------------------------------------------------------

  /// `GET /foods/search`
  static const String foodsSearch = '/foods/search';

  /// `GET /foods/recent`
  static const String foodsRecent = '/foods/recent';

  /// `GET /foods/top-searched`
  static const String foodsTopSearched = '/foods/top-searched';

  /// 최근 검색 항목 삭제. `{id}` 는 [foodsRecentItem] 으로 치환.
  static const String _foodsRecentItemTemplate = '/foods/recent/{id}';

  /// `DELETE /foods/recent/{id}`
  static String foodsRecentItem(int id) =>
      _foodsRecentItemTemplate.replaceFirst('{id}', id.toString());

  // ---------------------------------------------------------------------------
  // Food — 판정 (W3-3, judgment 2엔드포인트)
  // ---------------------------------------------------------------------------

  /// `GET /foods/judgment?name=`
  ///
  /// baseUrl = https://…/api/v1 이므로 prefix 없이 `/foods/judgment` 사용.
  /// (기존 search/recent와 동일 prefix 규칙 — R1 정합)
  static const String foodsJudgmentByText = '/foods/judgment';

  /// by-id 판정 경로 템플릿. [foodsJudgmentById] 로 치환.
  static const String _foodsJudgmentByIdTemplate =
      '/foods/{foodExternalId}/judgment';

  /// `GET /foods/{foodExternalId}/judgment`
  static String foodsJudgmentById(String foodExternalId) =>
      _foodsJudgmentByIdTemplate.replaceFirst(
          '{foodExternalId}', foodExternalId);

  // ---------------------------------------------------------------------------
  // Meal (신 계약: /meal-records + /timeline)
  // ---------------------------------------------------------------------------

  /// `POST /meal-records` (신규 식사, by-text)
  static const String mealRecords = '/meal-records';

  /// `GET /meal-records/{id}` · `DELETE /meal-records/{id}`
  static String mealRecordItem(String id) => '/meal-records/$id';

  /// `GET /meal-records/foods/{foodId}` · `DELETE /meal-records/foods/{foodId}`
  static String mealRecordFood(String foodId) => '/meal-records/foods/$foodId';

  /// POST 신규 식사(by-id) 경로. `/meal-records/foods/{foodExternalId}` —
  /// [mealRecordFood]와 문자열이 같지만(그쪽은 GET 상세·DELETE) POST는 신규 식사
  /// 생성 semantics이므로 드리프트 방지를 위해 별도 이름의 빌더로 분리한다.
  ///
  /// `POST /meal-records/foods/{foodExternalId}`
  static String mealRecordsByFoodId(String foodExternalId) =>
      '/meal-records/foods/$foodExternalId';

  /// `POST /meal-records/{mealRecordId}/foods` (기존 식사에 텍스트 음식 추가)
  static String mealRecordFoods(String mealRecordId) =>
      '/meal-records/$mealRecordId/foods';

  /// `POST /meal-records/{mealRecordId}/foods/{foodExternalId}` (기존 식사에 ID 음식 추가)
  static String mealRecordFoodById(
    String mealRecordId,
    String foodExternalId,
  ) =>
      '/meal-records/$mealRecordId/foods/$foodExternalId';

  /// `GET /meal-records/candidates`
  static const String mealRecordCandidates = '/meal-records/candidates';

  /// `GET /timeline?date=YYYY-MM-DD`
  static const String timeline = '/timeline';

  /// `GET /timeline/weekly?date=YYYY-MM-DD`
  ///
  /// @deprecated Swagger에서 제거됨. [timelineMonthly] 사용. (B1에서 사용처 제거 예정)
  static const String timelineWeekly = '/timeline/weekly';

  /// `GET /timeline/monthly?month=YYYY-MM` — 월 판정 집계(MonthlyJudgementResponseDTO[]).
  static const String timelineMonthly = '/timeline/monthly';

  // ---------------------------------------------------------------------------
  // Food Dictionary (W6-1, 내 도감)
  // ---------------------------------------------------------------------------

  /// `GET /dictionary/safe?cursor&size`
  static const String dictionarySafe = '/dictionary/safe';

  /// `GET /dictionary/caution-risk?cursor&size`
  static const String dictionaryCautionRisk = '/dictionary/caution-risk';

  /// `GET /dictionary/count`
  static const String dictionaryCount = '/dictionary/count';

  // ---------------------------------------------------------------------------
  // Symptoms
  // ---------------------------------------------------------------------------

  /// `POST /symptoms`
  static const String symptoms = '/symptoms';

  /// `GET /symptoms/{id}` · `PUT /symptoms/{id}` · `DELETE /symptoms/{id}`
  static String symptomItem(String id) => '/symptoms/$id';

  /// `PATCH /symptoms/{id}/memo`
  static String symptomMemo(String id) => '/symptoms/$id/memo';

  // ---------------------------------------------------------------------------
  // Health
  // ---------------------------------------------------------------------------

  /// `GET/POST /health`
  static const String health = '/health';

  // ---------------------------------------------------------------------------
  // FCM (W5 푸시)
  // ---------------------------------------------------------------------------

  /// `POST /fcm/tokens` · `DELETE /fcm/tokens`
  ///
  /// baseUrl = https://…/api/v1 이므로 prefix 없이 `/fcm/tokens` 사용.
  static const String fcmTokens = '/fcm/tokens';

  // ---------------------------------------------------------------------------
  // Notifications (W5-6)
  // ---------------------------------------------------------------------------

  /// `GET /notifications/settings` — 마케팅 동의 값(`marketingEnabled`) 조회용.
  static const String notificationSettings = '/notifications/settings';

  // ---------------------------------------------------------------------------
  // Weekly Report (W6-5, 마이페이지 주간 리포트)
  // ---------------------------------------------------------------------------

  /// `GET /my-page/reports`
  static const String myPageReports = '/my-page/reports';

  // ---------------------------------------------------------------------------
  // My Page Summary (W7, 홈·마이 실데이터)
  // ---------------------------------------------------------------------------

  /// `GET /my-page/summary`
  static const String myPageSummary = '/my-page/summary';

  /// `GET /users/me/streak` — 홈 인사말의 현재 편안한 증상 기록 연속일.
  static const String myStreak = '/users/me/streak';

  /// `GET /my-page/profile`
  static const String myPageProfile = '/my-page/profile';

  /// `PATCH /my-page/nickname` — 닉네임 변경(NicknameUpdateRequestDTO{nickname}).
  static const String myPageNickname = '/my-page/nickname';

  /// `GET /my-page/health-info` · `PATCH /my-page/health-info`
  static const String myPageHealthInfo = '/my-page/health-info';

  // ---------------------------------------------------------------------------
  // Meal — minor EP (W7, 홈 화면 배지·최근 식사)
  // ---------------------------------------------------------------------------

  /// `GET /meal-records/unrecorded-count`
  static const String mealRecordsUnrecordedCount =
      '/meal-records/unrecorded-count';

  /// `GET /meal-records/recent-foods`
  static const String mealRecordsRecentFoods = '/meal-records/recent-foods';

  // ---------------------------------------------------------------------------
  // Food — minor EP (W7, 이전 증상 이력·카테고리, UI 배선 defer)
  // ---------------------------------------------------------------------------

  /// 음식별 증상 이력 경로 템플릿. [foodSymptoms] 로 치환.
  static const String _foodSymptomsTemplate =
      '/foods/{foodExternalId}/symptoms';

  /// `GET /foods/{foodExternalId}/symptoms`
  static String foodSymptoms(String foodExternalId) =>
      _foodSymptomsTemplate.replaceFirst('{foodExternalId}', foodExternalId);

  /// `GET /foods/categories`
  static const String foodCategories = '/foods/categories';

  // ---------------------------------------------------------------------------
  // Inquiry (의견 보내기)
  // ---------------------------------------------------------------------------

  /// `POST /inquiries/feature` — 기능 제안 접수.
  static const String inquiryFeature = '/inquiries/feature';

  /// `POST /inquiries/bug` — 오류 신고 접수 (사진 업로드 세션 ID 최대 3개).
  static const String inquiryBug = '/inquiries/bug';

  /// `POST /inquiries/other` — 기타 문의 접수.
  static const String inquiryOther = '/inquiries/other';

  /// `POST /inquiries/images/presign` — 사진 업로드 URL 발급.
  static const String inquiryImagePresign = '/inquiries/images/presign';

  /// 사진 업로드 완료 경로 템플릿. [inquiryImageComplete] 로 치환.
  static const String _inquiryImageCompleteTemplate =
      '/inquiries/images/{sessionId}/complete';

  /// `POST /inquiries/images/{sessionId}/complete`
  static String inquiryImageComplete(int sessionId) =>
      _inquiryImageCompleteTemplate.replaceFirst('{sessionId}', '$sessionId');
}
