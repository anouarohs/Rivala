package app.rivala.mobile

import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    /**
     * v15 D1.024 — High refresh rate request.
     *
     * On Android 11+ (API 30+) we request the fastest matching display mode,
     * giving us 90Hz / 120Hz / 144Hz panels their full smoothness for
     * scroll, animations, and live ticker updates. On older devices this is
     * a no-op and the system picks the default.
     *
     * Combined with `preferMinimalPostProcessing="true"` in AndroidManifest
     * to skip TV-style image enhancements that add latency.
     */
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            window.attributes = window.attributes.apply {
                preferredDisplayModeId = bestRefreshRateModeId()
            }
        }
    }

    private fun bestRefreshRateModeId(): Int {
        val display = display ?: return 0
        val supported = display.supportedModes
        if (supported.isEmpty()) return 0
        // Pick the mode with the highest refresh rate at the active resolution.
        val current = display.mode
        val best = supported
            .filter { mode ->
                mode.physicalWidth == current.physicalWidth &&
                    mode.physicalHeight == current.physicalHeight
            }
            .maxByOrNull { it.refreshRate }
        return best?.modeId ?: 0
    }
}
