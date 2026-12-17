package com.paperfox.game_puzzle

import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.Vibrator
import android.media.AudioAttributes
import android.os.VibrationAttributes
import android.os.VibrationEffect
import android.os.VibratorManager
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    // The app's own platform channel (contract MENU-1
    // §2.9.1): three methods, no new permission, the
    // manifest untouched. hasVibrator answers the
    // device capability, setKeepScreenOn holds the
    // window flag while a puzzle is being played,
    // appVersion answers the package versionName.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasVibrator" -> result.success(hasVibrator())
                    "setKeepScreenOn" -> {
                        val on = call.arguments as? Boolean ?: false
                        if (on) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        }
                        result.success(null)
                    }
                    "snapHaptic" -> {
                        snapHaptic((call.arguments as? Int) ?: 0)
                        result.success(null)
                    }
                    "appVersion" -> result.success(appVersion())
                    else -> result.notImplemented()
                }
            }
    }

    private fun hasVibrator(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val manager =
                getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager
            manager?.defaultVibrator?.hasVibrator() ?: false
        } else {
            @Suppress("DEPRECATION")
            val vibrator = getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
            vibrator?.hasVibrator() ?: false
        }
    }

    // Contract SNAP-1 §2.1: one native touch-haptic
    // pulse. API 33+ lets the system apply the touch
    // setting itself; below that the setting is checked
    // here and the sonification pair maps to usage
    // touch. No other usage, ever. Fail-soft throughout.
    private fun snapHaptic(ms: Int) {
        if (ms <= 0) return
        try {
            val vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                (getSystemService(Context.VIBRATOR_MANAGER_SERVICE)
                    as? VibratorManager)?.defaultVibrator
            } else {
                @Suppress("DEPRECATION")
                getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
            } ?: return
            if (!vibrator.hasVibrator()) return
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                vibrator.vibrate(
                    VibrationEffect.createOneShot(
                        ms.toLong(), VibrationEffect.DEFAULT_AMPLITUDE),
                    VibrationAttributes.createForUsage(
                        VibrationAttributes.USAGE_TOUCH),
                )
                return
            }
            val enabled = Settings.System.getInt(
                contentResolver, Settings.System.HAPTIC_FEEDBACK_ENABLED, 1)
            if (enabled == 0) return
            val attrs = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                vibrator.vibrate(
                    VibrationEffect.createOneShot(
                        ms.toLong(), VibrationEffect.DEFAULT_AMPLITUDE),
                    attrs,
                )
            } else {
                @Suppress("DEPRECATION")
                vibrator.vibrate(ms.toLong(), attrs)
            }
        } catch (e: Exception) {
            // Fail-soft (§2.1): a silent motor, never a crash.
        }
    }

    private fun appVersion(): String {
        return try {
            val info = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.getPackageInfo(
                    packageName,
                    PackageManager.PackageInfoFlags.of(0),
                )
            } else {
                @Suppress("DEPRECATION")
                packageManager.getPackageInfo(packageName, 0)
            }
            info.versionName ?: ""
        } catch (e: Exception) {
            ""
        }
    }

    companion object {
        private const val CHANNEL = "com.paperfox.game_puzzle/app"
    }
}
