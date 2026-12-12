import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Apply Google Services only when the git-ignored google-services.json is
// present locally; push.dart handles missing Firebase config gracefully.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}

// The Play upload key. android/key.properties is git-ignored and points at a
// keystore kept outside the repository; see "Releasing to Google Play" in the
// README. Without it, release builds fall back to the debug key.
val keystoreProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) FileInputStream(file).use { load(it) }
}
val hasUploadKey = keystoreProperties.getProperty("storeFile") != null

// SHOPCOOK_DEBUG_SIGNING=1 signs a release build with the debug key anyway,
// so it can be installed over a development copy on a test phone. Android
// refuses to update an app signed with a different key, and uninstalling
// first would erase the phone's lists.
val forceDebugSigning = System.getenv("SHOPCOOK_DEBUG_SIGNING") == "1"

android {
    namespace = "com.shopcook.shopcook"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications schedules with java.time, which
        // older Android versions only have through desugaring.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "com.shopcook.shopcook"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasUploadKey) {
            create("upload") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasUploadKey && !forceDebugSigning) {
                signingConfigs.getByName("upload")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }

    // Under AGP 9.3.1 the release-only lint pass (lintVital) crashes inside
    // lint itself while analysing the url_launcher_android plugin
    // (CommentDetector on UrlLauncher.java), failing every release build.
    // It is a check only; skipping it does not change the APK.
    lint {
        checkReleaseBuilds = false
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
