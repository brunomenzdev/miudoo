package dev.miudoo.miudoo_internal

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

/** One short, synthetic English phrase per explicit request. Never queue playback. */
internal class OfflineSpeech(private val context: Context) {
    private val main = Handler(Looper.getMainLooper())
    private var pending: MethodChannel.Result? = null
    private var engine: TextToSpeech? = null
    private val timeout = Runnable { stop() }

    fun speak(phrase: String, result: MethodChannel.Result) {
        stop()
        pending = result
        main.postDelayed(timeout, 15000)
        try {
            engine = TextToSpeech(context) { status ->
                main.post {
                    if (pending === result) {
                        if (status != TextToSpeech.SUCCESS) stop()
                        else play(phrase, result)
                    }
                }
            }
        } catch (error: RuntimeException) {
            stop()
        }
    }

    private fun play(phrase: String, result: MethodChannel.Result) {
        val tts = engine ?: return stop()
        try {
            val voice = tts.voices.orEmpty()
                .filter {
                    it.locale.language == Locale.ENGLISH.language &&
                        !it.isNetworkConnectionRequired &&
                        TextToSpeech.Engine.KEY_FEATURE_NOT_INSTALLED !in it.features.orEmpty()
                }
                .maxByOrNull { it.locale == Locale.US } ?: return stop()
            if (tts.setVoice(voice) != TextToSpeech.SUCCESS || tts.voice?.name != voice.name) {
                return stop()
            }
            tts.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                override fun onStart(id: String) {}
                override fun onDone(id: String) = complete(true)
                override fun onError(id: String) = complete(false)
                override fun onStop(id: String, interrupted: Boolean) = complete(false)
                private fun complete(success: Boolean) {
                    main.post { if (pending === result) finish(success) }
                }
            })
            if (tts.speak(phrase, TextToSpeech.QUEUE_FLUSH, null, "phrase") != TextToSpeech.SUCCESS) {
                stop()
            }
        } catch (error: RuntimeException) {
            stop()
        }
    }

    fun stop() = finish(false)

    private fun finish(success: Boolean) {
        main.removeCallbacks(timeout)
        val current = engine
        engine = null
        val result = pending
        pending = null
        try {
            current?.shutdown()
        } catch (error: RuntimeException) {
            // A disconnected speech service must not block a later retry.
        }
        result?.success(success)
    }
}
