import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// 릴리스 서명: android/key.properties 가 있어야 한다 — 없으면 릴리스 빌드를 멈춘다(디버그 키로 몰래 서명하지 않음, 외부 리뷰 12-13).
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseKey = keystorePropertiesFile.exists()
if (hasReleaseKey) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.talkverse.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.talkverse.ar"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // `draft` flavor for active development (single Android package,
    // content language picked at Dart compile time via --dart-define).
    // Per-language flavors (22) for distinct Play Store apps.
    // Build commands:
    //   flutter build apk --flavor draft
    //   flutter build apk --flavor mn --dart-define=APP_FLAVOR=mn
    //   flutter build apk --flavor vi --dart-define=APP_FLAVOR=vi

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            if (hasReleaseKey) signingConfig = signingConfigs.getByName("release")
        }
    }
}

flutter {
    source = "../.."
}

// 서명 키 없이 릴리스(APK·AAB)를 만들려 하면 바로 멈춘다.
tasks.configureEach {
    if (!hasReleaseKey && (name.startsWith("assemble") || name.startsWith("bundle")) && name.endsWith("Release")) {
        doFirst { throw GradleException("android/key.properties 가 없어 릴리스 서명을 할 수 없습니다") }
    }
}
