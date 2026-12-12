package com.fluxer

import com.ryanheise.audioservice.AudioServicePlugin
import java.io.File
import org.junit.Assert.assertTrue
import org.junit.Test

// Fork: the push engine must leave audio_service out (tyne-chat/tyne#210). Its plugin starts its
// media service from any engine it is attached to, and that service starts the full app, with no
// screen, in an engine of its own. Upstream's BackgroundFlutterEngine leaves it out.
class BackgroundFlutterEngineForkTest {
    @Test
    fun leavesAudioServiceOut() {
        assertTrue(AudioServicePlugin::class.java in FOREGROUND_ONLY_PLUGINS)
    }

    // R8 renames classes in a release build, so upstream's list, which named the plugins until
    // 208c471341, matched nothing for audio_service there (tyne-chat/tyne#1082): the fork keeps
    // plugins' class names. Upstream's list holds the classes now; the rule stays until a release
    // build shows it is not needed (tyne-chat/tyne#1220). JVM tests run without R8, so this reads the
    // rule; the release build's mapping.txt shows its effect.
    @Test
    fun releaseBuildsKeepPluginClassNames() {
        val rules = File("proguard-rules.pro").readLines().map { it.trim() }

        assertTrue(
            "-keepnames class * implements io.flutter.embedding.engine.plugins.FlutterPlugin" in rules,
        )
    }
}
