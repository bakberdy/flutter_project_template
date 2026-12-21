# The SERVICES=nogms build leaves the Google services libraries out of the
# app (see build.gradle.kts). The google_sign_in and firebase plugins still
# reference them; the Dart code of a no-gms build never calls those paths.
-dontwarn com.google.android.gms.**
-dontwarn com.google.firebase.**
-dontwarn com.google.android.libraries.identity.googleid.**
-dontwarn androidx.credentials.playservices.**
