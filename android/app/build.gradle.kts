import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.koperasi.fms"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973" 
    
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    signingConfigs {
        create("release") {
            // Pastikan file key.properties ada di D:\fms\android\
            val propertiesFile = rootProject.file("key.properties")
            if (propertiesFile.exists()) {
                val properties = Properties()
                properties.load(FileInputStream(propertiesFile))

                // Mengambil my_upload_key.jks dari D:\fms\android\
                storeFile = rootProject.file(properties.getProperty("storeFile"))
                storePassword = properties.getProperty("storePassword")
                keyAlias = properties.getProperty("keyAlias")
                keyPassword = properties.getProperty("keyPassword")
            } else {
                // Fallback untuk build debug atau jika key.properties tidak ditemukan.
                // Ini TIDAK direkomendasikan untuk build produksi.
                storeFile = file("debug.keystore") // Default debug keystore
                storePassword = "android"
                keyAlias = "androiddebugkey"
                keyPassword = "android"
            }
        }
    }

    buildTypes {
        release {
            // TODO: Tambahkan konfigurasi penandatanganan Anda sendiri untuk build rilis.
            // Menandatangani dengan kunci debug untuk saat ini, sehingga flutter run --release berfungsi.
            signingConfig = signingConfigs.getByName("release") // Terapkan konfigurasi penandatanganan rilis
        }
    }

    defaultConfig {
        // TODO: Tentukan Application ID unik Anda sendiri (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.koperasi.fms"
        // Anda dapat memperbarui nilai-nilai berikut agar sesuai dengan kebutuhan aplikasi Anda.
        // Untuk informasi lebih lanjut, lihat: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }
}

flutter {
    source = "../.."
}