// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'inquiry_dtos.freezed.dart';
part 'inquiry_dtos.g.dart';

/// `POST /inquiries/{feature|bug|other}` 요청 DTO.
///
/// [imageSessionIds]는 오류 신고(`/inquiries/bug`)에서만 보낸다.
@freezed
abstract class InquiryRequestDto with _$InquiryRequestDto {
  const factory InquiryRequestDto({
    required String content,
    @JsonKey(includeIfNull: false) String? email,
    @JsonKey(includeIfNull: false) List<int>? imageSessionIds,
  }) = _InquiryRequestDto;

  factory InquiryRequestDto.fromJson(Map<String, dynamic> json) =>
      _$InquiryRequestDtoFromJson(json);
}

/// `POST /inquiries/images/presign` 요청 DTO.
@freezed
abstract class InquiryImagePresignRequestDto
    with _$InquiryImagePresignRequestDto {
  @JsonSerializable(explicitToJson: true)
  const factory InquiryImagePresignRequestDto({
    required List<InquiryImageUploadDto> images,
  }) = _InquiryImagePresignRequestDto;

  factory InquiryImagePresignRequestDto.fromJson(Map<String, dynamic> json) =>
      _$InquiryImagePresignRequestDtoFromJson(json);
}

/// 업로드할 사진 1장의 메타데이터.
@freezed
abstract class InquiryImageUploadDto with _$InquiryImageUploadDto {
  const factory InquiryImageUploadDto({
    required String fileName,
    required String contentType,
    required int contentLength,
  }) = _InquiryImageUploadDto;

  factory InquiryImageUploadDto.fromJson(Map<String, dynamic> json) =>
      _$InquiryImageUploadDtoFromJson(json);
}

/// `POST /inquiries/images/presign` 응답 DTO. 요청한 사진 순서대로 온다.
@freezed
abstract class InquiryImagePresignResponseDto
    with _$InquiryImagePresignResponseDto {
  const factory InquiryImagePresignResponseDto({
    required List<InquiryImagePresignedDto> uploads,
  }) = _InquiryImagePresignResponseDto;

  factory InquiryImagePresignResponseDto.fromJson(Map<String, dynamic> json) =>
      _$InquiryImagePresignResponseDtoFromJson(json);
}

/// 사진 1장의 업로드 세션.
@freezed
abstract class InquiryImagePresignedDto with _$InquiryImagePresignedDto {
  const factory InquiryImagePresignedDto({
    required int sessionId,
    required String uploadUrl,
  }) = _InquiryImagePresignedDto;

  factory InquiryImagePresignedDto.fromJson(Map<String, dynamic> json) =>
      _$InquiryImagePresignedDtoFromJson(json);
}
