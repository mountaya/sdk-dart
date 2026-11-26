package com.mountaya.flutter.navigation

import android.Manifest
import android.content.Context
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Build
import android.os.Bundle
import android.os.Looper

/**
 * PlatformLocation reads where the device is for a navigation, from the platform's satellite
 * positioning at the rate Dart names, a fix a second unless it names another, and tells each fix to
 * Dart while it is listened to.
 *
 * It never asks for location access: it reads positions only while the app holds
 * `ACCESS_FINE_LOCATION`, so the prompt, its wording and its moment stay the app's. An approximate
 * location alone places a traveller kilometres from where they are, so it reads nothing then. The
 * platform tells an app of a permission it grants, never this reader, so the plugin reads it again
 * as an activity resumes and on `recheckPermission`.
 *
 * It starts no foreground service. Whether a backgrounded app receives fixes is the platform's
 * policy over what the app declares and runs: since Android 10, only an app that holds
 * `ACCESS_BACKGROUND_LOCATION` or runs a foreground service of type `location` of its own does. A
 * host's request to keep reading with the screen off is accepted where the app's manifest declares
 * either, and refused where it declares neither, as iOS refuses it where the app declares no
 * background location mode.
 *
 * Each failure it meets is told to Dart while it is listened to, and it reads on where it can: a
 * device with no satellite positioning, `noProvider`, and a permission revoked between the check
 * and the request, `permissionRevoked`, both asked again at the next recheck; and the device's
 * location turned off, `providerDisabled`, told once each time it goes off, the fixes resuming
 * once it is on again.
 *
 * It is driven from the main thread, where Flutter hands every message and the platform hands each
 * fix.
 */
