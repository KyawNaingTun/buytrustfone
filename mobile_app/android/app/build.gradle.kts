import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// ----------------------------------------------------------------------------
// Release signing
//
// Resolved in priority order:
//   1. Codemagic env vars: CM_KEYSTORE_PATH / CM_KEYSTORE_PASSWORD /
//      CM_KEY_ALIAS / CM_KEY_PASSWORD — set when you attach an Android
//      keystore in Codemagic → Code signing identities → Android keystores.
//   2. Local `android/key.properties` — for releases built on your machine.
//
// If neither is present, `flutter build apk --release` still succeeds — the
// release build falls back to the debug signing config. The artifact won't
// be Play-store distributable, but CI doesn't fail before signing is wired.
// ----------------------------------------------------------------------------

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties().apply {
    if (keystorePropertiesFile.exists()) {
        load(FileInputStream(keystorePropertiesFile))
    }
}

val cmKeystorePath = System.getenv("CM_KEYSTORE_PATH")
val cmKeystorePassword = System.getenv("CM_KEYSTORE_PASSWORD")
val cmKeyAlias = System.getenv("CM_KEY_ALIAS")
val cmKeyPassword = System.getenv("CM_KEY_PASSWORD")

val hasCodemagicSigning =
    !cmKeystorePath.isNullOrBlank() &&
    !cmKeystorePassword.isNullOrBlank() &&
    !cmKeyAlias.isNullOrBlank() &&
    !cmKeyPassword.isNullOrBlank()

val hasLocalSigning =
    keystoreProperties.getProperty("storeFile") != null &&
    keystoreProperties.getProperty("storePassword") != null &&
    keystoreProperties.getProperty("keyAlias") != null &&
    keystoreProperties.getProperty("keyPassword") != null

val hasReleaseSigning = hasCodemagicSigning || hasLocalSigning

android {
    namespace = "com.trustfone.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.trustfone.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Build flavors: prod ships to stores, uat installs side-by-side with a
    // distinct applicationId so testers can keep both apps on one device.
    // Pick at build time with `flutter build apk --flavor prod` /
    // `--flavor uat` (and the matching `-t lib/main_<flavor>.dart`).
    flavorDimensions += "env"
    productFlavors {
        create("prod") {
            dimension = "env"
            // Inherits applicationId / app_name from defaults below.
            resValue("string", "app_name", "Trustfone")
            manifestPlaceholders["authScheme"] = "trustfone"
        }
        create("uat") {
            dimension = "env"
            applicationIdSuffix = ".uat"
            versionNameSuffix = "-uat"
            resValue("string", "app_name", "Trustfone UAT")
            manifestPlaceholders["authScheme"] = "trustfone-uat"
        }
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                if (hasCodemagicSigning) {
                    storeFile = file(cmKeystorePath!!)
                    storePassword = cmKeystorePassword
                    keyAlias = cmKeyAlias
                    keyPassword = cmKeyPassword
                } else {
                    storeFile = file(keystoreProperties.getProperty("storeFile"))
                    storePassword = keystoreProperties.getProperty("storePassword")
                    keyAlias = keystoreProperties.getProperty("keyAlias")
                    keyPassword = keystoreProperties.getProperty("keyPassword")
                }
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasReleaseSigning) {
                signingConfigs.getByName("release")
            } else {
                // Last-resort fallback so CI doesn't fail before a keystore
                // is provisioned. Builds will be debug-signed — fine for
                // smoke tests, NOT for store distribution.
                logger.warn(
                    "WARNING: No release keystore configured " +
                    "(neither key.properties nor Codemagic env vars). " +
                    "Falling back to the debug signing config for the " +
                    "release build type."
                )
                signingConfigs.getByName("debug")
            }
            isMinifyEnabled = true
            isShrinkResources = true
        }
    }
}

flutter {
    source = "../.."
}
