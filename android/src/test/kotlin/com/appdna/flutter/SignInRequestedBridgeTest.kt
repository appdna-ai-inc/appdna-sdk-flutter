package com.appdna.flutter

import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.runTest
import org.json.JSONArray
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import java.io.File

/**
 * SPEC-571 (#2864) — the Flutter Android bridge half of `onSignInRequested`, through the REAL forwarder and the REAL
 * `invokeDart` (only the MethodChannel hop is scripted):
 *
 *  1. every reply in the shared parse fixture, in the shape the Flutter codec hands the plugin, decodes to the fixture's
 *     expected boolean through core's `SignInRequest.decodeBridgeReply`;
 *  2. a reply later than the 5 s sync-callback timeout is `false` (the core then opens the in-flow step or dismisses).
 */
@OptIn(ExperimentalCoroutinesApi::class)
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33])
class SignInRequestedBridgeTest {

    private suspend fun kotlinx.coroutines.test.TestScope.ask(reply: Any?, afterMs: Long = 0): Boolean {
        var seen: Map<String, Any?>? = null
        val got = AppdnaPlugin { method, args, answer ->
            assertEquals("onSignInRequested", method)
            seen = args
            backgroundScope.launch {
                delay(afterMs)
                answer(reply)
            }
        }.OnboardingDelegateForwarder().onSignInRequested("f", "welcome")
        assertEquals(mapOf("flowId" to "f", "stepId" to "welcome"), seen)
        return got
    }

    @Test
    fun `every fixture reply decodes as the fixture says`() = runTest {
        val fixture = JSONObject(File(fixturesRoot(), "delegate_contracts/sign_in_requested_reply_parse.fixture.json").readText())
        val cases = fixture.getJSONObject("action").getJSONArray("cases")
        val expected = fixture.getJSONObject("expect").getJSONObject("state_after").getJSONArray("results")
        for (i in 0 until cases.length()) {
            val name = cases.getJSONObject(i).getString("name")
            assertEquals(name, expected.getBoolean(i), ask(codec(cases.getJSONObject(i).opt("reply"))))
        }
    }

    @Test
    fun `a late reply is false`() = runTest {
        assertTrue(ask(true, afterMs = 4_000))
        assertFalse(ask(true, afterMs = 6_000))
    }

    /** What the StandardMessageCodec hands the plugin: HashMap / ArrayList / Integer / Boolean / String / null. */
    private fun codec(v: Any?): Any? = when (v) {
        null, JSONObject.NULL -> null
        is JSONObject -> HashMap<String, Any?>().also { m -> v.keys().forEach { m[it] = codec(v.get(it)) } }
        is JSONArray -> ArrayList<Any?>().also { l -> for (i in 0 until v.length()) l.add(codec(v.get(i))) }
        else -> v
    }

    private fun fixturesRoot(): File {
        System.getenv("APPDNA_SDK_FIXTURES_DIR")?.let { if (File(it).isDirectory) return File(it) }
        var here: File? = File(".").canonicalFile
        repeat(12) {
            val candidate = File(here, "packages/sdk-shared-fixtures")
            if (candidate.isDirectory) return candidate
            here = here?.parentFile
        }
        val synced = File("../../test/fixtures/sdk-shared-fixtures")
        if (synced.isDirectory) return synced
        error("Could not locate packages/sdk-shared-fixtures. Set APPDNA_SDK_FIXTURES_DIR.")
    }
}
