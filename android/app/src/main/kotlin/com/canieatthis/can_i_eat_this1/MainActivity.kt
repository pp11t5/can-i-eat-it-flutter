package com.canieatthis.can_i_eat_this1

import android.app.ActivityManager
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import com.canieatthis.can_i_eat_this1.auth.AuthTokenChannel
import com.canieatthis.can_i_eat_this1.push.RichPushLaunchHolder
import com.canieatthis.can_i_eat_this1.push.RichPushSubmitSignal
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val appSettingsChannel = "canieatit/app_settings"
    private val homeWidgetChannel = "canieatit/home_widget"
    private val homeWidgetClicks = "canieatit/home_widget/clicks"
    private val kakaoAuthChannel = "canieatit/kakao_auth"

    private var initialWidgetUri: String? = null
    private var widgetClickSink: EventChannel.EventSink? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        initialWidgetUri = widgetUriFrom(intent)
        RichPushLaunchHolder.capture(this, intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        RichPushLaunchHolder.capture(this, intent)
        val uri = widgetUriFrom(intent) ?: return
        val sink = widgetClickSink
        if (sink != null) {
            sink.success(uri)
        } else {
            initialWidgetUri = uri
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        AuthTokenChannel.register(messenger, this)
        RichPushLaunchHolder.register(messenger)
        RichPushSubmitSignal.register(messenger)

        MethodChannel(messenger, appSettingsChannel)
            .setMethodCallHandler { call, result ->
                if (call.method == "openNotificationSettings") {
                    try {
                        val settingsIntent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                        } else {
                            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                                .setData(Uri.fromParts("package", packageName, null))
                        }
                        settingsIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(settingsIntent)
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("OPEN_SETTINGS_FAILED", e.message, null)
                    }
                } else {
                    result.notImplemented()
                }
            }

        // 카카오톡 로그인 중 앱으로 돌아오면 SDK 인증 태스크가 결과 없이 남는다(#271).
        MethodChannel(messenger, kakaoAuthChannel)
            .setMethodCallHandler { call, result ->
                if (call.method == "closeAbandonedTalkAuth") {
                    result.success(closeAbandonedTalkAuth())
                } else {
                    result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, homeWidgetChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "write" -> {
                        val raw = call.arguments as? Map<*, *> ?: emptyMap<Any, Any>()
                        val data = raw.entries.associate { "${it.key}" to "${it.value}" }
                        HomeWidgetStore.write(this, data)
                        result.success(null)
                    }
                    "update" -> {
                        HomeWidgetStore.refresh(this)
                        result.success(null)
                    }
                    "getInitialUri" -> {
                        val uri = initialWidgetUri
                        initialWidgetUri = null
                        result.success(uri)
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, homeWidgetClicks)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    widgetClickSink = events
                    val pending = initialWidgetUri
                    if (pending != null) {
                        initialWidgetUri = null
                        events?.success(pending)
                    }
                }

                override fun onCancel(arguments: Any?) {
                    widgetClickSink = null
                }
            })
    }

    /**
     * 카카오 SDK의 TalkAuthCodeActivity로 시작하는 태스크가 남아 있으면 닫는다.
     *
     * MainActivity(taskAffinity="")와 TalkAuthCodeActivity(singleTask)는 다른 태스크라,
     * 사용자가 카카오톡에서 홈·최근 앱으로 돌아오면 인증 태스크가 결과 없이 남는다.
     * 정상 완료 시 SDK가 이 태스크를 먼저 지우므로, MainActivity가 앞에 있는데
     * 남아 있다면 버려진 것이다.
     */
    private fun closeAbandonedTalkAuth(): Boolean {
        val activityManager = getSystemService(ActivityManager::class.java) ?: return false
        var closed = false
        for (task in activityManager.appTasks) {
            val base = runCatching { task.taskInfo.baseActivity?.className }.getOrNull()
            if (base == TALK_AUTH_ACTIVITY) {
                task.finishAndRemoveTask()
                closed = true
            }
        }
        return closed
    }

    private fun widgetUriFrom(intent: Intent?): String? {
        val data = intent?.data?.toString() ?: return null
        return if (data.startsWith("canieatit://widget")) data else null
    }

    private companion object {
        const val TALK_AUTH_ACTIVITY = "com.kakao.sdk.flutter.TalkAuthCodeActivity"
    }
}
