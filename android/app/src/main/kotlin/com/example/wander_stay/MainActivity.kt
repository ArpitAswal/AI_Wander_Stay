package com.example.wander_stay

import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ResolveInfo
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            UPI_CHANNEL,
        ).setMethodCallHandler { call, result ->
            if (call.method == "getInstalledUpiApps") {
                result.success(findInstalledUpiApps())
            } else {
                result.notImplemented()
            }
        }
    }

    private fun findInstalledUpiApps(): List<Map<String, String>> {
        val seenPackages = linkedSetOf<String>()
        val discovered = mutableListOf<Map<String, String>>()

        // 1. Dynamically discover every installed UPI handler via `upi://pay` intent.
        val upiIntent = Intent(
            Intent.ACTION_VIEW,
            Uri.parse("upi://pay?pa=merchant@upi&pn=Merchant&cu=INR"),
        )
        val resolved: List<ResolveInfo> = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            packageManager.queryIntentActivities(
                upiIntent,
                PackageManager.ResolveInfoFlags.of(PackageManager.MATCH_DEFAULT_ONLY.toLong()),
            )
        } else {
            @Suppress("DEPRECATION")
            packageManager.queryIntentActivities(upiIntent, PackageManager.MATCH_DEFAULT_ONLY)
        }

        for (info in resolved) {
            val pkg = info.activityInfo?.packageName ?: continue
            if (!seenPackages.add(pkg)) continue
            val rawLabel = info.loadLabel(packageManager)?.toString()?.trim().orEmpty()
            val friendlyName = KNOWN_PACKAGE_LABELS[pkg] ?: rawLabel
            if (friendlyName.isNotEmpty()) {
                discovered.add(
                    mapOf(
                        "id" to (KNOWN_PACKAGE_IDS[pkg] ?: pkg),
                        "name" to friendlyName,
                    ),
                )
            }
        }

        // 2. Supplement with explicit major UPI packages in case a device restricts intent queries.
        for ((pkg, id) in KNOWN_PACKAGE_IDS) {
            if (seenPackages.contains(pkg)) continue
            if (isPackageInstalled(pkg)) {
                seenPackages.add(pkg)
                discovered.add(
                    mapOf(
                        "id" to id,
                        "name" to (KNOWN_PACKAGE_LABELS[pkg] ?: id),
                    ),
                )
            }
        }

        return discovered
    }

    private fun isPackageInstalled(packageName: String): Boolean {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.getPackageInfo(
                    packageName,
                    PackageManager.PackageInfoFlags.of(0L),
                )
            } else {
                @Suppress("DEPRECATION")
                packageManager.getPackageInfo(packageName, 0)
            }
            true
        } catch (_: PackageManager.NameNotFoundException) {
            false
        }
    }

    private companion object {
        const val UPI_CHANNEL = "com.example.wander_stay/upi_apps"

        val KNOWN_PACKAGE_IDS = linkedMapOf(
            "com.google.android.apps.nbu.paisa.user" to "gpay",
            "com.phonepe.app" to "phonepe",
            "net.one97.paytm" to "paytm",
            "in.org.npci.upiapp" to "bhim",
            "com.dreamplug.androidapp" to "cred",
            "in.amazon.mShop.android.shopping" to "amazonpay",
        )

        val KNOWN_PACKAGE_LABELS = mapOf(
            "com.google.android.apps.nbu.paisa.user" to "Google Pay",
            "com.phonepe.app" to "PhonePe",
            "net.one97.paytm" to "Paytm",
            "in.org.npci.upiapp" to "BHIM",
            "com.dreamplug.androidapp" to "CRED",
            "in.amazon.mShop.android.shopping" to "Amazon Pay",
        )
    }
}
