package com.example.fynans

import android.content.ComponentName
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * The app's one activity. It also switches the launcher icon: Dart names an
 * accent over [CHANNEL], and the matching activity-alias (see
 * AndroidManifest.xml) becomes the only launcher entry when the app goes to
 * the background, because a switch while the app shows can close it.
 */
class MainActivity : FlutterActivity() {
    private var pendingIcon: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                val icon = call.arguments as? String
                when {
                    call.method != SET_ICON -> result.notImplemented()
                    icon !in ICONS -> result.error(BAD_ICON, "No icon named $icon", null)
                    else -> {
                        pendingIcon = icon
                        result.success(null)
                    }
                }
            }
    }

    override fun onStop() {
        super.onStop()
        pendingIcon?.let(::applyIcon)
        pendingIcon = null
    }

    /** Turns on [icon]'s alias first, then turns the others off. */
    private fun applyIcon(icon: String) {
        // Adaptive icons, which the aliases use, need Android 8.
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        setEnabled(icon, true)
        ICONS.filter { it != icon }.forEach { setEnabled(it, false) }
    }

    private fun setEnabled(icon: String, enabled: Boolean) {
        val component = ComponentName(this, aliasName(icon))
        val current = packageManager.getComponentEnabledSetting(component)
        // An alias never switched keeps its manifest state: only mango is on.
        val isEnabled = current == PackageManager.COMPONENT_ENABLED_STATE_ENABLED ||
            (current == PackageManager.COMPONENT_ENABLED_STATE_DEFAULT && icon == DEFAULT_ICON)
        if (isEnabled == enabled) return
        packageManager.setComponentEnabledSetting(
            component,
            if (enabled) PackageManager.COMPONENT_ENABLED_STATE_ENABLED
            else PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
            PackageManager.DONT_KILL_APP,
        )
    }

    /** "sky" becomes com.example.fynans.IconSky, in this class's package. */
    private fun aliasName(icon: String) =
        "${javaClass.name.substringBeforeLast('.')}.Icon${icon.replaceFirstChar(Char::uppercase)}"

    companion object {
        private const val CHANNEL = "fynans/app_icon"
        private const val SET_ICON = "setIcon"
        private const val BAD_ICON = "bad_icon"
        private const val DEFAULT_ICON = "mango"
        private const val HUE_STEP = 15

        /** The presets, the wallpaper, and one icon per custom hue step. */
        private val ICONS = listOf("mango", "sky", "lilac", "teal", "wallpaper") +
            (0 until 360 step HUE_STEP).map { "hue$it" }
    }
}
