package com.fluxer

import android.app.NotificationManager
import android.content.Context
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodCall

/**
 * Fork: the reply action goes only onto the copy of a notification that Dart has just posted
 * (tyne-chat/tyne#1124).
 *
 * Upstream's `NotificationReplyBridge.attachReplyAction` reads the notification back from
 * `NotificationManager.activeNotifications`, rebuilds it with Reply and Mark as read, and posts it
 * again. The system applies a `notify` asynchronously, so a read a few milliseconds after Dart's
 * post can still return the previous version. Posted again, that copy replaced Dart's update, and
 * the new message disappeared from the notification (seen on a phone on 2026-12-05).
 *
 * Dart passes the time just before it posted ([FORK_ARG_POSTED_FROM_MS]). Until the listed copy was
 * posted at or after that time, this reads again every [FORK_POSTED_COPY_RETRY_MS], for up to
 * [FORK_POSTED_COPY_READS] reads, then gives up: a notification without the reply action is better
 * than one without its newest message. Without the argument it goes ahead at once, as upstream does.
 *
 * Calls [then] once, on the main thread: with true when the reply action may be attached.
 */
internal fun forkAfterPostedCopy(
    context: Context,
    id: Int?,
    tag: String?,
    call: MethodCall,
    then: (posted: Boolean) -> Unit,
) {
    if (id == null) {
        then(false)
        return
    }
    val manager = context.getSystemService(NotificationManager::class.java)
    ForkPostedCopyWait(
        postTimeOf = {
            runCatching {
                manager?.activeNotifications?.firstOrNull { status ->
                    status.id == id && (tag.isNullOrEmpty() || status.tag == tag)
                }?.postTime
            }.getOrNull()
        },
        delay = { ms, block -> forkMainHandler.postDelayed(block, ms) },
    ).run(call.argument<Number>(FORK_ARG_POSTED_FROM_MS)?.toLong(), then)
}

/** The method channel argument Dart sets: its clock, in ms since the epoch, before it posted. */
internal const val FORK_ARG_POSTED_FROM_MS = "forkPostedFromMs"

internal const val FORK_POSTED_COPY_RETRY_MS = 20L

internal const val FORK_POSTED_COPY_READS = 25

private val forkMainHandler by lazy { Handler(Looper.getMainLooper()) }

/**
 * Waits until the listed copy of a notification was posted at or after a given time.
 *
 * [postTimeOf] returns the listed copy's `StatusBarNotification.postTime`, or null when none is
 * listed yet. [delay] runs a block later; the tests drive it by hand.
 */
internal class ForkPostedCopyWait(
    private val postTimeOf: () -> Long?,
    private val delay: (ms: Long, block: () -> Unit) -> Unit,
    private val retryMs: Long = FORK_POSTED_COPY_RETRY_MS,
    private val reads: Int = FORK_POSTED_COPY_READS,
) {
    fun run(
        postedFromMs: Long?,
        then: (posted: Boolean) -> Unit,
    ) {
        if (postedFromMs == null) {
            then(true)
            return
        }
        read(postedFromMs, reads, then)
    }

    private fun read(
        postedFromMs: Long,
        left: Int,
        then: (posted: Boolean) -> Unit,
    ) {
        val postTime = postTimeOf()
        if (postTime != null && postTime >= postedFromMs) {
            then(true)
            return
        }
        if (left <= 1) {
            then(false)
            return
        }
        delay(retryMs) { read(postedFromMs, left - 1, then) }
    }
}
