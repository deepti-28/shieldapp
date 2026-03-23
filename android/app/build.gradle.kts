plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.sheild_ai"
    compileSdk = 36  // ✅ Updated to 36 (highest required)
    ndkVersion = "27.0.12077973"  // ✅ Updated to 27 (highest required)

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        jvmTarget = "1.8"
    }

    defaultConfig {
        applicationId = "com.example.sheild_ai"
        minSdk = flutter.minSdkVersion
        targetSdk = 34  // Can stay 34 (targetSdk doesn't need to match compileSdk)
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    // ✅ Fixed duplicate .so files (RunAnyWhere)
    packaging {
        jniLibs {
            pickFirsts += listOf(
                "**/arm64-v8a/librunanywhere_llamacpp.so",
                "**/armeabi-v7a/librunanywhere_llamacpp.so",
                "**/x86/librunanywhere_llamacpp.so",
                "**/x86_64/librunanywhere_llamacpp.so",
                "**/libc++_shared.so"
            )
        }
    }
}

flutter {
    source = "../.."
}

dependencies {}
