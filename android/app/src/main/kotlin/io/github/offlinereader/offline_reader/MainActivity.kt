package io.github.offlinereader.offline_reader

import android.os.Build
import android.os.Bundle
import android.view.KeyEvent
import android.view.WindowInsets
import android.view.WindowInsetsController
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var bridge: MethodChannel? = null
    private var volumePageTurning = false

    override fun onCreate(savedInstanceState: Bundle?) {
        allowDisplayCutout()
        super.onCreate(savedInstanceState)
        allowDisplayCutout()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        bridge = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "offlinereader/reader")
        bridge?.setMethodCallHandler { call, result ->
            when (call.method) {
                "enabled" -> {
                    volumePageTurning = call.arguments as? Boolean ?: false
                    result.success(null)
                }
                "readingSystemUi" -> {
                    setReadingSystemUi(call.arguments == true)
                    result.success(null)
                }
                "displayCutout" -> result.success(displayCutoutInsets())
                else -> result.notImplemented()
            }
        }
    }

    private fun allowDisplayCutout() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            window.attributes = window.attributes.apply {
                layoutInDisplayCutoutMode =
                    WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
            }
        }
    }

    private fun displayCutoutInsets(): List<Double>? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) return listOf(0.0, 0.0, 0.0, 0.0)
        val insets = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            windowManager.currentWindowMetrics.windowInsets
        } else {
            window.decorView.rootWindowInsets ?: return null
        }
        val cutout = insets.displayCutout
        val density = resources.displayMetrics.density.toDouble()
        return listOf(
            (cutout?.safeInsetLeft ?: 0) / density,
            (cutout?.safeInsetTop ?: 0) / density,
            (cutout?.safeInsetRight ?: 0) / density,
            (cutout?.safeInsetBottom ?: 0) / density,
        )
    }

    private fun setReadingSystemUi(reading: Boolean) {
        allowDisplayCutout()
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return
        window.setDecorFitsSystemWindows(false)
        val controller = window.insetsController ?: return
        val bars = WindowInsets.Type.statusBars() or WindowInsets.Type.navigationBars()
        if (reading) {
            controller.systemBarsBehavior =
                WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
            controller.hide(bars)
        } else {
            controller.show(bars)
            controller.systemBarsBehavior = WindowInsetsController.BEHAVIOR_DEFAULT
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        bridge?.setMethodCallHandler(null)
        bridge = null
        volumePageTurning = false
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        val direction = when (event.keyCode) {
            KeyEvent.KEYCODE_VOLUME_UP -> -1
            KeyEvent.KEYCODE_VOLUME_DOWN -> 1
            else -> 0
        }
        if (volumePageTurning && direction != 0) {
            if (event.action == KeyEvent.ACTION_DOWN && event.repeatCount == 0) {
                bridge?.invokeMethod("turn", direction)
            }
            return true
        }
        return super.dispatchKeyEvent(event)
    }
}
