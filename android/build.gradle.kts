// Root build.gradle.kts

import org.gradle.api.DefaultTask
import java.io.File
import java.io.FileInputStream
import java.util.Properties

buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        classpath("com.google.gms:google-services:4.4.0")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
        jcenter() // Optional: remove if unused
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.set(newBuildDir)

subprojects {
    project.afterEvaluate {
        if (project.plugins.hasPlugin("com.android.application") || project.plugins.hasPlugin("com.android.library")) {
            val android = project.extensions.getByType(com.android.build.gradle.BaseExtension::class.java)

            if (android.namespace.isNullOrEmpty()) {
                val defaultNamespace = project.group.toString().replace(".", "_")
                android.namespace = defaultNamespace
            }

            android.buildFeatures.apply {
                buildConfig = true
            }

            project.tasks.register<DefaultTask>("fixManifestsAndNamespace") {
                doLast {
                    val buildGradleFile = project.file("${project.projectDir}/build.gradle")
                    val manifestFile = project.file("${project.projectDir}/src/main/AndroidManifest.xml")

                    if (manifestFile.exists()) {
                        val manifestContent = manifestFile.readText()
                        val packagePattern = "package=\"([^\"]+)\"".toRegex()
                        val packageMatch = packagePattern.find(manifestContent)
                        val packageName = packageMatch?.groupValues?.get(1)

                        if (packageName != null && buildGradleFile.exists()) {
                            val buildGradleContent = buildGradleFile.readText()
                            if (!buildGradleContent.contains("namespace")) {
                                println("Setting namespace in ${buildGradleFile}")
                                val updatedContent = buildGradleContent.replaceFirst(
                                    "android\\s*\\{".toRegex(),
                                    "android {\n    namespace \"$packageName\""
                                )
                                buildGradleFile.writeText(updatedContent)
                            }
                        }

                        if (manifestContent.contains("package=")) {
                            println("Removing package attribute from ${manifestFile}")
                            val updatedContent = manifestContent.replace("package=\"[^\"]*\"".toRegex(), "")
                            manifestFile.writeText(updatedContent)
                        }
                    }
                }
            }

            project.tasks.matching { it.name.startsWith("preBuild") }.configureEach {
                dependsOn("fixManifestsAndNamespace")
            }
        }
    }

    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.set(newSubprojectBuildDir)
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
