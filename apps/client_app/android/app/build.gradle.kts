import java.io.File
import java.io.FileInputStream
import java.util.Properties
import org.gradle.api.GradleException

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Signing config resolution (per release variant, evaluated at productFlavor level
// because AGP gives buildType.signingConfig precedence over productFlavor.signingConfig
// — so we leave buildTypes.release.signingConfig unset and assign per-flavor here):
//   1. android/key.<flavor>.properties → flavor-specific signingConfig (per flavor)
//   2. android/key.properties           → shared "release" signingConfig (used by any
//                                         flavor that doesn't have a per-flavor file)
//   3. neither                          → falls back to the debug keystore so
//                                         `flutter run --release` works locally
fun loadKeyProps(name: String): Properties? {
    val f = rootProject.file(name)
    if (!f.exists()) return null
    val p = Properties()
    FileInputStream(f).use { p.load(it) }
    return p
}

/**
 * [storeFile] in key.*.properties:
 * - **Absolute** — must be a real path (e.g. `~/...` expanded to `/Users/you/...`). A value like
 *   `/keys/...` is the filesystem root, not "keys under your home" — that file must exist or we fail
 *   with a clear error.
 * - **Relative** — resolved from the [android] project directory (`rootProject`, not `app/`),
 *   e.g. `keys/upload.jks` → `android/keys/upload.jks`.
 */
fun resolveKeyStoreFile(propsFile: String, raw: String): File {
    val trimmed = raw.trim()
    if (trimmed.isEmpty()) {
        throw GradleException("$propsFile: storeFile is empty")
    }
    val direct = File(trimmed)
    if (direct.isAbsolute) {
        if (direct.isFile) return direct
        val home = System.getProperty("user.home") ?: "your home"
        throw GradleException(
            """
            $propsFile: keystore not found at storeFile=$trimmed
              That path is absolute from the disk root. A path like /keys/... is NOT your home folder.
              Use the full path to the .jks (e.g. $home/keys/.../upload.jks) or a path under this repo's
              android/ directory (e.g. keys/upload.jks for android/keys/upload.jks).
            """.trimIndent(),
        )
    }
    val fromAndroid = rootProject.file(trimmed)
    if (fromAndroid.isFile) return fromAndroid
    throw GradleException(
        "$propsFile: keystore not found at storeFile=$trimmed (looked for ${fromAndroid.absoluteFile})",
    )
}

// App name and application id come from config/brand/client/<flavor>/app_identity.xcconfig,
// the same plain `KEY = value` file the iOS build includes. Read as UTF-8.
fun appIdentity(flavor: String): Properties {
    val f = rootProject.file("../../../config/brand/client/$flavor/app_identity.xcconfig")
    if (!f.isFile) throw GradleException("Missing ${f.absolutePath}")
    return Properties().apply { f.reader(Charsets.UTF_8).use { load(it) } }
}

fun Properties.requireValue(key: String, flavor: String): String =
    getProperty(key)?.trim()?.takeIf { it.isNotEmpty() }
        ?: throw GradleException("config/brand/client/$flavor/app_identity.xcconfig: $key is missing")

// The app name goes into android:label through a manifest placeholder.
fun xmlAttribute(value: String): String =
    value.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;")

val developmentIdentity = appIdentity("development")
val productionIdentity = appIdentity("production")

val productionKeyProps = loadKeyProps("key.production.properties")
val developmentKeyProps = loadKeyProps("key.development.properties")
val sharedKeyProps = loadKeyProps("key.properties")

android {
    namespace = "com.bakberdi.template"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = productionIdentity.requireValue("PRODUCT_BUNDLE_IDENTIFIER", "production")
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        productionKeyProps?.let { props ->
            create("production") {
                keyAlias = props.getProperty("keyAlias")
                keyPassword = props.getProperty("keyPassword")
                storeFile = resolveKeyStoreFile("key.production.properties", props.getProperty("storeFile")!!)
                storePassword = props.getProperty("storePassword")
            }
        }
        developmentKeyProps?.let { props ->
            create("development") {
                keyAlias = props.getProperty("keyAlias")
                keyPassword = props.getProperty("keyPassword")
                storeFile = resolveKeyStoreFile("key.development.properties", props.getProperty("storeFile")!!)
                storePassword = props.getProperty("storePassword")
            }
        }
        sharedKeyProps?.let { props ->
            create("release") {
                keyAlias = props.getProperty("keyAlias")
                keyPassword = props.getProperty("keyPassword")
                storeFile = resolveKeyStoreFile("key.properties", props.getProperty("storeFile")!!)
                storePassword = props.getProperty("storePassword")
            }
        }
    }

    flavorDimensions += "ENVIRONMENT"
    productFlavors {
        create("development") {
            dimension = "ENVIRONMENT"
            applicationId = developmentIdentity.requireValue("PRODUCT_BUNDLE_IDENTIFIER", "development")
            manifestPlaceholders["appName"] =
                xmlAttribute(developmentIdentity.requireValue("APP_DISPLAY_NAME", "development"))
            versionNameSuffix = "-development"
            signingConfig = signingConfigs.findByName("development")
                ?: signingConfigs.findByName("release")
                ?: signingConfigs.getByName("debug")
        }
        create("production") {
            dimension = "ENVIRONMENT"
            applicationId = productionIdentity.requireValue("PRODUCT_BUNDLE_IDENTIFIER", "production")
            manifestPlaceholders["appName"] =
                xmlAttribute(productionIdentity.requireValue("APP_DISPLAY_NAME", "production"))
            signingConfig = signingConfigs.findByName("production")
                ?: signingConfigs.findByName("release")
                ?: signingConfigs.getByName("debug")
        }
    }

    buildTypes {
        release {
            // Intentionally NOT setting signingConfig here — AGP treats buildType
            // as higher priority than productFlavor for signingConfig, so any value
            // set here would override the per-flavor cascade above.
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
