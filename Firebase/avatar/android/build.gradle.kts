// Project-level build.gradle.kts
plugins {
    // Plugin Android — dùng version đồng bộ với Gradle wrapper
    id("com.android.application") version "8.9.1" apply false

    // Plugin Kotlin — đồng bộ với Android plugin
    id("org.jetbrains.kotlin.android") version "2.1.0" apply false

    // Plugin Google Services — dùng version đã ổn định với FlutterFire
    id("com.google.gms.google-services") version "4.3.15" apply false
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Tuỳ chọn: gom build folder ra ngoài (không bắt buộc)
val newBuildDir = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.set(newBuildDir)

subprojects {
    val newSubprojectBuildDir = newBuildDir.dir(project.name)
    project.layout.buildDirectory.set(newSubprojectBuildDir)
}

// Đảm bảo các module phụ phụ thuộc module app
subprojects {
    project.evaluationDependsOn(":app")
}

// Task clean
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
