import java.util.Properties
import java.io.FileInputStream
import org.gradle.api.GradleException

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")

// 🚨 THIS WILL TELL US IF THE FILE IS IN THE WRONG PLACE
if (!keystorePropertiesFile.exists()) {
    throw GradleException("🚨 ERROR: key.properties file is MISSING from the android/ folder! Please check its location. 🚨")
}

keystoreProperties.load(FileInputStream(keystorePropertiesFile))

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.digroz.learning"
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
        applicationId = "com.digroz.learning"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            // 🚨 THESE WILL TELL US IF A SPECIFIC LINE IS MISSING IN YOUR PROPERTIES FILE
            keyAlias = keystoreProperties.getProperty("keyAlias") ?: throw GradleException("Missing keyAlias in key.properties")
            keyPassword = keystoreProperties.getProperty("keyPassword") ?: throw GradleException("Missing keyPassword in key.properties")
            storeFile = file(keystoreProperties.getProperty("storeFile") ?: throw GradleException("Missing storeFile in key.properties"))
            storePassword = keystoreProperties.getProperty("storePassword") ?: throw GradleException("Missing storePassword in key.properties")
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = true
            isShrinkResources = true
        }
    }
}

flutter {
    source = "../.."
}