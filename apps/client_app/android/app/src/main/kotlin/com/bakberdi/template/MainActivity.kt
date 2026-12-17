package com.bakberdi.template

import android.app.LocaleManager
import android.os.Build
import android.os.LocaleList
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        registerAppLanguageChannel(flutterEngine)
    }

    /**
     * Reads and writes the language Android keeps for this app alone
     * (Settings → Apps → (the app) → Language, Android 13 and later), so the
     * choice made in the app and the one made in Settings stay the same.
     */
    private fun registerAppLanguageChannel(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app/app_language")
            .setMethodCallHandler { call, result ->
                if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
                    when (call.method) {
                        "isSupported" -> result.success(false)
                        else -> result.notImplemented()
                    }
                    return@setMethodCallHandler
                }
                val localeManager = getSystemService(LocaleManager::class.java)
                when (call.method) {
                    "isSupported" -> result.success(true)
                    // An empty list means the app follows the device languages.
                    "read" -> result.success(localeManager.applicationLocales.get(0)?.language)
                    "write" -> {
                        val languageCode = call.arguments as? String
                        localeManager.applicationLocales =
                            if (languageCode == null) LocaleList.getEmptyLocaleList()
                            else LocaleList.forLanguageTags(languageCode)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
