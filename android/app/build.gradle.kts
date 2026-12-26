import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

// A CI release build must carry a complete signing key. Falling back to the debug
// certificate produces an artifact that is either rejected at upload or accepted
// once and pinned to a key that must never sign anything, and nothing downstream
// can tell the difference. Local builds keep the fallback; CI does not.
val signingKeyParts = listOf("storePassword", "keyAlias", "keyPassword", "storeFile")
val missingSigningKeyParts = signingKeyParts.filter { keystoreProperties.getProperty(it).isNullOrBlank() }
val isCiBuild: Boolean = System.getenv("CI") == "true" || System.getenv("GITHUB_ACTIONS") == "true"
val releaseTaskRequested: Boolean =
    gradle.startParameter.taskNames.any { it.contains("Release", ignoreCase = true) }
if (isCiBuild && releaseTaskRequested) {
    if (!keystorePropertiesFile.exists()) {
        throw GradleException(
            "SIGNING: a CI release build has no signing key. android/key.properties is missing," +
                " so the release would be signed with the debug certificate. Missing: " +
                missingSigningKeyParts.joinToString(", ") +
                ". Set the keystore secrets (storePassword, keyAlias, keyPassword, storeFile) so" +
                " the release workflow writes a complete android/key.properties.",
        )
    }
    if (missingSigningKeyParts.isNotEmpty()) {
        throw GradleException(
            "SIGNING: a CI release build has an incomplete signing key. android/key.properties is" +
                " present and lacks: " + missingSigningKeyParts.joinToString(", ") +
                ". The release would be signed with the debug certificate.",
        )
    }
}

android {
    namespace = "com.roidnet.cdlprep"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    lint {
        checkReleaseBuilds = false
    }

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.roidnet.cdlprep"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // AdMob app ID: Google test ID unless ADMOB_APP_ID_ANDROID is set in the build environment.
        manifestPlaceholders["admobAppId"] =
            System.getenv("ADMOB_APP_ID_ANDROID")?.takeIf { it.isNotEmpty() }
                ?: ""
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        debug {
            manifestPlaceholders["admobAppId"] = ""
        }
        release {
            manifestPlaceholders["admobAppId"] = "ca-app-pub-1953373847953177~6606482278"
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            // Release key comes from CI secrets only; falls back to debug signing for test builds.
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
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
