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
    
    val configureAndroid: () -> Unit = {
        project.extensions.findByName("android")?.let { ext ->
            val clazz = ext.javaClass
            
            // 1. Force Compile SDK Version
            try {
                clazz.methods.find { it.name == "setCompileSdk" }?.invoke(ext, 36)
            } catch (e: Exception) {
                try {
                    clazz.methods.find { it.name == "compileSdkVersion" }?.invoke(ext, 36)
                } catch (ignored: Exception) {}
            }

            // 2. Force Android compileOptions to Java 17 natively
            try {
                val compileOptions = clazz.getMethod("getCompileOptions").invoke(ext)
                val setSource = compileOptions.javaClass.getMethod("setSourceCompatibility", org.gradle.api.JavaVersion::class.java)
                val setTarget = compileOptions.javaClass.getMethod("setTargetCompatibility", org.gradle.api.JavaVersion::class.java)
                
                setSource.invoke(compileOptions, org.gradle.api.JavaVersion.VERSION_17)
                setTarget.invoke(compileOptions, org.gradle.api.JavaVersion.VERSION_17)
            } catch (e: Exception) {
                // Silently ignore if a specific plugin lacks these methods
            }
        }

        // 3. Force standard and generated Android Java compilation tasks to Java 17
        project.tasks.withType<JavaCompile>().configureEach {
            sourceCompatibility = "17"
            targetCompatibility = "17"
        }

        // 4. Force Kotlin tasks to Java 17
        project.tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
            compilerOptions.jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
        }
    }

    // Ensures ALL task alterations run strictly after the plugins finish their internal initialization
    if (project.state.executed) {
        configureAndroid()
    } else {
        project.afterEvaluate { configureAndroid() }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
