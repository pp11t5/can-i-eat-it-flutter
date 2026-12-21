package com.canieatthis.can_i_eat_this1.push

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.os.Build
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.work.CoroutineWorker
import androidx.work.ForegroundInfo
import androidx.work.WorkerParameters
import com.canieatthis.can_i_eat_this1.R
import com.canieatthis.can_i_eat_this1.network.SymptomApiClient
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

class RichPushSubmitWorker(
    context: Context,
    params: WorkerParameters,
) : CoroutineWorker(context, params) {
    override suspend fun doWork(): Result = withContext(Dispatchers.IO) {
        val mealId = inputData.getString(KEY_MEAL_ID)?.trim().orEmpty()
        if (mealId.isEmpty()) return@withContext Result.failure()

        val draft = RichPushDraftStore.load(applicationContext, mealId)
            ?: return@withContext Result.failure()

        return@withContext try {
            val ok = SymptomApiClient(applicationContext).createSymptom(draft)
            if (ok) {
                RichPushNotificationBuilder.cancel(applicationContext, mealId)
                RichPushDraftStore.clear(applicationContext, mealId)
                RichPushSubmitSignal.markSubmitted()
                Result.success()
            } else {
                Log.w(TAG, "createSymptom returned false")
                Result.retry()
            }
        } catch (e: Exception) {
            Log.w(TAG, "createSymptom failed: ${e.javaClass.simpleName}")
            Result.retry()
        }
    }

    // Android 12 미만에서 expedited 작업은 포그라운드 서비스로 실행되어 알림이 필요하다.
    override suspend fun getForegroundInfo(): ForegroundInfo {
        val manager = applicationContext
            .getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(
                    FOREGROUND_CHANNEL_ID,
                    "증상 기록 전송",
                    NotificationManager.IMPORTANCE_LOW,
                ),
            )
        }
        val notification = NotificationCompat.Builder(applicationContext, FOREGROUND_CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle("증상 기록을 저장하고 있어요")
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setOngoing(true)
            .build()
        return ForegroundInfo(FOREGROUND_NOTIFICATION_ID, notification)
    }

    companion object {
        const val KEY_MEAL_ID = "mealRecordId"
        private const val TAG = "RichPushSubmit"
        private const val FOREGROUND_CHANNEL_ID = "rich_push_submit"
        private const val FOREGROUND_NOTIFICATION_ID = 0x7273
    }
}
