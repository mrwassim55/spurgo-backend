package com.spurgo.app

import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    init {
        // Explicitly retain notification sound resource from stripping
        @Suppress("UNUSED_VARIABLE")
        val soundRes = R.raw.shopify_chaching
    }
}
