import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

// 1. قراءة ملف local.properties الافتراضي ل فلاتر
val localProperties = Properties()
val localPropertiesFile = rootProject.file("local.properties")
if (localPropertiesFile.exists()) {
    localPropertiesFile.inputStream().use { localProperties.load(it) }
}

val flutterVersionCode = localProperties.getProperty("flutter.versionCode") ?: "1"
val flutterVersionName = localProperties.getProperty("flutter.versionName") ?: "1.0"

// 2. قراءة ملف key.properties الجديد الذي أنشأناه للمفتاح
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

android {
    namespace = "com.nour.alhuda.app"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    // 3. تعريف مفتاح التوقيع الـ release داخل الأندرويد بالمعايير الجديدة
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = keystoreProperties.getProperty("storeFile")?.let { file(it) }
            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {
        applicationId = "com.nour.alhuda.app"
        minSdk = flutter.minSdkVersion
        targetSdk = 36

        // 🌟 التحديث هنا ليطابق الإصدار الجديد للرفع على الكونسول
        // القيمة القديمة التي تسببت في المشكلة
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        multiDexEnabled = true
    }

    buildTypes {
        getByName("release") {
            // 4. ربط نسخة الـ release بمفتاح التوقيع الحقيقي بدلاً من الـ debug
            signingConfig = signingConfigs.getByName("release")

            // 🌟 أضف هذين السطرين هنا لتفعيل أداة R8 وتحسين الأداء وإزالة الكود الزائد
            isMinifyEnabled = true
            isShrinkResources = false
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation("com.android.support:multidex:1.0.3")
}