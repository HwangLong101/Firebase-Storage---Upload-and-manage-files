plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // Google services plugin (để Firebase hoạt động)
    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.avatar"
    compileSdk = 34 // hoặc dùng flutter.compileSdkVersion nếu Flutter hỗ trợ
    ndkVersion = "26.1.10909125" // bạn có thể để flutter.ndkVersion nếu Flutter config sẵn

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }
    apply(plugin = "com.google.gms.google-services")

    kotlinOptions {
        jvmTarget = "11"
    }

    defaultConfig {
        applicationId = "com.example.avatar"
        minSdk = flutter.minSdkVersion // hoặc flutter.minSdkVersion
        targetSdk = 34 // hoặc flutter.targetSdkVersion
        versionCode = 1 // hoặc flutter.versionCode
        versionName = "1.0" // hoặc flutter.versionName
    }

    buildTypes {
        release {
            // TODO: cấu hình ký app khi release
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Firebase BoM giúp đồng bộ version các thư viện Firebase
    implementation(platform("com.google.firebase:firebase-bom:34.5.0"))

    // Firebase core và analytics (nền tảng chính)
    implementation("com.google.firebase:firebase-analytics")

    // Thêm các dịch vụ Firebase bạn cần:
    // (chỉ chọn những cái bạn dùng — có thể thêm sau)
    implementation("com.google.firebase:firebase-auth")
    implementation("com.google.firebase:firebase-storage")
    implementation("com.google.firebase:firebase-firestore")
}
