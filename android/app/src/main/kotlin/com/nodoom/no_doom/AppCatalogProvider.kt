package com.nodoom.no_doom

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.os.Build
import java.io.ByteArrayOutputStream

/**
 * Queries Android's PackageManager for user-launchable applications.
 *
 * Strictly reads only package metadata (packageName, friendly label, and launcher icon)
 * locally on-device. Never inspects app contents, messages, or notifications.
 */
object AppCatalogProvider {
    private const val ICON_SIZE_PX = 96

    fun getInstalledLaunchableApps(context: Context): List<Map<String, Any?>> {
        val pm = context.packageManager
        val mainIntent = Intent(Intent.ACTION_MAIN, null).apply {
            addCategory(Intent.CATEGORY_LAUNCHER)
        }

        val resolveInfos = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.queryIntentActivities(mainIntent, PackageManager.ResolveInfoFlags.of(0L))
        } else {
            @Suppress("DEPRECATION")
            pm.queryIntentActivities(mainIntent, 0)
        }

        val seenPackages = HashSet<String>()
        val results = mutableListOf<Map<String, Any?>>()

        for (info in resolveInfos) {
            val activityInfo = info.activityInfo ?: continue
            val packageName = activityInfo.packageName ?: continue
            if (packageName == context.packageName || !seenPackages.add(packageName)) {
                continue
            }

            val appName = info.loadLabel(pm)?.toString()?.trim().orEmpty()
            if (appName.isEmpty()) continue

            val iconBytes = try {
                val drawable = info.loadIcon(pm)
                drawableToPngBytes(drawable)
            } catch (_: Exception) {
                null
            }

            results.add(
                mapOf(
                    "packageName" to packageName,
                    "appName" to appName,
                    "iconBytes" to iconBytes,
                )
            )
        }

        return results.sortedBy { (it["appName"] as? String)?.lowercase() ?: "" }
    }

    private fun drawableToPngBytes(drawable: Drawable): ByteArray? {
        val bitmap = if (drawable is BitmapDrawable && drawable.bitmap != null) {
            Bitmap.createScaledBitmap(drawable.bitmap, ICON_SIZE_PX, ICON_SIZE_PX, true)
        } else {
            val created = Bitmap.createBitmap(ICON_SIZE_PX, ICON_SIZE_PX, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(created)
            drawable.setBounds(0, 0, canvas.width, canvas.height)
            drawable.draw(canvas)
            created
        }

        return ByteArrayOutputStream().use { stream ->
            bitmap.compress(Bitmap.CompressFormat.PNG, 90, stream)
            stream.toByteArray()
        }
    }
}
