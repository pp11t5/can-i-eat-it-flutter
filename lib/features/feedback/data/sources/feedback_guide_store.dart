import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// 홈 "의견 보내기" 안내 노출 여부 저장소 (계정 단위).
abstract interface class FeedbackGuideStore {
  Future<bool> hasSeen(String userId);

  Future<void> markSeen(String userId);
}

/// [FlutterSecureStorage] 기반 [FeedbackGuideStore].
///
/// 키: `feedback.home_guide_seen_v1.<userId>`
class SecureStorageFeedbackGuideStore implements FeedbackGuideStore {
  SecureStorageFeedbackGuideStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static String _key(String userId) => 'feedback.home_guide_seen_v1.$userId';

  @override
  Future<bool> hasSeen(String userId) async =>
      await _storage.read(key: _key(userId)) == '1';

  @override
  Future<void> markSeen(String userId) =>
      _storage.write(key: _key(userId), value: '1');
}
