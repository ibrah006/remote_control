package com.example.remote_control

import io.flutter.embedding.android.FlutterActivity

import android.os.Bundle
import android.view.HapticFeedbackConstants
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "myapp/haptic"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
            call, result ->
            if (call.method == "performHaptic") {
                // Use strong vibration feedback
                window.decorView.performHapticFeedback(HapticFeedbackConstants.LONG_PRESS)
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }
}

