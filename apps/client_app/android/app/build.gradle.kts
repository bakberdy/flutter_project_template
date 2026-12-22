import java.io.File
import java.io.FileInputStream
import java.util.Base64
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

// The browser brings the person back to the app after signing in through the
// scheme of the redirect address: the application id in lower case (RFC 8252),
// as `KeycloakConfig.redirectUrl` builds it.
fun redirectScheme(identity: Properties, flavor: String): String =
    identity.requireValue("PRODUCT_BUNDLE_IDENTIFIER", flavor).lowercase()

val developmentIdentity = appIdentity("development")
val productionIdentity = appIdentity("production")

// The --dart-define values Flutter hands to Gradle (`-Pdart-defines`, each
// `KEY=value` Base64-encoded), to check that a build passes the SERVICES value
// of its flavor.
val dartDefines: Map<String, String> =
    (project.findProperty("dart-defines") as String?).orEmpty()
        .split(",")
        .filter { it.isNotBlank() }
        .map { String(Base64.getDecoder().decode(it), Charsets.UTF_8) }
        .mapNotNull { define ->
            define.indexOf('=').takeIf { it > 0 }?.let {
                define.substring(0, it) to define.substring(it + 1)
            }
        }
        .toMap()

// The Google libraries a SERVICES=nogms build leaves out. Flutter adds every
// plugin to every flavor, so firebase_messaging stays in the app, but without
// the libraries it calls; the Dart code of a no-gms build never calls it
// (`Env.services`). google_sign_in cannot even be created without its library,
// and a plugin that fails to load stops every plugin listed after it, so its
// module is left out as well and `src/nogms` stands in for its entry class.
val googleServicesLibraries = listOf(
    "com.google.android.gms" to null,
    "com.google.firebase" to null,
    "com.google.android.libraries.identity.googleid" to null,
    "androidx.credentials" to "credentials-play-services-auth",
    "io.flutter.plugins.googlesignin" to "google_sign_in_android",
)

val productionKeyProps = loadKeyProps("key.production.properties")
val developmentKeyProps = loadKeyProps("key.development.properties")
val sharedKeyProps = loadKeyProps("key.properties")

android {
    namespace = "app.client"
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

    // ENVIRONMENT picks the backend and the brand values, SERVICES whether the
    // build has Google services: `developmentGms`, `productionNogms`, ...
    // Flutter's --flavor names both (`--flavor productionGms`), and each
    // build passes the matching --dart-define=SERVICES (gms or no-gms).
    flavorDimensions += listOf("ENVIRONMENT", "SERVICES")
    productFlavors {
        create("development") {
            dimension = "ENVIRONMENT"
            applicationId = developmentIdentity.requireValue("PRODUCT_BUNDLE_IDENTIFIER", "development")
            manifestPlaceholders["appAuthRedirectScheme"] =
                redirectScheme(developmentIdentity, "development")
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
            manifestPlaceholders["appAuthRedirectScheme"] =
                redirectScheme(productionIdentity, "production")
            manifestPlaceholders["appName"] =
                xmlAttribute(productionIdentity.requireValue("APP_DISPLAY_NAME", "production"))
            signingConfig = signingConfigs.findByName("production")
                ?: signingConfigs.findByName("release")
                ?: signingConfigs.getByName("debug")
        }
        create("gms") {
            dimension = "SERVICES"
        }
        create("nogms") {
            dimension = "SERVICES"
            // R8 sees the plugins call the libraries left out; nothing runs
            // those calls in this build.
            proguardFile("proguard-nogms.pro")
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

configurations.configureEach {
    if (name.contains("Nogms") && name.endsWith("RuntimeClasspath")) {
        googleServicesLibraries.forEach { (group, module) ->
            if (module == null) exclude(group = group) else exclude(group = group, module = module)
        }
    }
}

// Each variant checks, before it builds, that the build passed the SERVICES
// define of its flavor: the Dart code (`Env.services`) and the native
// libraries must agree.
androidComponents {
    onVariants { variant ->
        val flavor = variant.productFlavors.firstOrNull { it.first == "SERVICES" }?.second
            ?: return@onVariants
        val expected = if (flavor == "nogms") "no-gms" else "gms"
        val passed = dartDefines["SERVICES"]
        val variantLabel = variant.name
        val variantName = variantLabel.replaceFirstChar { it.uppercase() }
        val check = tasks.register("check${variantName}ServicesDefine") {
            doLast {
                if (passed != expected) {
                    throw GradleException(
                        "The $variantLabel build needs --dart-define=SERVICES=$expected " +
                            "(it got ${passed?.let { "SERVICES=$it" } ?: "none"}).",
                    )
                }
            }
        }
        tasks.matching { it.name == "pre${variantName}Build" }.configureEach { dependsOn(check) }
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
