package dev.miudoo.miudoo_internal

import android.util.AtomicFile
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileNotFoundException
import java.io.IOException
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val speech by lazy { OfflineSpeech(applicationContext) }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val snapshot = AtomicFile(File(noBackupFilesDir, "journey.json"))
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dev.miudoo.internal/device")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "read", "write" -> storage.execute {
                        try {
                            val current = readSnapshot(snapshot)
                            if (call.method == "read") {
                                result.success(current)
                                return@execute
                            }
                            val next = call.argument<String>("snapshot")
                            val expected = call.argument<String>("expected")
                            when {
                                next == null || !call.hasArgument("expected") ->
                                    result.error("invalid", null, null)
                                current == next -> result.success(null)
                                current != expected -> result.error("stale", null, null)
                                else -> {
                                    writeSnapshot(snapshot, next)
                                    result.success(null)
                                }
                            }
                        } catch (error: IOException) {
                            result.error(call.method, null, null)
                        } catch (error: SecurityException) {
                            result.error(call.method, null, null)
                        }
                    }
                    "speak" -> speech.speak(call.arguments as String, result)
                    "stop" -> {
                        speech.stop()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun readSnapshot(file: AtomicFile): String? {
        return try {
            file.readFully().decodeToString(throwOnInvalidSequence = true)
        } catch (error: FileNotFoundException) {
            // Accept first use only if we can verify absence, including a legacy backup.
            val base = file.baseFile
            val names = base.parentFile?.list() ?: throw error
            if (base.name in names || base.name + ".bak" in names) throw error
            null
        }
    }

    private fun writeSnapshot(file: AtomicFile, next: String) {
        val bytes = next.encodeToByteArray()
        val stream = file.startWrite()
        try {
            stream.write(bytes)
            file.finishWrite(stream)
        } catch (error: IOException) {
            file.failWrite(stream)
            throw error
        }
        // Some Android versions only log a failed rename.
        if (!file.readFully().contentEquals(bytes)) throw IOException()
    }

    override fun onPause() {
        speech.stop()
        super.onPause()
    }

    companion object {
        // AtomicFile requires serialized access, including across activity recreation.
        private val storage = Executors.newSingleThreadExecutor()
    }
}