internal class PlatformLocation(
    private val context: Context,
) : LocationEventsStreamHandler(),
    LocationHostApi {
    private val manager: LocationManager? by lazy { context.getSystemService(LocationManager::class.java) }
    private var sink: PigeonEventSink<LocationEventMessage>? = null
    private var listener: Fixes? = null
    private var rate = LocationRateMessage.NAVIGATION

    override fun readStanding(): LocationStandingMessage = standingOf(context)

    override fun recheckPermission(): LocationStandingMessage {
        val standing = standingOf(context)
        tell(standing)
        update()
        return standing
    }

    override fun setRate(rate: LocationRateMessage) {
        if (rate == this.rate) return
        this.rate = rate
        val listener = listener ?: return
        val manager = manager ?: return
        // Updates already running are asked for again at the new rate through the listener they run
        // on, whose request the platform replaces; a permission gone since stops them.
        if (!requestUpdates(manager, listener)) remove()
    }

    override fun setBackgroundUpdates(enabled: Boolean): BackgroundUpdatesMessage =
        when {
            !enabled -> BackgroundUpdatesMessage.OFF
            declaresBackgroundLocation(context) -> BackgroundUpdatesMessage.ON
            else -> BackgroundUpdatesMessage.REFUSED
        }

    override fun onListen(
        p0: Any?,
        sink: PigeonEventSink<LocationEventMessage>,
    ) {
        this.sink = sink
        tell(standingOf(context))
        update()
    }

    override fun onCancel(p0: Any?) {
        sink = null
        update()
    }

    /** Stops reading, as the engine the plugin answers goes. */
    fun close() {
        sink = null
        update()
    }

    /**
     * Tells where the app stands, as it is read, where the reader is listened to: Dart holds the
     * standing and drops one that repeats the standing held, as it does for iOS's reader.
     */
    private fun tell(standing: LocationStandingMessage) {
        val sink = sink ?: return
        sink.success(LocationStandingEvent(standing))
    }

    /** Reads positions where the reader is listened to and the app holds the permission, and none otherwise. */
    private fun update() {
        val wanted = sink != null && isGranted(context, Manifest.permission.ACCESS_FINE_LOCATION)
        if (wanted == (listener != null)) return
        if (wanted) request() else remove()
    }

    /** Starts the platform's updates, or tells why it cannot, which the next recheck asks again. */
    private fun request() {
        val manager = manager
        if (manager == null || LocationManager.GPS_PROVIDER !in manager.allProviders) {
            fail(LocationFailureMessage.NO_PROVIDER)
            return
        }
        val listener = Fixes({ location -> sink?.success(fixOf(location)) }, ::fail)
        if (!requestUpdates(manager, listener)) return
        this.listener = listener
        // A provider turned off answers no fix until it is on again, which Dart is told now.
        if (!manager.isProviderEnabled(LocationManager.GPS_PROVIDER)) {
            listener.onProviderDisabled(LocationManager.GPS_PROVIDER)
        }
    }

    /**
     * Asks the platform for fixes at the reader's rate through [listener], which replaces the
     * request it ran on, if any. A permission that went between the check and the request reads
     * nothing, which Dart is told, and answers false.
     */
    private fun requestUpdates(
        manager: LocationManager,
        listener: Fixes,
    ): Boolean {
        val request = fixRequestOf(rate)
        try {
            manager.requestLocationUpdates(
                request.provider,
                request.intervalMilliseconds,
                request.distanceMeters,
                listener,
                Looper.getMainLooper(),
            )
        } catch (revoked: SecurityException) {
            fail(LocationFailureMessage.PERMISSION_REVOKED, revoked.message)
            return false
        }
        return true
    }

    private fun remove() {
        val listener = listener ?: return
        this.listener = null
        manager?.removeUpdates(listener)
    }

    /** Tells Dart of [failure], with what the platform said of it, where the reader is listened to. */
    private fun fail(
        failure: LocationFailureMessage,
        detail: String? = null,
    ) {
        sink?.success(LocationFailureEvent(failure, detail))
    }

    /**
     * Hands each fix on, and the provider turned off as a failure, once until it is on again. Below
     * API 30 the platform calls every member of its listener, none of them a default there, so each
     * is written.
     */
    internal class Fixes(
        private val receive: (Location) -> Unit,
        private val fail: (LocationFailureMessage) -> Unit,
    ) : LocationListener {
        private var disabled = false

        override fun onLocationChanged(location: Location) {
            receive(location)
        }

        override fun onProviderEnabled(provider: String) {
            disabled = false
        }

        override fun onProviderDisabled(provider: String) {
            if (disabled) return
            disabled = true
            fail(LocationFailureMessage.PROVIDER_DISABLED)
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
 * What the platform is asked for at a rate: the provider read, the least time between two fixes, and
 * the least distance the device moves between them, the platform handing a fix on only once both
 * have passed.
 */
internal data class FixRequest(
    val provider: String,
    val intervalMilliseconds: Long,
    val distanceMeters: Float,
)

/**
 * The request [rate] names, from the satellite positioning at either rate: for a navigation a fix a
 * second however far the device moved; for a traveller on foot a fix every 2 seconds once the device
 * moved 5 m, so up to 2.5 m/s (9 km/h) the 5 m hold a fix back and two fixes stand 5 m apart, the
 * slack a prompt falling due 55 m before its maneuver is read within.
 */
internal fun fixRequestOf(rate: LocationRateMessage): FixRequest =
    when (rate) {
        LocationRateMessage.NAVIGATION -> FixRequest(LocationManager.GPS_PROVIDER, 1_000L, 0f)
        LocationRateMessage.WALKING -> FixRequest(LocationManager.GPS_PROVIDER, 2_000L, 5f)
    }

/** [location] as the channel carries it, its accuracy where the platform states one. */
private fun fixOf(location: Location): LocationFixEvent =
    LocationFixEvent(
        longitude = location.longitude,
        latitude = location.latitude,
        accuracyMeters = if (location.hasAccuracy()) location.accuracy.toDouble() else null,
    )

/** Whether the app holds [permission]. */
private fun isGranted(
    context: Context,
    permission: String,
): Boolean = context.checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED

/** Where the app stands on location access, read from the permissions it holds. */
private fun standingOf(context: Context): LocationStandingMessage {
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
): LocationStandingMessage {
    val authorization =
        when {
            !fine && !coarse -> LocationAuthorizationMessage.NOT_DETERMINED
            background -> LocationAuthorizationMessage.ALWAYS
            else -> LocationAuthorizationMessage.WHEN_IN_USE
        }
    val accuracy = if (!fine && coarse) LocationAccuracyMessage.REDUCED else LocationAccuracyMessage.FULL
    return LocationStandingMessage(authorization, accuracy)
}

/**
 * Whether the app's manifest declares a way to read location in the background: the
 * `ACCESS_BACKGROUND_LOCATION` permission, or a service whose foreground type is `location`.
 */
private fun declaresBackgroundLocation(context: Context): Boolean {
    val flags = PackageManager.GET_PERMISSIONS or PackageManager.GET_SERVICES
    val info: PackageInfo =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            context.packageManager.getPackageInfo(context.packageName, PackageManager.PackageInfoFlags.of(flags.toLong()))
        } else {
            @Suppress("DEPRECATION")
            context.packageManager.getPackageInfo(context.packageName, flags)
        }
    if (info.requestedPermissions.orEmpty().contains(Manifest.permission.ACCESS_BACKGROUND_LOCATION)) return true
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return false
    return info.services.orEmpty().any { service ->
        (service.foregroundServiceType and ServiceInfo.FOREGROUND_SERVICE_TYPE_LOCATION) != 0
    }
}
