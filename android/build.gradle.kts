allprojects {
    repositories {
        google()
        mavenCentral()
    }
    // home_widget bu kütüphaneleri "1.+" gibi açık aralıklarla ister; sabitlenmezse
    // yayınlanan her yeni sürüm derlemeyi bozabilir.
    configurations.all {
        resolutionStrategy.force(
            "androidx.glance:glance-appwidget:1.1.1",
            "androidx.glance:glance:1.1.1",
            "androidx.work:work-runtime-ktx:2.10.0",
            "androidx.work:work-runtime:2.10.0",
            "org.jetbrains.kotlinx:kotlinx-coroutines-android:1.9.0",
            "org.jetbrains.kotlinx:kotlinx-coroutines-core:1.9.0",
            "org.jetbrains.kotlinx:kotlinx-coroutines-core-jvm:1.9.0",
        )
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
