import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Android 리치 푸시 「기록 완료」 전송 성공 신호 채널.
const MethodChannel richPushSubmitChannel =
    MethodChannel('canieatit/rich_push_submit');

/// 앱 밖(리치 푸시)에서 저장된 증상 기록을 화면에 반영하기 위한 신호(#273).
///
/// 네이티브는 전송 성공 시 플래그를 세우고 `onSubmitted`를 보낸다.
/// 앱이 백그라운드였다면 resume 시 [consume]으로 플래그를 가져간다.
/// 채널이 없는 플랫폼(iOS·테스트)은 조용히 skip.
class RichPushSubmitSignal {
  RichPushSubmitSignal({
    required VoidCallback onSubmitted,
    MethodChannel channel = richPushSubmitChannel,
  })  : _onSubmitted = onSubmitted,
        _channel = channel;

  final VoidCallback _onSubmitted;
  final MethodChannel _channel;

  void listen() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onSubmitted') await consume();
    });
  }

  /// 대기 중인 전송 성공이 있으면 [onSubmitted]를 한 번 호출한다.
  Future<void> consume() async {
    try {
      final submitted = await _channel.invokeMethod<bool>('takeSubmitted');
      if (submitted == true) _onSubmitted();
    } on MissingPluginException {
      // iOS / 채널 미등록 테스트
    } catch (e) {
      debugPrint('[RichPush] takeSubmitted failed: $e');
    }
  }

  void dispose() => _channel.setMethodCallHandler(null);
}
