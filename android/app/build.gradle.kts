plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.jawara_kel3"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.jawara_kel3"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

// Fix: Copy APK to Flutter's expected location
tasks.register<Copy>("copyReleaseApk") {
    from(layout.buildDirectory.dir("outputs/apk/release"))
    into(project.rootDir.parentFile.resolve("build/app/outputs/flutter-apk"))
    include("app-release.apk")
}

tasks.register<Copy>("copyDebugApk") {
    from(layout.buildDirectory.dir("outputs/apk/debug"))
    into(project.rootDir.parentFile.resolve("build/app/outputs/flutter-apk"))
    include("app-debug.apk")
}

// Copy AAB to Flutter's expected location so `flutter build appbundle` can find it
tasks.register<Copy>("copyReleaseBundle") {
    from(layout.buildDirectory.dir("outputs/bundle/release"))
    into(project.rootDir.parentFile.resolve("build/app/outputs/bundle/release"))
    include("app-release.aab")
}

tasks.configureEach {
    if (name == "assembleRelease") {
        finalizedBy("copyReleaseApk")
    }
    if (name == "assembleDebug") {
        finalizedBy("copyDebugApk")
    }
    if (name == "bundleRelease") {
        finalizedBy("copyReleaseBundle")
    }
}
