package com.mountaya.flutter.elements

import java.util.SimpleTimeZone
import java.util.TimeZone
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

/**
 * Reads the device's time zone as the channel answers it, on the JVM, where `java.util.TimeZone` is
 * the platform's own type.
 */
internal class PlatformTimeZoneTest {
    @Test
    fun answersTheNameOfTheZoneTheDeviceKeeps() {
        assertEquals("Europe/Paris", PlatformTimeZone { TimeZone.getTimeZone("Europe/Paris") }.readTimeZone())
    }

    @Test
    fun readsTheZoneAfreshAtEachCall() {
        var zone = TimeZone.getTimeZone("Europe/Paris")
        val reader = PlatformTimeZone { zone }
        assertEquals("Europe/Paris", reader.readTimeZone())
        zone = TimeZone.getTimeZone("America/Denver")
        assertEquals("America/Denver", reader.readTimeZone())
    }

    @Test
    fun answersNothingWhereTheZoneNamesNone() {
        assertNull(PlatformTimeZone { SimpleTimeZone(0, "") }.readTimeZone())
    }

    @Test
    fun readsThePlatformsDefaultUnlessHandedAnother() {
        assertEquals(TimeZone.getDefault().id, PlatformTimeZone().readTimeZone())
    }
}
