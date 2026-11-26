package com.mountaya.flutter.elements

import android.content.Context
import android.content.Intent
import android.net.Uri

/**
 * PlatformLinkOpener opens an address in the app the device opens that kind of address in, through
 * a view intent, as the native SDKs' elements open a credit's link. It reads the platform and
 * decides nothing: Dart has read the address and chosen to open it.
 *
 * It starts the activity from the application's context, so the app it opens runs in a task of its
 * own, and answers whether an app took the address: none does where no app handles it or the
 * platform refuses the intent.
 */
internal class PlatformLinkOpener(
    private val context: Context,
) : LinkHostApi {
    override fun openUrl(
        url: String,
        callback: (Result<Boolean>) -> Unit,
    ) {
        val opened =
            try {
                context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                true
            } catch (_: Exception) {
                // No app handles the address, or the platform refused the intent: nothing opened.
                false
            }
        callback(Result.success(opened))
    }
}
