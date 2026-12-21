import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:can_i_eat_it/features/app_review/domain/review_prompt_store.dart';

/// [FlutterSecureStorage] 기반 [ReviewPromptStore].
///
/// 키: `app_review.meal_record_count_v1.<userId>`,
/// `app_review.last_requested_at_v1.<userId>` (UTC ISO-8601).
class SecureStorageReviewPromptStore implements ReviewPromptStore {
  SecureStorageReviewPromptStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static String _countKey(String userId) =>
      'app_review.meal_record_count_v1.$userId';
  static String _requestedAtKey(String userId) =>
      'app_review.last_requested_at_v1.$userId';

  @override
  Future<int> incrementMealRecordCount(String userId) async {
    final key = _countKey(userId);
    final current = int.tryParse(await _storage.read(key: key) ?? '') ?? 0;
    final next = current + 1;
    await _storage.write(key: key, value: '$next');
    return next;
  }

  @override
  Future<DateTime?> lastRequestedAt(String userId) async {
    final raw = await _storage.read(key: _requestedAtKey(userId));
    return raw == null ? null : DateTime.tryParse(raw);
  }

  @override
  Future<void> saveRequestedAt(String userId, DateTime requestedAt) {
    return _storage.write(
      key: _requestedAtKey(userId),
      value: requestedAt.toUtc().toIso8601String(),
    );
  }
}
