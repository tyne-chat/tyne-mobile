# Extra R8 rules for this app. The Flutter Gradle plugin always merges in
# packages/flutter_tools/gradle/flutter_proguard_rules.pro from the Flutter SDK.

-keepattributes Signature
-keepattributes *Annotation*

-repackageclasses

-keep class com.hiennv.flutter_callkit_incoming.Data { *; }
-keepclassmembers class * {
    @com.fasterxml.jackson.annotation.* *;
}
-keep,allowobfuscation,allowshrinking class * extends com.fasterxml.jackson.core.type.TypeReference
-keepnames class com.fasterxml.jackson.** { *; }
-keep class com.fasterxml.jackson.databind.ext.** { <init>(); }
-dontwarn com.fasterxml.jackson.**

-keepattributes *JavascriptInterface*
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}
-keepclassmembers class com.pichillilorenzo.flutter_inappwebview_android.webview.JavaScriptBridgeInterface {
    public *;
}
-dontwarn android.window.BackEvent

# Fork: embedded FCM distributor fallback for push notifications.
-keep class org.unifiedpush.android.embedded_fcm_distributor.** { *; }

# Fork: keep the class names of Flutter plugins (tyne-chat/tyne#1082). Upstream's
# BackgroundFlutterEngine left plugins out of the push engine by class name until 208c471341, and R8
# renamed audio_service's and LiveKit's: audio_service then started the full app, with no screen, on
# every push that found Tyne not running (tyne-chat/tyne#210). Upstream compares the classes now;
# this stays until a release build shows it is not needed (tyne-chat/tyne#1220).
-keepnames class * implements io.flutter.embedding.engine.plugins.FlutterPlugin
