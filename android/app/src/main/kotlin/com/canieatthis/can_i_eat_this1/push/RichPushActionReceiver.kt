package com.canieatthis.can_i_eat_this1.push

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import androidx.core.app.RemoteInput
import androidx.work.Constraints
import androidx.work.ExistingWorkPolicy
import androidx.work.NetworkType
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.OutOfQuotaPolicy
import androidx.work.WorkManager
import androidx.work.workDataOf

class RichPushActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val mealId = intent.getStringExtra(RichPushNotificationBuilder.EXTRA_MEAL_ID)
            ?.trim()
            .orEmpty()
        if (mealId.isEmpty()) return

        when (intent.action) {
            RichPushNotificationBuilder.ACTION_INTENSITY -> {
                val index = intent.getStringExtra(RichPushNotificationBuilder.EXTRA_INTENSITY)
                    ?.toIntOrNull() ?: return
                val draft = RichPushDraftStore.load(context, mealId) ?: return
                val updated = draft.copy(
                    intensityIndex = index.coerceIn(0, RichPushMapping.states.lastIndex),
                )
                RichPushDraftStore.save(context, updated)
                RichPushNotificationBuilder.post(context, updated)
            }
            RichPushNotificationBuilder.ACTION_CHIP -> {
                val chip = intent.getStringExtra(RichPushNotificationBuilder.EXTRA_CHIP) ?: return
                val draft = RichPushDraftStore.load(context, mealId) ?: return
                val updated = draft.copy(
                    symptomTypes = RichPushMapping.toggleChip(draft.symptomTypes, chip),
                )
                RichPushDraftStore.save(context, updated)
                RichPushNotificationBuilder.post(context, updated)
            }
            RichPushNotificationBuilder.ACTION_DISMISS -> {
                RichPushNotificationBuilder.cancel(context, mealId)
                RichPushDraftStore.clear(context, mealId)
            }
            RichPushNotificationBuilder.ACTION_MEMO -> {
                val memo = RemoteInput.getResultsFromIntent(intent)
                    ?.getCharSequence(RichPushNotificationBuilder.REMOTE_INPUT_MEMO)
                    ?.toString()
                    ?.trim()
                    .orEmpty()
                val draft = RichPushDraftStore.load(context, mealId)
                if (draft == null) {
                    RichPushNotificationBuilder.cancel(context, mealId)
                    return
                }
                val updated = draft.copy(memo = memo)
                RichPushDraftStore.save(context, updated)
                // 같은 ID로 다시 띄워야 RemoteInput 입력 UI가 닫힌다.
                RichPushNotificationBuilder.post(context, updated)
            }
            RichPushNotificationBuilder.ACTION_COMPLETE -> {
                enqueueSubmit(context, mealId)
                // 전송은 저장된 draft로 Worker가 이어서 한다.
                RichPushNotificationBuilder.cancel(context, mealId)
            }
        }
    }

    private fun enqueueSubmit(context: Context, mealId: String) {
        val request = OneTimeWorkRequestBuilder<RichPushSubmitWorker>()
            .setInputData(workDataOf(RichPushSubmitWorker.KEY_MEAL_ID to mealId))
            .setExpedited(OutOfQuotaPolicy.RUN_AS_NON_EXPEDITED_WORK_REQUEST)
            .setConstraints(
                Constraints.Builder()
                    .setRequiredNetworkType(NetworkType.CONNECTED)
                    .build(),
            )
            .build()
        WorkManager.getInstance(context).enqueueUniqueWork(
            "rich-push-submit-$mealId",
            ExistingWorkPolicy.KEEP,
            request,
        )
    }
}
