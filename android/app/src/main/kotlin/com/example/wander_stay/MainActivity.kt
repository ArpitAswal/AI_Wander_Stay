package com.example.wander_stay

import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ResolveInfo
import android.net.Uri
import android.os.Build
import androidx.biometric.AuthenticationRequest
import androidx.biometric.AuthenticationResult
import androidx.biometric.AuthenticationResultLauncher
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.biometric.registerForAuthenticationResult
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private var pendingBiometricResult: MethodChannel.Result? = null

    private val authLauncher: AuthenticationResultLauncher =
        registerForAuthenticationResult { result ->
            val channelResult = pendingBiometricResult
            pendingBiometricResult = null
            channelResult?.success(mapAuthenticationResult(result))
        }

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

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            BIOMETRIC_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "canAuthenticate" -> result.success(canAuthenticateStatus())
                "authenticate" -> handleAuthenticate(
                    title = call.argument<String>("title") ?: "Biometric Sign-In",
                    subtitle = call.argument<String>("subtitle"),
                    negativeButtonText = call.argument<String>("negativeButtonText") ?: "Cancel",
                    result = result,
                )
                else -> result.notImplemented()
            }
        }
    }

    private fun canAuthenticateStatus(): String {
        val manager = BiometricManager.from(this)
        val status = manager.canAuthenticate(
            BiometricManager.Authenticators.BIOMETRIC_STRONG or
                BiometricManager.Authenticators.BIOMETRIC_WEAK,
        )
        return when (status) {
            BiometricManager.BIOMETRIC_SUCCESS -> "available"
            BiometricManager.BIOMETRIC_ERROR_NONE_ENROLLED -> "notEnrolled"
            else -> "unavailable"
        }
    }

    private fun handleAuthenticate(
        title: String,
        subtitle: String?,
        negativeButtonText: String,
        result: MethodChannel.Result,
    ) {
        if (pendingBiometricResult != null) {
            result.success(
                mapOf(
                    "status" to "error",
                    "code" to -1,
                    "message" to "Authentication already in progress.",
                ),
            )
            return
        }

        val availability = canAuthenticateStatus()
        if (availability != "available") {
            result.success(
                mapOf(
                    "status" to availability,
                    "code" to -1,
                    "message" to "Biometric authentication is $availability.",
                ),
            )
            return
        }

        pendingBiometricResult = result
        try {
            val request = AuthenticationRequest.biometricRequest(
                title,
                AuthenticationRequest.Biometric.Fallback.CustomOption(negativeButtonText),
            ) {
                if (!subtitle.isNullOrBlank()) {
                    setSubtitle(subtitle)
                }
                setMinStrength(AuthenticationRequest.Biometric.Strength.Class2)
            }
            authLauncher.launch(request)
        } catch (t: Throwable) {
            pendingBiometricResult = null
            result.success(
                mapOf(
                    "status" to "error",
                    "code" to -1,
                    "message" to (t.message ?: "Failed to launch biometric prompt."),
                ),
            )
        }
    }

    private fun mapAuthenticationResult(result: AuthenticationResult): Map<String, Any> {
        return when (result) {
            is AuthenticationResult.Success -> mapOf("status" to "success")
            is AuthenticationResult.Error -> {
                val status = when (result.errorCode) {
                    BiometricPrompt.ERROR_USER_CANCELED,
                    BiometricPrompt.ERROR_NEGATIVE_BUTTON,
                    BiometricPrompt.ERROR_CANCELED -> "cancelled"
                    BiometricPrompt.ERROR_LOCKOUT,
                    BiometricPrompt.ERROR_LOCKOUT_PERMANENT -> "lockedOut"
                    BiometricPrompt.ERROR_NO_BIOMETRICS -> "notEnrolled"
                    BiometricPrompt.ERROR_HW_NOT_PRESENT,
                    BiometricPrompt.ERROR_HW_UNAVAILABLE -> "unavailable"
                    else -> "error"
                }
                mapOf(
                    "status" to status,
                    "code" to result.errorCode,
                    "message" to result.errString.toString(),
                )
            }
            is AuthenticationResult.CustomFallbackSelected -> mapOf(
                "status" to "cancelled",
                "code" to BiometricPrompt.ERROR_NEGATIVE_BUTTON,
                "message" to "Fallback selected.",
            )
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
        const val BIOMETRIC_CHANNEL = "com.example.wander_stay/biometric"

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
