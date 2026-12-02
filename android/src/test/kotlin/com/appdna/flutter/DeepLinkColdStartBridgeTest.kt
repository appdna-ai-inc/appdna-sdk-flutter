package com.appdna.flutter

import ai.appdna.sdk.AppDNA
import android.os.Looper
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

/**
 * #2759, the Flutter leg: a deep link that reaches native BEFORE Dart has listened on `events/deep_link`.
 *
 * The cold-start case: a push tapped while the app was not running routes its `deep_link` as soon as the SDK is
 * ready, and Dart's `AppDNA.deepLinks.setDelegate` (which is what makes the plugin listen) runs later, from a widget.
 * The native delegate is the plugin's forwarder, set only in `onListen`, so before #2759 the link went to a null
 * delegate and Dart never saw it. Now native holds it and the plugin's `onListen` delivers it, through the
 * `shouldOpen` veto.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
class DeepLinkColdStartBridgeTest {
    private val vetoAsked = mutableListOf<String>()
    private val plugin = AppdnaPlugin { method, args, reply ->
        if (method == "shouldOpen") { vetoAsked += ((args as? Map<*, *>)?.get("url") as? String ?: "?"); reply(true) } else reply(null)
    }
    private val emitted = mutableListOf<Map<*, *>>()
    private val sink = object : EventChannel.EventSink {
        override fun success(event: Any?) { emitted += event as Map<*, *> }
        override fun error(errorCode: String?, errorMessage: String?, errorDetails: Any?) = throw AssertionError(errorCode)
        override fun endOfStream() {}
    }

    private fun idle() = shadowOf(Looper.getMainLooper()).idle()

    @After fun tearDown() {
        runCatching { plugin.deepLinkStreamHandler.onCancel(null) }
        AppDNA.deepLinks.setDelegate(null)
        idle()
    }

    @Test fun `a link handled before Dart listens reaches Dart when it listens, through the veto`() {
        plugin.context = RuntimeEnvironment.getApplication()
        // Native receives the link while Dart has no listener (the plugin's own handleDeepLink entry point).
        plugin.onMethodCall(MethodCall("handleDeepLink", mapOf("url" to "myapp://settings?tab=account")), object : MethodChannel.Result {
            override fun success(result: Any?) {}
            override fun error(code: String, message: String?, details: Any?) = throw AssertionError(code)
            override fun notImplemented() = throw AssertionError("handleDeepLink not implemented")
        })
        idle()
        assertTrue("nothing can have reached Dart yet", emitted.isEmpty())

        // Dart's setDelegate → the plugin listens.
        plugin.deepLinkStreamHandler.onListen(null, sink)
        val deadline = System.currentTimeMillis() + 5_000
        while (emitted.isEmpty() && System.currentTimeMillis() < deadline) { idle(); Thread.sleep(10) }

        assertEquals("the held link reached Dart once", 1, emitted.size)
        val e = emitted.single()
        assertEquals("onDeepLinkReceived", e["type"])
        assertEquals("myapp://settings?tab=account", (e["args"] as? Map<*, *>)?.get("url") ?: e["url"])
        assertEquals("the delivery went through the shouldOpen veto", listOf("myapp://settings?tab=account"), vetoAsked)
    }
}
