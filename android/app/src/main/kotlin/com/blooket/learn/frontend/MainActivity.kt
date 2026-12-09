package com.blooket.learn.frontend

import android.os.Bundle
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Apply after FlutterActivity initialization so its fullscreen setup cannot reset the bars.
        WindowCompat.enableEdgeToEdge(window)
    }
}
