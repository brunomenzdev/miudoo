package br.com.miudoo.caderno

import android.app.Activity
import android.app.KeyguardManager
import android.content.Context
import android.hardware.biometrics.BiometricManager
import android.hardware.biometrics.BiometricPrompt
import android.os.Build
import android.os.CancellationSignal
import android.view.WindowManager
import io.flutter.plugin.common.MethodChannel

internal class DeviceLock(private val activity: Activity) {
    private val prefs = activity.getSharedPreferences("device-lock", Context.MODE_PRIVATE)
    private val keyguard = activity.getSystemService(KeyguardManager::class.java)
    private var pending: MethodChannel.Result? = null
    private var desired: Boolean? = null
    private var signal: CancellationSignal? = null
    private val enabled get() = prefs.getBoolean("enabled", false)

    fun state(): Map<String, Boolean> {
        val secure = WindowManager.LayoutParams.FLAG_SECURE
        if (enabled) activity.window.addFlags(secure) else activity.window.clearFlags(secure)
        return mapOf("enabled" to enabled, "available" to keyguard.isDeviceSecure)
    }

    @Suppress("DEPRECATION")
    fun confirm(change: Boolean?, title: String, result: MethodChannel.Result) {
        if (pending != null || !keyguard.isDeviceSecure) {
            result.success(false)
            return
        }
        pending = result
        desired = change
        try {
            if (Build.VERSION.SDK_INT >= 30) {
                val prompt = BiometricPrompt.Builder(activity)
                    .setTitle(title)
                    .setAllowedAuthenticators(BiometricManager.Authenticators.DEVICE_CREDENTIAL)
                    .build()
                val token = CancellationSignal()
                signal = token
                prompt.authenticate(token, activity.mainExecutor, object : BiometricPrompt.AuthenticationCallback() {
                    override fun onAuthenticationSucceeded(result: BiometricPrompt.AuthenticationResult) {
                        if (signal === token) finish(true)
                    }
                    override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                        if (signal === token) finish(false)
                    }
                })
            } else {
                val intent = keyguard.createConfirmDeviceCredentialIntent(title, null)
                if (intent == null) finish(false) else activity.startActivityForResult(intent, 703)
            }
        } catch (_: Exception) {
            finish(false)
        }
    }

    fun finish(success: Boolean) {
        val result = pending ?: return
        val change = desired
        pending = null
        signal = null
        val confirmed = success && keyguard.isDeviceSecure &&
            (change == null || prefs.edit().putBoolean("enabled", change).commit())
        state()
        result.success(confirmed)
    }

    fun release() {
        signal?.cancel()
        finish(false)
    }
}
