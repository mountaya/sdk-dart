package com.mountaya.flutter.elements

import java.util.TimeZone

/**
 * PlatformTimeZone answers the time zone the device keeps: the name `TimeZone.getDefault()` reports,
 * the tz database's IANA name such as `Europe/Paris`, which the runtime moves as the device's settings
 * do, read afresh at each call since a traveller crosses zones. It reads the platform and decides
 * nothing: Dart hands the name on, and an app falls back where none is named.
 *
 * [current] is where the zone is read, the platform's default unless a test hands another.
 */
internal class PlatformTimeZone(
    private val current: () -> TimeZone = TimeZone::getDefault,
) : TimeZoneHostApi {
    override fun readTimeZone(): String? = current().id.takeIf { it.isNotBlank() }
}
