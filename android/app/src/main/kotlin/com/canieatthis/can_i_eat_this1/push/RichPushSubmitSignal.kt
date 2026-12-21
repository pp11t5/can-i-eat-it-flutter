package com.canieatthis.can_i_eat_this1.push

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * 리치 푸시 증상 전송 성공을 Flutter에 알려 홈·타임라인을 다시 불러오게 한다(#273).
 *
 * 앱이 실행 중이면 `onSubmitted`를 바로 보내고, 백그라운드였다면 resume 시
 * Flutter가 `takeSubmitted`로 가져간다. 프로세스가 종료되면 콜드 스타트가
 * 어차피 새로 조회하므로 메모리 플래그로 충분하다.
 */
object RichPushSubmitSignal {
    const val CHANNEL_NAME = "canieatit/rich_push_submit"

    private val mainHandler = Handler(Looper.getMainLooper())

    @Volatile
    private var channel: MethodChannel? = null

    private var submitted = false

    fun register(messenger: BinaryMessenger) {
        val methodChannel = MethodChannel(messenger, CHANNEL_NAME)
        channel = methodChannel
        methodChannel.setMethodCallHandler { call, result ->
            if (call.method == "takeSubmitted") {
                result.success(take())
            } else {
                result.notImplemented()
            }
        }
    }

    @Synchronized
    fun markSubmitted() {
        submitted = true
        mainHandler.post { channel?.invokeMethod("onSubmitted", null) }
    }

    @Synchronized
    private fun take(): Boolean {
        val value = submitted
        submitted = false
        return value
    }
}
