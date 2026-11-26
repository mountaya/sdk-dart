// The plugin's Android side: Kotlin answering the channel Pigeon prints from pigeons/messages.dart.
// Kotlin is AGP's built-in support, so no Kotlin Gradle plugin is applied here; the classpath entry
// below names the Kotlin compiler AGP runs.
group = "com.mountaya.flutter.elements"
version = "0.1.0"

buildscript {
    val kotlinVersion = "2.4.20"
    repositories {
        google()
        mavenCentral()
    }

    dependencies {
        classpath("com.android.tools.build:gradle:9.3.1")
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlinVersion")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

plugins {
    id("com.android.library")
}

android {
    namespace = "com.mountaya.flutter.elements"

    compileSdk = 36

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    sourceSets {
        getByName("main") {
            java.srcDirs("src/main/kotlin")
        }
        getByName("test") {
            java.srcDirs("src/test/kotlin")
        }
    }

    defaultConfig {
        // The floor: maplibre_gl's floor, which this package depends on.
        minSdk = 24
    }

    testOptions {
        unitTests {
            all {
                it.useJUnitPlatform()

                it.outputs.upToDateWhen { false }

                it.testLogging {
                    events("passed", "skipped", "failed", "standardOut", "standardError")
                    showStandardStreams = true
                }
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    // MapLibre's HTTP slot and the OkHttp its client is, which the request hook is built on. Both are
    // compiled against and never shipped from here: maplibre_gl ships them, the renderer artifact its
    // `maplibre_gl.renderer` property picks, each of which holds the same HTTP API as the one named
    // here, so an app links one MapLibre and one OkHttp. Each version is the one maplibre_gl names.
    compileOnly("org.maplibre.gl:android-sdk-opengl:13.7.1")
    compileOnly("com.squareup.okhttp3:okhttp:5.4.0")
    testImplementation("org.jetbrains.kotlin:kotlin-test")
    testImplementation("com.squareup.okhttp3:okhttp:5.4.0")
}
