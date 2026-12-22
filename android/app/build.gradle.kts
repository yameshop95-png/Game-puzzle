import java.io.FileInputStream
import java.util.Properties
import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Contract S4-03 (SA-RL-2): release signing is read from
// android/key.properties (gitignored; the storeFile it names is
// an ABSOLUTE path outside this repo). The properties are only
// loaded when the file exists: a missing file must never break
// configuration or debug builds. Only an actual release task
// fails without it (taskGraph guard below) - a release build
// is never silently signed with the debug key.
val keyProperties = Properties()
val keyPropertiesFile = rootProject.file("key.properties")
val hasKeyProperties = keyPropertiesFile.exists()
if (hasKeyProperties) {
    keyProperties.load(FileInputStream(keyPropertiesFile))
}

android {
    namespace = "com.paperfox.game_puzzle"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.paperfox.game_puzzle"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // Pinned at 24 (contract NO-ANALYTICS-1
        // section 0.3): 24 is the tested floor and
        // the SNAP-1 native branch is written for
        // 24+; API 21-23 was never tested.
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasKeyProperties) {
            create("release") {
                keyAlias = keyProperties["keyAlias"] as String
                keyPassword = keyProperties["keyPassword"] as String
                storeFile = file(keyProperties["storeFile"] as String)
                storePassword = keyProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            if (hasKeyProperties) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
    }
}

// Contract S4-03 (SA-RL-2): fail loudly when a release task is
// requested without signing material. Configuration and debug
// builds are unaffected (see the note above keyProperties).
gradle.taskGraph.whenReady {
    val releaseTaskRequested = allTasks.any {
        it.name == "bundleRelease" || it.name == "assembleRelease"
    }
    if (releaseTaskRequested && !hasKeyProperties) {
        throw GradleException(
            "Release build requested but android/key.properties is missing, " +
                "so there is no release signing config. Create it as described " +
                "in docs/release/build_release.md (contract S4-03, SA-RL-2)."
        )
    }
}

kotlin {
    compilerOptions {
        jvmTarget = JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
