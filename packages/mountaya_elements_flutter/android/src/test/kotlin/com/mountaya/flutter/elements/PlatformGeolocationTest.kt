package com.mountaya.flutter.elements

import kotlin.test.Test
import kotlin.test.assertEquals

/**
 * Reads the permissions an app holds as the channel's standing, and the providers a fix is asked
 * of, on the JVM: the parts of the native side that name no platform type. The rest reads the
 * platform and runs on a device.
 */
internal class PlatformGeolocationTest {
    @Test
    fun theFinePermissionReadsAtFullAccuracy() {
        assertEquals(
            GeolocationStandingMessage(GeolocationAuthorizationMessage.WHEN_IN_USE, GeolocationAccuracyMessage.FULL),
            standingOf(fine = true, coarse = true, background = false),
        )
    }

    @Test
    fun theCoarsePermissionAloneReadsAtReducedAccuracy() {
        assertEquals(
            GeolocationStandingMessage(GeolocationAuthorizationMessage.WHEN_IN_USE, GeolocationAccuracyMessage.REDUCED),
            standingOf(fine = false, coarse = true, background = false),
        )
    }

    @Test
    fun theBackgroundPermissionReadsAsAlways() {
        assertEquals(
            GeolocationStandingMessage(GeolocationAuthorizationMessage.ALWAYS, GeolocationAccuracyMessage.FULL),
            standingOf(fine = true, coarse = true, background = true),
        )
    }

    @Test
    fun neitherPermissionReadsAsNeverAsked() {
        assertEquals(
            GeolocationStandingMessage(GeolocationAuthorizationMessage.NOT_DETERMINED, GeolocationAccuracyMessage.FULL),
            standingOf(fine = false, coarse = false, background = false),
        )
    }

    @Test
    fun aFixIsAskedOfTheFusedProviderFromApi31() {
        assertEquals(listOf("fused", "network", "gps"), providersAt(31))
        assertEquals(listOf("fused", "network", "gps"), providersAt(36))
    }

    @Test
    fun beforeApi31AFixIsAskedOfTheNetworkProviderFirst() {
        assertEquals(listOf("network", "gps"), providersAt(30))
        assertEquals(listOf("network", "gps"), providersAt(24))
    }
}
