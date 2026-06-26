import org.gradle.api.tasks.Exec

/*
 * i18n pipeline: locale JSON to strings.xml + verification.
 *
 *   ./gradlew generateAppStrings
 *   ./gradlew verifyI18n
 */

val repoRoot = rootProject.projectDir.parentFile
val generateScript = File(repoRoot, "Android/scripts/generate_strings_from_locales.py")
val verifyScript = File(repoRoot, "Android/scripts/verify_i18n_android.py")

tasks.register<Exec>("generateAppStrings") {
    group = "i18n"
    description = "Generate strings.xml from shared locale JSON"
    workingDir = repoRoot
    commandLine("python3", generateScript.absolutePath)
    inputs.dir(File(repoRoot, "website/secretsnap/locales"))
    outputs.dir(File(projectDir, "app/src/main/res"))
}

tasks.register<Exec>("verifyI18n") {
    group = "verification"
    description = "Verify locale JSON parity and strings.xml sync"
    workingDir = repoRoot
    commandLine("python3", verifyScript.absolutePath, "--strict-hardcoded")
    dependsOn("generateAppStrings")
}

tasks.matching { it.name.startsWith("preBuild") }.configureEach {
    dependsOn("generateAppStrings", "verifyI18n")
}
