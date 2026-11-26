package com.mountaya.flutter.elements

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.location.LocationRequest
import android.os.Build
import android.os.Bundle
import android.os.Looper
import android.os.SystemClock

/**
 * PlatformGeolocation reads the device's position for a map, one fix at a time, from the platform's
 * location services.
 *
 * It never asks for location access: it reads a fix only while the app holds
 * `ACCESS_FINE_LOCATION`, so the prompt, its wording and its moment stay the app's. A reader who
 * allowed only an approximate location is located nowhere rather than kilometres away: with the
 * coarse permission alone it reads nothing and answers `denied`. Dart decides how old a held fix may
 * be and how long a fix is waited for; this side reads the fix, its accuracy and its age.
 *
 * It asks for a fix to about a hundred meters, a city block, as the iOS side asks Core Location for
 * `kCLLocationAccuracyHundredMeters` (SPEC.md section 8): from API 31 the fused provider at
 * `QUALITY_BALANCED_POWER_ACCURACY`, and before it the network provider, each falling back on the
 * satellites' provider where it is off.
 *
 * It makes nothing until it is asked, so a map that never locates touches no location service, and
 * reads the platform on the main thread, where Flutter hands every message and the platform hands
 * each fix.
 */
internal class PlatformGeolocation(
    private val context: Context,
) : GeolocationHostApi {
    private val manager: LocationManager? by lazy { context.getSystemService(LocationManager::class.java) }
    private var listener: LocationListener? = null
    private val waiting = mutableListOf<(Result<GeolocationAnswerMessage>) -> Unit>()

    override fun readStanding(): GeolocationStandingMessage = standingOf(context)

    override fun lastReading(): GeolocationReadingMessage? {
        if (!isPrecise()) return null
        val manager = manager ?: return null
        val newest =
            try {
                manager
                    .getProviders(true)
                    .mapNotNull { manager.getLastKnownLocation(it) }
                    .maxByOrNull { it.elapsedRealtimeNanos }
            } catch (revoked: SecurityException) {
                // The permission went between the check and the read: nothing is read.
                null
            } ?: return null
        return readingOf(newest)
    }

    override fun requestReading(callback: (Result<GeolocationAnswerMessage>) -> Unit) {
        if (!isPrecise()) {
            callback(Result.success(GeolocationAnswerMessage(GeolocationOutcomeMessage.DENIED)))
            return
        }
        waiting.add(callback)
        if (waiting.size > 1) return
        val manager = manager
        val enabled = manager?.getProviders(true).orEmpty()
        val provider = providersAt(Build.VERSION.SDK_INT).firstOrNull { it in enabled }
        if (manager == null || provider == null) {
            answer(GeolocationAnswerMessage(GeolocationOutcomeMessage.UNAVAILABLE))
            return
        }
        val listener =
            OneFix { location ->
                answer(
                    if (location == null) {
                        GeolocationAnswerMessage(GeolocationOutcomeMessage.UNAVAILABLE)
                    } else {
                        GeolocationAnswerMessage(GeolocationOutcomeMessage.LOCATED, readingOf(location))
                    },
                )
            }
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val request =
                    LocationRequest
                        .Builder(0L)
                        .setQuality(LocationRequest.QUALITY_BALANCED_POWER_ACCURACY)
                        .build()
                manager.requestLocationUpdates(provider, request, context.mainExecutor, listener)
            } else {
                manager.requestLocationUpdates(provider, 0L, 0f, listener, Looper.getMainLooper())
            }
            this.listener = listener
        } catch (revoked: SecurityException) {
            // The permission went between the check and the request: no fix comes.
            answer(GeolocationAnswerMessage(GeolocationOutcomeMessage.UNAVAILABLE))
        }
    }

    override fun cancelReading() {
        answer(GeolocationAnswerMessage(GeolocationOutcomeMessage.UNAVAILABLE))
    }

    /** Settles every fix still asked for, as the engine the plugin answers goes. */
    fun close() {
        answer(GeolocationAnswerMessage(GeolocationOutcomeMessage.UNAVAILABLE))
    }

    /** Stops asking the platform, and settles every fix asked for with [answer]. */
    private fun answer(answer: GeolocationAnswerMessage) {
        listener?.let { manager?.removeUpdates(it) }
        listener = null
        val answered = waiting.toList()
        waiting.clear()
        answered.forEach { it(Result.success(answer)) }
    }

    private fun isPrecise(): Boolean = isGranted(context, Manifest.permission.ACCESS_FINE_LOCATION)

    /**
     * Hands the first fix the platform reports on, and null where the provider asked is turned off.
     * Below API 30 the platform calls every member of its listener, none of them a default there, so
     * each is written.
     */
    private class OneFix(
        private val receive: (Location?) -> Unit,
    ) : LocationListener {
        override fun onLocationChanged(location: Location) {
            receive(location)
        }

        override fun onProviderEnabled(provider: String) {}

        override fun onProviderDisabled(provider: String) {
            receive(null)
        }

        @Deprecated("The platform calls it below API 29 alone, and a fix says all it does.")
        override fun onStatusChanged(
            provider: String?,
            status: Int,
            extras: Bundle?,
        ) {}
    }
}

