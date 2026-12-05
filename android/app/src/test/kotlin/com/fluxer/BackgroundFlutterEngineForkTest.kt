package com.fluxer

import com.ryanheise.audioservice.AudioServicePlugin
import java.io.File
import org.junit.Assert.assertTrue
import org.junit.Test

// Fork: the push engine must leave audio_service out (tyne-chat/tyne#210). Its plugin starts its
// media service from any engine it is attached to, and that service starts the full app, with no
// screen, in an engine of its own. Upstream's BackgroundFlutterEngine leaves it out by class name.
class BackgroundFlutterEngineForkTest {
    // A renamed class would quietly drop off upstream's list: this checks the name against the class.
    @Test
    fun leavesAudioServiceOut() {
        assertTrue(AudioServicePlugin::class.java.name in FOREGROUND_ONLY_PLUGINS)
    }

    // R8 renames classes in a release build, so upstream's list matched nothing for audio_service
    // there (tyne-chat/tyne#1082): the fork keeps plugins' class names. JVM tests run without R8, so
    // this reads the rule; the release build's mapping.txt shows its effect.
    @Test
    fun releaseBuildsKeepPluginClassNames() {
        val rules = File("proguard-rules.pro").readLines().map { it.trim() }

        assertTrue(
            "-keepnames class * implements io.flutter.embedding.engine.plugins.FlutterPlugin" in rules,
        )
    }
}
