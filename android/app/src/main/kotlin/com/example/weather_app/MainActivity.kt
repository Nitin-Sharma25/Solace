package com.example.weather_app

import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (!hasFocus) return

        // Ask for 120 Hz without switching the user's display resolution.
        // Android can still lower the rate for battery or thermal reasons.
        val display = window.decorView.display ?: return
        val current = display.mode
        val rates = display.supportedModes.filter {
            it.physicalWidth == current.physicalWidth &&
                it.physicalHeight == current.physicalHeight
        }.map { it.refreshRate }
        val preferred = rates.firstOrNull { kotlin.math.abs(it - 120f) < 1f }
            ?: rates.maxOrNull() ?: return
        val params = window.attributes
        if (preferred > 60.5f && params.preferredRefreshRate != preferred) {
            params.preferredRefreshRate = preferred
            window.attributes = params
        }
    }
}