/**
 * The providers a fix is asked of on API level [sdk], the first the device holds enabled: from API
 * 31 the fused one, asked for a block's accuracy, then the network's, then the satellites'; before
 * it the network's, a block's accuracy on its own, then the satellites'. The fused provider is
 * not asked before API 31, where the platform reads a request to it at a city's accuracy.
 */
internal fun providersAt(sdk: Int): List<String> =
    if (sdk >= Build.VERSION_CODES.S) {
        listOf("fused", "network", "gps")
    } else {
        listOf("network", "gps")
    }

/** [location] as the channel carries it: its accuracy where the platform states one, and how long ago it was made. */
private fun readingOf(location: Location): GeolocationReadingMessage =
    GeolocationReadingMessage(
        longitude = location.longitude,
        latitude = location.latitude,
        accuracyMeters = if (location.hasAccuracy()) location.accuracy.toDouble() else null,
        ageMilliseconds = ((SystemClock.elapsedRealtimeNanos() - location.elapsedRealtimeNanos) / 1_000_000L).coerceAtLeast(0L),
    )

/** Whether the app holds [permission]. */
private fun isGranted(
    context: Context,
    permission: String,
): Boolean = context.checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED

/** Where the app stands on location access, read from the permissions it holds. */
private fun standingOf(context: Context): GeolocationStandingMessage {
    val fine = isGranted(context, Manifest.permission.ACCESS_FINE_LOCATION)
    val coarse = isGranted(context, Manifest.permission.ACCESS_COARSE_LOCATION)
    // Below API 29 a location permission reads in the background too.
    val background =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            isGranted(context, Manifest.permission.ACCESS_BACKGROUND_LOCATION)
        } else {
            fine || coarse
        }
    return standingOf(fine = fine, coarse = coarse, background = background)
}

/**
 * Where the app stands on location access, from the permissions it holds: the platform tells a
 * permission never asked for from one refused only to the app's own activity, so holding neither
 * reads as never asked, and the approximate permission alone as reduced accuracy.
 */
internal fun standingOf(
    fine: Boolean,
    coarse: Boolean,
    background: Boolean,
): GeolocationStandingMessage {
    val authorization =
        when {
            !fine && !coarse -> GeolocationAuthorizationMessage.NOT_DETERMINED
            background -> GeolocationAuthorizationMessage.ALWAYS
            else -> GeolocationAuthorizationMessage.WHEN_IN_USE
        }
    val accuracy = if (!fine && coarse) GeolocationAccuracyMessage.REDUCED else GeolocationAccuracyMessage.FULL
    return GeolocationStandingMessage(authorization, accuracy)
}
