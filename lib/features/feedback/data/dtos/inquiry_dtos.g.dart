// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inquiry_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_InquiryRequestDto _$InquiryRequestDtoFromJson(Map<String, dynamic> json) =>
    _InquiryRequestDto(
      content: json['content'] as String,
      email: json['email'] as String?,
      imageSessionIds: (json['imageSessionIds'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList(),
    );

Map<String, dynamic> _$InquiryRequestDtoToJson(_InquiryRequestDto instance) =>
    <String, dynamic>{
      'content': instance.content,
      if (instance.email case final value?) 'email': value,
      if (instance.imageSessionIds case final value?) 'imageSessionIds': value,
    };

_InquiryImagePresignRequestDto _$InquiryImagePresignRequestDtoFromJson(
        Map<String, dynamic> json) =>
    _InquiryImagePresignRequestDto(
      images: (json['images'] as List<dynamic>)
          .map((e) => InquiryImageUploadDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$InquiryImagePresignRequestDtoToJson(
        _InquiryImagePresignRequestDto instance) =>
    <String, dynamic>{
      'images': instance.images.map((e) => e.toJson()).toList(),
    };

_InquiryImageUploadDto _$InquiryImageUploadDtoFromJson(
        Map<String, dynamic> json) =>
    _InquiryImageUploadDto(
      fileName: json['fileName'] as String,
      contentType: json['contentType'] as String,
      contentLength: (json['contentLength'] as num).toInt(),
    );

Map<String, dynamic> _$InquiryImageUploadDtoToJson(
        _InquiryImageUploadDto instance) =>
    <String, dynamic>{
      'fileName': instance.fileName,
      'contentType': instance.contentType,
      'contentLength': instance.contentLength,
    };

_InquiryImagePresignResponseDto _$InquiryImagePresignResponseDtoFromJson(
        Map<String, dynamic> json) =>
    _InquiryImagePresignResponseDto(
      uploads: (json['uploads'] as List<dynamic>)
          .map((e) =>
              InquiryImagePresignedDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$InquiryImagePresignResponseDtoToJson(
        _InquiryImagePresignResponseDto instance) =>
    <String, dynamic>{
      'uploads': instance.uploads,
    };

_InquiryImagePresignedDto _$InquiryImagePresignedDtoFromJson(
        Map<String, dynamic> json) =>
    _InquiryImagePresignedDto(
      sessionId: (json['sessionId'] as num).toInt(),
      uploadUrl: json['uploadUrl'] as String,
    );

Map<String, dynamic> _$InquiryImagePresignedDtoToJson(
        _InquiryImagePresignedDto instance) =>
    <String, dynamic>{
      'sessionId': instance.sessionId,
      'uploadUrl': instance.uploadUrl,
    };
