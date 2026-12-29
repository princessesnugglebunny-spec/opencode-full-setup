plugins {
    alias(libs.plugins.android.application)
    alias(libs.plugins.kotlin.android)
}

android {
    namespace = "dev.revx.template.modern"
    compileSdk = 37

    defaultConfig {
        applicationId = "dev.revx.template.modern"
        minSdk = 26
        targetSdk = 36
        versionCode = 1
        versionName = "0.1.0"
    }

    // Signed releases are used only when the four REVX_* variables are set
    // (CI). Local builds fall back to the debug key.
    val releaseStore = providers.environmentVariable("REVX_KEYSTORE").orNull
    val releaseStorePassword = providers.environmentVariable("REVX_KEYSTORE_PASSWORD").orNull
    val releaseAlias = providers.environmentVariable("REVX_KEY_ALIAS").orNull
    val releaseKeyPassword = providers.environmentVariable("REVX_KEY_PASSWORD").orNull
    signingConfigs {
        if (releaseStore != null && releaseStorePassword != null && releaseAlias != null && releaseKeyPassword != null) {
            create("release") {
                storeFile = file(releaseStore)
                storePassword = releaseStorePassword
                keyAlias = releaseAlias
                keyPassword = releaseKeyPassword
            }
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
        }
    }

    packaging {
        resources { merges += "META-INF/xposed/*" }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }
}

dependencies {
    compileOnly(libs.libxposed.api)
    testImplementation(libs.junit)
}
