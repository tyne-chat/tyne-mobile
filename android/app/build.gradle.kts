import java.util.Properties

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

configurations.all {
    val tinkAndroid = "com.google.crypto.tink:tink-android:1.21.0"
    resolutionStrategy {
        force(tinkAndroid)
        dependencySubstitution {
            substitute(module("com.google.crypto.tink:tink")).using(module(tinkAndroid))
        }
    }
}

val requestedTasks = gradle.startParameter.taskNames.joinToString(" ").lowercase()
val googleServicesJson = file("google-services.json")
// Fork: the test apps (Tyne Test, Tyne Dev; see the end of this file) have IDs of their own. Their builds
// apply the plugin only when google-services.json lists that ID, which the plugin would otherwise
// refuse; without it they have no push through Google.
val forkTestAppId = when {
    project.hasProperty("tynePlayTest") -> "chat.tyne.app.test"
    project.hasProperty("tyneDev") -> "chat.tyne.app.dev"
    else -> null
}
val forkGoogleServicesListsApp = forkTestAppId == null ||
    (googleServicesJson.exists() && googleServicesJson.readText().contains("\"$forkTestAppId\""))
if ((googleServicesJson.exists() || requestedTasks.contains("fcm")) && forkGoogleServicesListsApp) {
    apply(plugin = "com.google.gms.google-services")
}

val fdroidBuild = providers.gradleProperty("fluxer.fdroid").orNull == "true"
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasKeystoreProperties = keystorePropertiesFile.exists()
if (hasKeystoreProperties) {
    keystorePropertiesFile.inputStream().use { inputStream ->
        keystoreProperties.load(inputStream)
    }
}

fun readMeasureConfigValue(
    propertyKey: String,
    envVar: String,
    measureProperties: Properties,
    localProperties: Properties,
): String {
    measureProperties.getProperty(propertyKey)?.trim()?.takeIf { it.isNotEmpty() }?.let { return it }
    localProperties.getProperty(propertyKey)?.trim()?.takeIf { it.isNotEmpty() }?.let { return it }
    System.getenv(envVar)?.trim()?.takeIf { it.isNotEmpty() }?.let { return it }
    return ""
}

fun readMeasureAndroidApiKey(
    environment: String,
    measureProperties: Properties,
    localProperties: Properties,
): String {
    if (environment == "beta") {
        return readMeasureAndroidApiKey(
            environment = "stable",
            measureProperties = measureProperties,
            localProperties = localProperties,
        )
    }
    val channelKey = "measure.apiKey.$environment"
    readMeasureConfigValue(
        propertyKey = channelKey,
        envVar = "MEASURE_ANDROID_API_KEY_${environment.uppercase()}",
        measureProperties = measureProperties,
        localProperties = localProperties,
    ).takeIf { it.isNotEmpty() }?.let { return it }
    if (environment == "stable") {
        return readMeasureConfigValue(
            propertyKey = "measure.apiKey",
            envVar = "MEASURE_ANDROID_API_KEY",
            measureProperties = measureProperties,
            localProperties = localProperties,
        )
    }
    return ""
}

fun readMeasureApiUrl(
    measureProperties: Properties,
    localProperties: Properties,
): String =
    readMeasureConfigValue(
        propertyKey = "measure.apiUrl",
        envVar = "MEASURE_API_URL",
        measureProperties = measureProperties,
        localProperties = localProperties,
    )

val measureProperties = Properties()
val measurePropertiesFile = rootProject.file("measure.properties")
if (measurePropertiesFile.exists()) {
    measurePropertiesFile.inputStream().use { inputStream ->
        measureProperties.load(inputStream)
    }
}

val localProperties = Properties()
val localPropertiesFile = rootProject.file("local.properties")
if (localPropertiesFile.exists()) {
    localPropertiesFile.inputStream().use { inputStream ->
        localProperties.load(inputStream)
    }
}

val measureApiUrl = readMeasureApiUrl(
    measureProperties = measureProperties,
    localProperties = localProperties,
)

