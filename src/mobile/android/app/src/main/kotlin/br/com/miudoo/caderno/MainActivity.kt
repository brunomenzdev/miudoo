package br.com.miudoo.caderno

import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import android.util.AtomicFile
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    companion object {
        internal val writer = Executors.newSingleThreadExecutor()
    }
    private val deviceLock by lazy { DeviceLock(this) }
    private var speaker: TextToSpeech? = null
    private var ready = false
    private var playback: MethodChannel.Result? = null
    private var serial = 0
    private var permission: MethodChannel.Result? = null
    private var selection: MethodChannel.Result? = null
    private var destination: android.net.Uri? = null

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: android.content.Intent?) {
        if (requestCode == 703) {
            deviceLock.finish(resultCode == RESULT_OK)
            return
        }
        if (requestCode != 702) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        destination = data?.data?.takeIf { resultCode == RESULT_OK && it.scheme == "content" }
        selection?.success(destination != null)
        selection = null
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 701) {
            permission?.success(grantResults.firstOrNull() == android.content.pm.PackageManager.PERMISSION_GRANTED)
            permission = null
        }
    }

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)


        MethodChannel(engine.dartExecutor.binaryMessenger, "caderno").setMethodCallHandler { call, result ->
            when (call.method) {
                "lockState" -> result.success(deviceLock.state())
                "confirmCredential" -> deviceLock.confirm(
                    call.argument<Boolean>("enabled"),
                    requireNotNull(call.argument<String>("title")),
                    result
                )
                "selectReport" -> {
                    if (selection != null) {
                        result.success(false)
                    } else {
                        val json = call.arguments == true
                        val request = android.content.Intent(android.content.Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(android.content.Intent.CATEGORY_OPENABLE)
                            type = if (json) "application/json" else "text/plain"
                            putExtra(android.content.Intent.EXTRA_TITLE, if (json) "Miudoo.json" else "Miudoo.txt")
                            putExtra(android.content.Intent.EXTRA_LOCAL_ONLY, true)
                        }
                        destination = null
                        selection = result
                        try {
                            startActivityForResult(request, 702)
                        } catch (_: Exception) {
                            selection = null
                            result.error("picker", null, null)
                        }
                    }
                }
                "writeReport" -> {
                    val target = destination
                    destination = null
                    writer.execute {
                        try {
                            val bytes = (call.arguments as String).toByteArray()
                            requireNotNull(contentResolver.openOutputStream(requireNotNull(target), "wt")).use { it.write(bytes) }
                            runOnUiThread { result.success(true) }
                        } catch (_: Exception) {
                            runOnUiThread { result.error("report", null, null) }
                        }
                    }
                }
                "noticePermission" -> {
                    if (android.os.Build.VERSION.SDK_INT < 33 || PracticeAlarm.allowed(this)) {
                        result.success(PracticeAlarm.allowed(this))
                    } else if (permission != null) {
                        result.success(false)
                    } else {
                        permission = result
                        requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS), 701)
                    }
                }
                "reminders" -> writer.execute {
                    try {
                        val state = PracticeAlarm.configure(this, call.arguments as? String)
                        runOnUiThread { result.success(state) }
                    } catch (_: Exception) {
                        runOnUiThread { result.error("reminders", null, null) }
                    }
                }
                "internalSeed" -> writer.execute {
                    try {
                        val seed = assets.open("internal.json").bufferedReader().use { it.readText() }
                        runOnUiThread { result.success(seed) }
                    } catch (_: Exception) {
                        runOnUiThread { result.error("seed", null, null) }
                    }
                }
                "readFamily", "replaceFamily",
                "readHelp", "replaceHelp", "readService", "readStage", "replaceStage", "readBook", "replaceBook",
                "readInternal", "replaceInternal", "read", "replace", "readCatalog", "replaceCatalog", "readCandidate" -> writer.execute {
                    val name = when (call.method) {
                        "readService" -> "service.pem"
                        "readHelp", "replaceHelp" -> "help.json"
                        "readStage", "replaceStage" -> "internal-next.json"
                        "readFamily", "replaceFamily" -> "family.enc"
                        "readBook", "replaceBook" -> "book-v2.json"
                        "readInternal", "replaceInternal" -> "internal-cache.json"
                        "readCandidate" -> "candidate.json"
                        "readCatalog", "replaceCatalog" -> "catalog.json"
                        else -> "journal.json"
                    }
                    val file = AtomicFile(File(noBackupFilesDir, name))
                    fun read(): String? = if (file.baseFile.exists()) {
                        val raw = file.readFully()
                        (if (name == "family.enc") FamilyVault.open(raw) else raw)
                            .decodeToString(throwOnInvalidSequence = true)
                    } else null
                    try {
                        if (call.method.startsWith("read")) {
                            val value = read()
                            runOnUiThread { result.success(value) }
                        } else {
                            check(read() == call.argument<String>("expected"))
                            val bytes = requireNotNull(call.argument<String>("value")).toByteArray()
                            val stream = file.startWrite()
                            try {
                                stream.write(if (name == "family.enc") FamilyVault.seal(bytes) else bytes)
                                file.finishWrite(stream)
                            } catch (error: Exception) {
                                file.failWrite(stream)
                                throw error
                            }
                            if (call.method == "replaceBook" && org.json.JSONObject(bytes.decodeToString()).optBoolean("draft")) {
                                PracticeAlarm.configure(this, null)
                            }
                            runOnUiThread { result.success(null) }
                        }
                    } catch (_: Exception) {
                        runOnUiThread { result.error("storage", null, null) }
                    }
                }
                "speak" -> speak(call.arguments as String, result)
                "stop" -> {
                    finishPlayback(serial.toString(), false)
                    speaker?.stop()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun finishPlayback(id: String?, ok: Boolean) {
        if (id == serial.toString()) {
            playback?.success(ok)
            playback = null
        }
    }

    private fun speak(text: String, result: MethodChannel.Result) {
        finishPlayback(serial.toString(), false)
        playback = result
        val id = (++serial).toString()
        fun play() {
            if (id != serial.toString() || playback == null) return
            val engine = speaker
            val voice = engine?.voices?.firstOrNull { it.locale.language == "en" && !it.isNetworkConnectionRequired }
            if (engine == null || voice == null || engine.setVoice(voice) != TextToSpeech.SUCCESS ||
                engine.speak(text, TextToSpeech.QUEUE_FLUSH, null, id) == TextToSpeech.ERROR) {
                finishPlayback(id, false)
            }
        }
        window.decorView.postDelayed({
            if (id == serial.toString() && playback != null) {
                speaker?.stop()
                finishPlayback(id, false)
            }
        }, 10000)
        if (ready) return play()
        speaker?.shutdown()
        speaker = TextToSpeech(this) { status ->
            runOnUiThread {
                if (id == serial.toString()) {
                    ready = status == TextToSpeech.SUCCESS
                    if (ready) play() else finishPlayback(id, false)
                }
            }
        }
        speaker?.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
            override fun onStart(id: String?) {}
            override fun onDone(id: String?) = runOnUiThread { finishPlayback(id, true) }
            @Deprecated("Android callback")
            override fun onError(id: String?) = runOnUiThread { finishPlayback(id, false) }
        })
    }

    override fun onDestroy() {
        deviceLock.release()
        speaker?.shutdown()
        super.onDestroy()
    }
}
