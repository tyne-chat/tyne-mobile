package com.fluxer

import java.io.File
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

// Fork: tests for ForkReplyActionAttach.kt (tyne-chat/tyne#1124). The reply action used to go onto
// whatever copy of the notification the system listed a few milliseconds after Dart's post, which
// could still be the previous version: posted again, it replaced Dart's update and the newest
// message vanished. Reads are faked here; delays run only when a test runs them, so nothing waits
// in real time.
class ForkReplyActionAttachTest {
    private val postedFromMs = 2_000L

    @Test
    fun withoutATimeItGoesAheadAtOnceAsUpstreamDid() {
        val wait = wait(listOf(500L))

        wait.subject.run(null) { wait.results.add(it) }

        assertEquals(listOf(true), wait.results)
        assertEquals(0, wait.reads)
    }

    @Test
    fun theCopyDartJustPostedGoesAheadAtOnce() {
        val wait = wait(listOf(postedFromMs + 3))

        wait.subject.run(postedFromMs) { wait.results.add(it) }

        assertEquals(listOf(true), wait.results)
        assertEquals(1, wait.reads)
    }

    @Test
    fun aCopyPostedInTheSameMillisecondCounts() {
        val wait = wait(listOf(postedFromMs))

        wait.subject.run(postedFromMs) { wait.results.add(it) }

        assertEquals(listOf(true), wait.results)
    }

    // The case seen on the phone: the previous version is still listed right after Dart's post.
    @Test
    fun aStaleCopyWaitsForTheNewOne() {
        val wait = wait(listOf(postedFromMs - 30_000, postedFromMs - 30_000, postedFromMs + 5))

        wait.subject.run(postedFromMs) { wait.results.add(it) }
        assertTrue("nothing before the copy is the new one", wait.results.isEmpty())
        wait.runDelays()

        assertEquals(listOf(true), wait.results)
        assertEquals(3, wait.reads)
        assertEquals(listOf(FORK_POSTED_COPY_RETRY_MS, FORK_POSTED_COPY_RETRY_MS), wait.delays)
    }

    // A first post in a conversation: the system does not list it yet.
    @Test
    fun anUnlistedCopyWaitsForTheNewOne() {
        val wait = wait(listOf(null, postedFromMs + 1))

        wait.subject.run(postedFromMs) { wait.results.add(it) }
        wait.runDelays()

        assertEquals(listOf(true), wait.results)
    }

    @Test
    fun aCopyThatStaysStaleIsLeftAlone() {
        val wait = wait(List(FORK_POSTED_COPY_READS + 5) { postedFromMs - 1 })

        wait.subject.run(postedFromMs) { wait.results.add(it) }
        wait.runDelays()

        assertEquals("gives up once, without attaching", listOf(false), wait.results)
        assertEquals(FORK_POSTED_COPY_READS, wait.reads)
    }

    // The bridge cannot run here (it needs Flutter's messenger), so this reads its source: the
    // reply action is attached only from inside forkAfterPostedCopy's callback.
    @Test
    fun theBridgeAttachesOnlyAfterTheWait() {
        val branch = File("src/main/kotlin/com/fluxer/NotificationReplyBridge.kt").readText()
            .substringAfter("METHOD_ATTACH -> {", "")
            .substringBefore("else -> result.notImplemented()")
        val wait = branch.indexOf("forkAfterPostedCopy(")
        val attach = branch.indexOf("attachReplyAction(context, action)")

        assertTrue("the METHOD_ATTACH branch is there", branch.isNotEmpty())
        assertTrue("it waits for the posted copy", wait >= 0)
        assertTrue("and attaches in the wait's callback", attach > wait)
        assertEquals("attaches once", 1, Regex("attachReplyAction\\(").findAll(branch).count())
    }

    private class Wait(postTimes: List<Long?>) {
        private val queue = ArrayDeque(postTimes)
        private val pending = ArrayDeque<() -> Unit>()
        val results = mutableListOf<Boolean>()
        val delays = mutableListOf<Long>()
        var reads = 0

        val subject =
            ForkPostedCopyWait(
                postTimeOf = {
                    reads++
                    if (queue.size > 1) queue.removeFirst() else queue.first()
                },
                delay = { ms, block ->
                    delays.add(ms)
                    pending.addLast(block)
                },
            )

        fun runDelays() {
            while (pending.isNotEmpty()) {
                pending.removeFirst()()
            }
        }
    }

    private fun wait(postTimes: List<Long?>) = Wait(postTimes)
}
