allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

rootProject.extra.set("flutter", mapOf(
    "compileSdkVersion" to 36,
    "minSdkVersion" to 24,
    "targetSdkVersion" to 36,
    "ndkVersion" to "27.0.12077973"
))

subprojects {
    project.evaluationDependsOn(":app")
}

subprojects {
    if (project.name != "app") {
        afterEvaluate {
            plugins.withId("com.android.library") {
                extensions.findByType(com.android.build.api.dsl.LibraryExtension::class.java)?.compileSdk = 36
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
