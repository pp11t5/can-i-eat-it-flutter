import 'dart:io';

import 'package:dio/dio.dart';

import 'package:can_i_eat_it/core/network/api_endpoints.dart';
import 'package:can_i_eat_it/core/network/failure_mapper.dart';
import 'package:can_i_eat_it/features/feedback/data/dtos/inquiry_dtos.dart';
import 'package:can_i_eat_it/features/feedback/domain/entities/feedback.dart';
import 'package:can_i_eat_it/features/feedback/domain/repositories/feedback_repository.dart';

/// [FeedbackRepository] 실 서버 구현.
///
/// 오류 신고 사진 흐름: 업로드 URL 발급 → 스토리지에 직접 PUT → 업로드 완료 확인
/// → 세션 ID를 담아 접수.
class FeedbackRepositoryImpl implements FeedbackRepository {
  /// [uploadDio]는 presigned URL 전용 — 인증 헤더 없이 스토리지에 직접 올린다.
  FeedbackRepositoryImpl({required Dio dio, required Dio uploadDio})
      : _dio = dio,
        _uploadDio = uploadDio;

  final Dio _dio;
  final Dio _uploadDio;

  @override
  Future<void> submit(FeedbackSubmission submission) async {
    try {
      final email = submission.email?.trim();
      final imageSessionIds = submission.type.requiresImage
          ? await _uploadImages(submission.imagePaths)
          : null;

      final response = await _dio.post<dynamic>(
        _endpointOf(submission.type),
        data: InquiryRequestDto(
          content: submission.content.trim(),
          email: email == null || email.isEmpty ? null : email,
          imageSessionIds: imageSessionIds,
        ).toJson(),
      );
      unwrapVoid(response);
    } on DioException catch (e) {
      throw FailureMapper.fromDioException(e);
    }
  }

  static String _endpointOf(FeedbackType type) => switch (type) {
        FeedbackType.feature => ApiEndpoints.inquiryFeature,
        FeedbackType.bug => ApiEndpoints.inquiryBug,
        FeedbackType.other => ApiEndpoints.inquiryOther,
      };

  /// 사진을 업로드하고 검증된 업로드 세션 ID 목록을 반환한다.
  Future<List<int>> _uploadImages(List<String> paths) async {
    if (paths.isEmpty) return const [];

    final files = [for (final path in paths) _ImageFile(path)];
    final metas = [for (final file in files) await file.toUploadDto()];

    final presign = unwrap<InquiryImagePresignResponseDto>(
      await _dio.post<dynamic>(
        ApiEndpoints.inquiryImagePresign,
        data: InquiryImagePresignRequestDto(images: metas).toJson(),
      ),
      (json) => InquiryImagePresignResponseDto.fromJson(
        json! as Map<String, dynamic>,
      ),
    );

    await Future.wait([
      for (var i = 0; i < files.length; i++)
        _uploadAndComplete(files[i], metas[i], presign.uploads[i]),
    ]);
    return [for (final upload in presign.uploads) upload.sessionId];
  }

  Future<void> _uploadAndComplete(
    _ImageFile file,
    InquiryImageUploadDto meta,
    InquiryImagePresignedDto upload,
  ) async {
    await _uploadDio.put<void>(
      upload.uploadUrl,
      data: file.openRead(),
      options: Options(
        contentType: meta.contentType,
        headers: {Headers.contentLengthHeader: meta.contentLength},
      ),
    );
    unwrapVoid(
      await _dio.post<dynamic>(
        ApiEndpoints.inquiryImageComplete(upload.sessionId),
      ),
    );
  }
}

/// 업로드할 기기 내 사진 파일.
class _ImageFile {
  _ImageFile(this.path) : _file = File(path);

  final String path;
  final File _file;

  Stream<List<int>> openRead() => _file.openRead();

  Future<InquiryImageUploadDto> toUploadDto() async => InquiryImageUploadDto(
        fileName: _file.uri.pathSegments.last,
        contentType: _contentTypeOf(path),
        contentLength: await _file.length(),
      );

  /// 서버 허용 형식(jpeg/png/webp). 사진 선택 시 재인코딩하므로 그 외는 jpeg로 본다.
  static String _contentTypeOf(String path) {
    final extension = path.split('.').last.toLowerCase();
    return switch (extension) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };
  }
}
