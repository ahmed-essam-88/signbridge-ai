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
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

// tflite_flutter 0.11.0 hardcodes compileSdkVersion 31, but current androidx
// artifacts require compiling against 34+. Raise it for that plugin only.
subprojects {
    if (name == "tflite_flutter") {
        fun Project.raiseCompileSdk() {
            val ext = extensions.findByName("android") ?: return
            ext.javaClass.methods
                .firstOrNull {
                    it.name == "setCompileSdkVersion" && it.parameterCount == 1 &&
                        it.parameterTypes[0].let { t -> t == Int::class.javaPrimitiveType || t == java.lang.Integer::class.java }
                }
                ?.invoke(ext, 34)
        }
        // The template's evaluationDependsOn(":app") can leave this project
        // already evaluated; registering afterEvaluate then throws.
        if (state.executed) raiseCompileSdk() else afterEvaluate { raiseCompileSdk() }
    }
}
