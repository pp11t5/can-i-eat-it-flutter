import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:can_i_eat_it/core/push/rich_push_submit_signal.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  void mockTakeSubmitted(Object? Function() answer) {
    messenger.setMockMethodCallHandler(richPushSubmitChannel, (call) async {
      if (call.method == 'takeSubmitted') return answer();
      return null;
    });
  }

  tearDown(() {
    richPushSubmitChannel.setMethodCallHandler(null);
    messenger.setMockMethodCallHandler(richPushSubmitChannel, null);
  });

  group('RichPushSubmitSignal.consume', () {
    test('네이티브에 전송 성공이 있으면 한 번 갱신한다', () async {
      mockTakeSubmitted(() => true);
      var calls = 0;
      await RichPushSubmitSignal(onSubmitted: () => calls++).consume();
      expect(calls, 1);
    });

    test('전송 성공이 없으면 갱신하지 않는다', () async {
      mockTakeSubmitted(() => false);
      var calls = 0;
      await RichPushSubmitSignal(onSubmitted: () => calls++).consume();
      expect(calls, 0);
    });

    test('채널이 없는 플랫폼(iOS)은 조용히 넘어간다', () async {
      var calls = 0;
      await RichPushSubmitSignal(onSubmitted: () => calls++).consume();
      expect(calls, 0);
    });
  });

  group('RichPushSubmitSignal.listen', () {
    test('onSubmitted 이벤트를 받으면 플래그를 가져가 갱신한다', () async {
      var pending = true;
      mockTakeSubmitted(() {
        final value = pending;
        pending = false;
        return value;
      });
      var calls = 0;
      RichPushSubmitSignal(onSubmitted: () => calls++).listen();

      await messenger.handlePlatformMessage(
        richPushSubmitChannel.name,
        const StandardMethodCodec()
            .encodeMethodCall(const MethodCall('onSubmitted')),
        (_) {},
      );

      expect(calls, 1);
      expect(pending, isFalse);
    });
  });
}
