package com.mountaya.flutter.navigation

import kotlin.test.Test
import kotlin.test.assertEquals

/**
 * Reads the permissions an app holds as the channel's standing, the provider turned off as a
 * failure, and what each rate asks of the platform, on the JVM: the parts of the native side that
 * need no platform to answer. The rest reads the platform and runs on a device.
 */
internal class PlatformLocationTest {
    @Test
    fun aNavigationIsReadFromTheSatellitePositioningEverySecondHoweverFarTheDeviceMoved() {
        assertEquals(
            FixRequest(provider = "gps", intervalMilliseconds = 1_000L, distanceMeters = 0f),
            fixRequestOf(LocationRateMessage.NAVIGATION),
        )
    }

    @Test
    fun aWalkerIsReadFromTheSatellitePositioningEveryTwoSecondsOnceTheDeviceMovedFiveMeters() {
        assertEquals(
            FixRequest(provider = "gps", intervalMilliseconds = 2_000L, distanceMeters = 5f),
            fixRequestOf(LocationRateMessage.WALKING),
        )
    }

    @Test
    fun aProviderTurnedOffIsToldOnceUntilItIsOnAgain() {
        val failures = mutableListOf<LocationFailureMessage>()
        val fixes = PlatformLocation.Fixes({}, { failures += it })

        fixes.onProviderDisabled("gps")
        fixes.onProviderDisabled("gps")
        assertEquals(listOf(LocationFailureMessage.PROVIDER_DISABLED), failures)

        fixes.onProviderEnabled("gps")
        fixes.onProviderDisabled("gps")
        assertEquals(
            listOf(LocationFailureMessage.PROVIDER_DISABLED, LocationFailureMessage.PROVIDER_DISABLED),
            failures,
        )
    }

    @Test
    fun aProviderTurnedOnTellsNothing() {
        val failures = mutableListOf<LocationFailureMessage>()
        val fixes = PlatformLocation.Fixes({}, { failures += it })

        fixes.onProviderEnabled("gps")

        assertEquals(emptyList(), failures)
    }

    @Test
    fun theFinePermissionReadsAtFullAccuracy() {
        assertEquals(
            LocationStandingMessage(LocationAuthorizationMessage.WHEN_IN_USE, LocationAccuracyMessage.FULL),
            standingOf(fine = true, coarse = true, background = false),
        )
    }

    @Test
    fun theCoarsePermissionAloneReadsAtReducedAccuracy() {
        assertEquals(
            LocationStandingMessage(LocationAuthorizationMessage.WHEN_IN_USE, LocationAccuracyMessage.REDUCED),
            standingOf(fine = false, coarse = true, background = false),
        )
    }

    @Test
    fun theBackgroundPermissionReadsAsAlways() {
        assertEquals(
            LocationStandingMessage(LocationAuthorizationMessage.ALWAYS, LocationAccuracyMessage.FULL),
            standingOf(fine = true, coarse = true, background = true),
        )
    }

    @Test
    fun neitherPermissionReadsAsNeverAsked() {
        assertEquals(
            LocationStandingMessage(LocationAuthorizationMessage.NOT_DETERMINED, LocationAccuracyMessage.FULL),
            standingOf(fine = false, coarse = false, background = false),
        )
    }
}
