import 'package:image_picker/image_picker.dart';

/// 오류 화면 사진 선택 포트.
abstract interface class FeedbackImagePicker {
  /// 앨범에서 최대 [limit]장을 고르고 파일 경로를 반환한다. 취소하면 빈 목록.
  Future<List<String>> pick({required int limit});
}

/// `image_picker` 기반 [FeedbackImagePicker].
///
/// [_imageQuality]를 지정해 항상 재인코딩한다 — HEIC 등 서버 비허용 형식을
/// jpeg로 바꾸고, 사진 1장당 업로드 상한(10MB)보다 충분히 작게 만든다.
class DeviceFeedbackImagePicker implements FeedbackImagePicker {
  DeviceFeedbackImagePicker({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  static const double _maxDimension = 1920;
  static const int _imageQuality = 85;

  @override
  Future<List<String>> pick({required int limit}) async {
    final files = await _picker.pickMultiImage(
      limit: limit,
      maxWidth: _maxDimension,
      maxHeight: _maxDimension,
      imageQuality: _imageQuality,
    );
    return [for (final file in files.take(limit)) file.path];
  }
}
