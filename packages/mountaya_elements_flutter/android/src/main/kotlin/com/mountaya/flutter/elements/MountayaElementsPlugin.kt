package com.mountaya.flutter.elements

import io.flutter.embedding.engine.plugins.FlutterPlugin
import okhttp3.OkHttpClient

/**
 * MountayaElementsPlugin answers the elements plugin's channel on Android: the device's geolocation
 * for the map, the time zone the device keeps, the opening of an address in the app the device opens
 * it in, and MapLibre's request hook, each of which reads the platform and decides nothing.
 *
 * Flutter makes one per engine and hands it every message on the main thread.
 */
class MountayaElementsPlugin : FlutterPlugin {
    private var geolocation: PlatformGeolocation? = null
    private var requests: PlatformRequestHook? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        val geolocation = PlatformGeolocation(binding.applicationContext)
        val requests = PlatformRequestHook(MapRequestFlutterApi(binding.binaryMessenger))
        GeolocationHostApi.setUp(binding.binaryMessenger, geolocation)
        TimeZoneHostApi.setUp(binding.binaryMessenger, PlatformTimeZone())
        LinkHostApi.setUp(binding.binaryMessenger, PlatformLinkOpener(binding.applicationContext))
        MapRequestHostApi.setUp(binding.binaryMessenger, requests)
        this.geolocation = geolocation
        this.requests = requests
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        GeolocationHostApi.setUp(binding.binaryMessenger, null)
        TimeZoneHostApi.setUp(binding.binaryMessenger, null)
        LinkHostApi.setUp(binding.binaryMessenger, null)
        MapRequestHostApi.setUp(binding.binaryMessenger, null)
        geolocation?.close()
        geolocation = null
        requests?.close()
        requests = null
    }

    companion object {
        /**
         * The app's own `OkHttpClient`, which MapLibre fetches every style, tile, sprite and glyph with while a
         * map shows, as `sdk-kotlin`'s `MapView(okHttpClient:)` takes one: the request hook's two interceptors are
         * added ahead of its own to a client built from it (`newBuilder()`), so its proxy, its certificate
         * pinning, its cache and its timeouts hold for the map's requests, and it is the client MapLibre is handed
         * back as the last map goes. Where it is null, the default, the hook builds on MapLibre's own defaults and
         * hands MapLibre back its own default client.
         *
         * An app that installs a client of its own in MapLibre's slot, `HttpRequestUtil.setOkHttpClient`, hands it
         * here instead, before the first map shows, from its `MainActivity` or its `Application`: a client set
         * later is built on as the next map first shows.
         */
        @JvmStatic
        var okHttpClient: OkHttpClient?
            get() = MapRequestHook.base
            set(value) {
                MapRequestHook.base = value
            }
    }
}