abstract class CopyBundledRootCertificatesTask : DefaultTask() {
    @get:InputFile
    @get:PathSensitive(PathSensitivity.NONE)
    abstract val certificates: RegularFileProperty

    @get:OutputDirectory
    abstract val outputDirectory: DirectoryProperty

    @TaskAction
    fun copy() {
        val rawDirectory = outputDirectory.get().dir("raw").asFile
        rawDirectory.mkdirs()
        certificates.get().asFile.copyTo(rawDirectory.resolve("root_certificates.pem"), overwrite = true)
    }
}

val bundledRootCertificates = file("../../assets/certificates/root_certificates.pem")

android {
    namespace = "com.fluxer"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion
    flavorDimensions += listOf("environment", "push")

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    signingConfigs {
        getByName("debug") {
            storeFile = file("debug.keystore")
            storePassword = "canary-debug"
            keyAlias = "canary"
            keyPassword = "canary-debug"
        }
    }

    defaultConfig {
        applicationId = "com.fluxer"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
        manifestPlaceholders["appLabel"] = "Fluxer"
        manifestPlaceholders["buildEnvironment"] = "stable"
        manifestPlaceholders["pushProvider"] = "fcm"
        manifestPlaceholders["appIconAliasPrefix"] = "com.fluxer.MainActivity"
        manifestPlaceholders["measureApiKey"] = ""
        manifestPlaceholders["measureApiUrl"] = measureApiUrl
        // Fork: the scheme of the links the app opens (AndroidManifest.xml). Upstream's flavours keep fluxer.
        manifestPlaceholders["deepLinkScheme"] = "fluxer"
    }

    productFlavors {
        create("canary") {
            dimension = "environment"
            // Fork: this flavour is what the fork ships, as "Tyne", an app of its own (upstream's name
            // and marks policy). Its ID is under tyne.chat and must never change once a build has
            // shipped: Android would take the app for a different one. Upstream's canary build is
            // com.fluxer.canary, which the fork's builds used to share and could not be installed next to.
            applicationId = "chat.tyne.app"
            versionNameSuffix = "-canary"
            manifestPlaceholders["appLabel"] = "Tyne"
            // Fork: Tyne opens tyne:// links and leaves fluxer:// to the official app, so the two do not
            // compete for each other's links when both are installed.
            manifestPlaceholders["deepLinkScheme"] = "tyne"
            manifestPlaceholders["buildEnvironment"] = "canary"
            manifestPlaceholders["appIconAliasPrefix"] = "com.fluxer.canary.MainActivity"
            manifestPlaceholders["measureApiKey"] =
                readMeasureAndroidApiKey(
                    environment = "canary",
                    measureProperties = measureProperties,
                    localProperties = localProperties,
                )
        }
        create("stable") {
            dimension = "environment"
            manifestPlaceholders["appLabel"] = "Fluxer"
            manifestPlaceholders["buildEnvironment"] = "stable"
            manifestPlaceholders["measureApiKey"] =
                readMeasureAndroidApiKey(
                    environment = "stable",
                    measureProperties = measureProperties,
                    localProperties = localProperties,
                )
        }
        create("beta") {
            dimension = "environment"
            manifestPlaceholders["appLabel"] = "Fluxer Beta"
            manifestPlaceholders["buildEnvironment"] = "beta"
            manifestPlaceholders["measureApiKey"] =
                readMeasureAndroidApiKey(
                    environment = "beta",
                    measureProperties = measureProperties,
                    localProperties = localProperties,
                )
        }
        create("fcm") {
            dimension = "push"
            manifestPlaceholders["pushProvider"] = "fcm"
        }
        create("unifiedpush") {
            dimension = "push"
            manifestPlaceholders["pushProvider"] = "unifiedpush"
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            ndk {
                debugSymbolLevel = "FULL"
            }
            signingConfig = when {
                fdroidBuild -> null
                hasKeystoreProperties -> signingConfigs.create("release") {
                    val storeFilePath = keystoreProperties["storeFile"] as String
                    storeFile = file(storeFilePath)
                    storePassword = keystoreProperties["storePassword"] as String
                    keyAlias = keystoreProperties["keyAlias"] as String
                    keyPassword = keystoreProperties["keyPassword"] as String
                }
                else -> signingConfigs.getByName("debug")
            }
        }
    }

    testOptions {
        unitTests.isIncludeAndroidResources = true
    }

    dependenciesInfo {
        includeInApk = false
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

androidComponents {
    onVariants { variant ->
        val copyTask = tasks.register<CopyBundledRootCertificatesTask>(
            "copy${variant.name.replaceFirstChar { it.uppercase() }}BundledRootCertificates",
        ) {
            certificates.set(bundledRootCertificates)
        }
        variant.sources.res?.addGeneratedSourceDirectory(copyTask, CopyBundledRootCertificatesTask::outputDirectory)
    }
}

flutter {
    source = "../.."
}

// Fork: the FCM distributor that push falls back to where no UnifiedPush app is installed.
dependencies {
    implementation("org.unifiedpush.android:embedded-fcm-distributor:3.1.0")
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
    testImplementation("junit:junit:4.13.2")
    testImplementation("org.robolectric:robolectric:4.18.1")
    add("fcmImplementation", platform("com.google.firebase:firebase-bom:35.3.0"))
    add("fcmImplementation", "com.google.firebase:firebase-messaging")
    add("fcmImplementation", "com.google.android.gms:play-services-cloud-messaging:17.4.0")
    add("fcmImplementation", "com.google.android.play:age-signals:0.0.6")
    add("fcmImplementation", "com.google.android.play:integrity:1.7.0")
}

// Fork: Tyne Test (`tynePlayTest`), the test app on Google Play (tyne-chat/tyne#462), and Tyne Dev
// (`tyneDev`), the test app built and installed locally (tool/fork_android_build.sh). Each is an app of
// its own next to Tyne: Play re-signs Tyne Test, and Tyne Dev is signed with a development key, so
// neither could update chat.tyne.app, and no test build needs Tyne's release key. Neither sends crash
// reports into Tyne's.
if (project.hasProperty("tynePlayTest") && project.hasProperty("tyneDev")) {
    throw GradleException("tynePlayTest and tyneDev build different apps: give one of them.")
}
if (project.hasProperty("tynePlayTest")) {
    android.productFlavors.getByName("canary") {
        applicationId = "chat.tyne.app.test"
        manifestPlaceholders["appLabel"] = "Tyne Test"
        manifestPlaceholders["measureApiKey"] = ""
    }
    // Fork: Play refuses a bundle that asks for the billing permission without the Play Billing
    // Library, which builds without the billing module leave out; Tyne Test drops the permission.
    androidComponents.onVariants { variant ->
        variant.sources.manifests.addStaticManifestFile("src/forkPlayTest/AndroidManifest.xml")
    }
}
if (project.hasProperty("tyneDev")) {
    android.productFlavors.getByName("canary") {
        applicationId = "chat.tyne.app.dev"
        manifestPlaceholders["appLabel"] = "Tyne Dev"
        manifestPlaceholders["measureApiKey"] = ""
    }
}

// Fork: without android/key.properties the release build type above falls back to the debug key,
// and the APK could not update an installed release (tyne-chat/tyne#344). Stop such a build instead.
// F-Droid signs its builds elsewhere; debug builds, `--config-only` and the unit tests never run a
// release task, so they are not affected.
gradle.taskGraph.whenReady {
    val releaseTask = Regex("(assemble|bundle|package)\\w*Release")
    if (!fdroidBuild && !hasKeystoreProperties &&
        allTasks.any { it.project == project && releaseTask.matches(it.name) }
    ) {
        throw GradleException(
            "Release build without android/key.properties: it would be signed with the debug key. " +
                "Add key.properties (see the release runbook) or build a debug APK."
        )
    }
}
