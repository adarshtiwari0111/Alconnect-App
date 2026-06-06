pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

// Migrate third-party plugins to built-in Kotlin (see android/plugin_patches/).
run {
    val properties = java.util.Properties()
    file("local.properties").inputStream().use { properties.load(it) }
    val flutterSdk = properties.getProperty("flutter.sdk")
    val patchScript = settingsDir.parentFile.resolve("tool/patch_android_plugins.dart")
    if (flutterSdk != null && patchScript.exists()) {
        val dartExecutable =
            if (System.getProperty("os.name").lowercase().contains("windows")) {
                "$flutterSdk/bin/dart.bat"
            } else {
                "$flutterSdk/bin/dart"
            }
        providers.exec {
            workingDir(settingsDir.parentFile)
            commandLine(dartExecutable, "run", patchScript.absolutePath)
        }.result.get()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.11.1" apply false
    id("com.android.library") version "8.11.1" apply false
    // START: FlutterFire Configuration
    id("com.google.gms.google-services") version("4.3.15") apply false
    // END: FlutterFire Configuration
    id("org.jetbrains.kotlin.android") version "2.2.20" apply false
}

include(":app")
