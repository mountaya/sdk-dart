package com.mountaya.examples.mountaya_trail

import android.Manifest
import android.content.pm.PackageManager
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Trail's activity, which answers the app's `trail` channel, `lib/trail_platform.dart`'s other
 * half: what Flutter reaches only through a plugin and the SDK leaves to the app, asking for
 * when-in-use location access and keeping the screen awake while Trail navigates. It reads the
 * platform and decides nothing.
 */
class MainActivity : FlutterActivity() {
    // The calls waiting for the traveller to answer the location prompt.
    private val waiting = mutableListOf<MethodChannel.Result>()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "requestLocationAccess" -> requestLocationAccess(result)
                    "keepAwake" -> {
                        if (call.arguments == true) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    // Asks for the precise and the approximate location together, as Android 12 and later
    // require, and only where the traveller holds no precise access yet. Trail asks for no
    // background location.
    private fun requestLocationAccess(result: MethodChannel.Result) {
        if (checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            result.success(null)
            return
        }
        waiting += result
        if (waiting.size > 1) return
        requestPermissions(
            arrayOf(
                Manifest.permission.ACCESS_FINE_LOCATION,
                Manifest.permission.ACCESS_COARSE_LOCATION,
            ),
            LOCATION_REQUEST,
        )
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != LOCATION_REQUEST) return
        val answered = waiting.toList()
        waiting.clear()
        answered.forEach { it.success(null) }
    }

    private companion object {
        const val CHANNEL = "trail"
        const val LOCATION_REQUEST = 7301
    }
}
