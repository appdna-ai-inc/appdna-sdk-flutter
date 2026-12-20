package com.appdna.flutter

import ai.appdna.sdk.AppDNA
import android.os.Looper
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
import java.util.concurrent.CountDownLatch

/**
 * What Dart's `AppDNA.billing.restorePurchases()` gets back under a purchase controller.
 *
 * Configured through the plugin's own "configure" with `billingProvider: revenueCat`, and with the plugin's own
 * [FlutterPurchaseController] answering the restore the way Dart's `AppDNARestoreOutcome.restored([...]).toMap()`
 * does, the billing channel's `restorePurchases` must succeed with the restored PRODUCT IDS, as native
 * `AppDNA.billing.restorePurchases()` returns them (and iOS, React Native and the IR's `stringArray`).
 *
 * NEGATIVE CONTROL: put back the old handler body (call `restorePurchases()`, discard its ids, answer
 * `getEntitlements().map { it.toMap() }`) and this fails with `expected:<[premium_monthly]> but was:<[]>`: under a
 * provider the SDK's entitlements are read from Play, not from the provider, so they are empty here. That is the
 * `[]` measured on the emulator and the iOS simulator with RevenueCat's Test Store.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
class RestoreReturnsProductIdsBridgeTest {

    private val plugin = AppdnaPlugin()

    private fun idle() = shadowOf(Looper.getMainLooper()).idle()

    @After
    fun tearDown() {
        AppDNA.billing.setPurchaseController(null)
        runCatching { AppDNA.shutdown() }
        idle()
    }

    @Test
    fun `restorePurchases under a purchase controller returns the restored product ids`() {
        configureWith("revenueCat")
        var dartCalls = 0
        AppDNA.billing.setPurchaseController(FlutterPurchaseController { method, _, _ ->
            assertEquals("purchaseControllerRestore", method)
            dartCalls++
            // Exactly what Dart's `AppDNARestoreOutcome.restored(['premium_monthly', 'premium_annual']).toMap()` sends.
            mapOf("type" to "restored", "productIds" to listOf("premium_monthly", "premium_annual"))
        })

        val answer = billingSuccess(MethodCall("restorePurchases", null))

        assertEquals("the restore went through the Dart controller once", 1, dartCalls)
        assertEquals(listOf("premium_monthly", "premium_annual"), answer)
    }

    @Test
    fun `restorePurchases under a purchase controller that restored nothing returns an empty list`() {
        configureWith("revenueCat")
        AppDNA.billing.setPurchaseController(FlutterPurchaseController { _, _, _ ->
            mapOf("type" to "restored", "productIds" to emptyList<String>())
        })

        assertEquals(emptyList<String>(), billingSuccess(MethodCall("restorePurchases", null)))
    }

    /** The plugin's own "configure", as Dart calls it, then wait for the SDK to be ready. */
    private fun configureWith(provider: String) {
        runCatching { AppDNA.shutdown() }
        idle()
        plugin.context = RuntimeEnvironment.getApplication()
        val ready = CountDownLatch(1)
        plugin.onMethodCall(
            MethodCall("configure", mapOf(
                "apiKey" to "adn_test_placeholder",
                "env" to "staging",
                "options" to mapOf("billingProvider" to provider, "batchSize" to 0, "logLevel" to "none"),
            )),
            object : MethodChannel.Result {
                override fun success(result: Any?) {}
                override fun error(code: String, message: String?, details: Any?) = throw AssertionError(code)
                override fun notImplemented() = throw AssertionError("configure not implemented")
            },
        )
        AppDNA.onReady { ready.countDown() }
        val deadline = System.currentTimeMillis() + 20_000
        while (ready.count > 0L && System.currentTimeMillis() < deadline) {
            idle()
            Thread.sleep(20)
        }
        assertTrue("the SDK never reached READY: the restore below would assert nothing", ready.count == 0L)
    }

    /** Run a billing-channel call and return what it succeeded with; fail on an error. */
    private fun billingSuccess(call: MethodCall): Any? {
        var settled = false
        var value: Any? = null
        plugin.handleBilling(call, object : MethodChannel.Result {
            override fun success(result: Any?) {
                value = result
                settled = true
            }
            override fun error(code: String, message: String?, details: Any?) {
                throw AssertionError("${call.method} failed: $code $message $details")
            }
            override fun notImplemented() = throw AssertionError("${call.method} not implemented")
        })
        val deadline = System.currentTimeMillis() + 10_000
        while (!settled && System.currentTimeMillis() < deadline) {
            idle()
            Thread.sleep(10)
        }
        assertTrue("${call.method} never settled its result", settled)
        return value
    }
}
