import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:can_i_eat_it/core/config/flavor_config.dart';
import 'package:can_i_eat_it/core/network/dio_client.dart';
import 'package:can_i_eat_it/features/feedback/data/repositories/feedback_repository_impl.dart';
import 'package:can_i_eat_it/features/feedback/data/sources/feedback_guide_store.dart';
import 'package:can_i_eat_it/features/feedback/data/sources/feedback_image_picker.dart';
import 'package:can_i_eat_it/features/feedback/domain/repositories/feedback_repository.dart';

part 'feedback_providers.g.dart';

/// 테스트: `feedbackRepositoryProvider.overrideWithValue(fake)`.
@riverpod
FeedbackRepository feedbackRepository(Ref ref) {
  final config = FlavorConfig.current;
  return FeedbackRepositoryImpl(
    dio: ref.watch(dioProvider),
    uploadDio: Dio(
      BaseOptions(
        connectTimeout: config.connectTimeout,
        receiveTimeout: config.receiveTimeout,
      ),
    ),
  );
}

@riverpod
FeedbackImagePicker feedbackImagePicker(Ref ref) => DeviceFeedbackImagePicker();

@Riverpod(keepAlive: true)
FeedbackGuideStore feedbackGuideStore(Ref ref) =>
    SecureStorageFeedbackGuideStore();
