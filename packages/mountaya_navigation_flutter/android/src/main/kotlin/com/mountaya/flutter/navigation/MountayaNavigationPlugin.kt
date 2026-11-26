package com.mountaya.flutter.navigation

import android.app.Activity
import android.app.Application
import android.os.Bundle
import io.flutter.embedding.engine.plugins.FlutterPlugin

/**
 * MountayaNavigationPlugin answers the navigation plugin's channel on Android: the location reader
 * and the platform's speech, which read the platform and decide nothing.
 *
 * Flutter makes one per engine and hands it every message on the main thread. The reader reads the
 * app's location permission again whenever one of the app's activities resumes, which is where a
 * permission granted in the system's settings or in the app's own prompt becomes known.
 */
class MountayaNavigationPlugin : FlutterPlugin {
    private var location: PlatformLocation? = null
    private var speech: PlatformSpeech? = null
    private var resumes: Resumes? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        val context = binding.applicationContext
        val location = PlatformLocation(context)
        val speech = PlatformSpeech(context)
        LocationHostApi.setUp(binding.binaryMessenger, location)
        SpeechHostApi.setUp(binding.binaryMessenger, speech)
        LocationEventsStreamHandler.register(binding.binaryMessenger, location)
        val resumes = Resumes { location.recheckPermission() }
        (context as? Application)?.registerActivityLifecycleCallbacks(resumes)
        this.location = location
        this.speech = speech
        this.resumes = resumes
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        LocationHostApi.setUp(binding.binaryMessenger, null)
        SpeechHostApi.setUp(binding.binaryMessenger, null)
        LocationEventsEventChannel(binding.binaryMessenger).setStreamHandler(null)
        resumes?.let { (binding.applicationContext as? Application)?.unregisterActivityLifecycleCallbacks(it) }
        location?.close()
        speech?.shutDown()
        location = null
        speech = null
        resumes = null
    }

    /** Tells [resumed] of each of the app's activities resuming, and of nothing else. */
    private class Resumes(
        private val resumed: () -> Unit,
    ) : Application.ActivityLifecycleCallbacks {
        override fun onActivityResumed(activity: Activity) {
            resumed()
        }

        override fun onActivityCreated(
            activity: Activity,
            savedInstanceState: Bundle?,
        ) {}

        override fun onActivityStarted(activity: Activity) {}

        override fun onActivityPaused(activity: Activity) {}

        override fun onActivityStopped(activity: Activity) {}

        override fun onActivitySaveInstanceState(
            activity: Activity,
            outState: Bundle,
        ) {}

        override fun onActivityDestroyed(activity: Activity) {}
    }
}
