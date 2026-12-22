package io.flutter.plugins.googlesignin

import io.flutter.embedding.engine.plugins.FlutterPlugin

/**
 * Stands in for google_sign_in in a build without Google services.
 *
 * Flutter registers every plugin in every flavor, and the real class cannot be
 * created without the Google libraries, which also stops the plugins registered
 * after it. Nothing calls Google sign-in in such a build (`Env.services`).
 */
class GoogleSignInPlugin : FlutterPlugin {
    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) = Unit

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) = Unit
}
