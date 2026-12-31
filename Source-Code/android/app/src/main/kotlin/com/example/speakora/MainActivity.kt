package com.example.speakora

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Bundle
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import android.speech.tts.TextToSpeech
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity : FlutterActivity(), TextToSpeech.OnInitListener {
    private val ttsChannelName = "com.example.speakora/tts"
    private val sttChannelName = "com.example.speakora/stt"
    private val audioPermissionRequestCode = 4021

    private var tts: TextToSpeech? = null
    private var ttsReady = false
    private var pendingText: String? = null
    private var pendingRate: Float = 0.85f

    private var speechRecognizer: SpeechRecognizer? = null
    private var sttStatus: String = "idle"
    private var sttText: String = ""
    private var sttError: String = ""
    private var waitingForPermission = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        tts = TextToSpeech(this, this)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ttsChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "speak" -> {
                        val text = call.argument<String>("text")?.trim().orEmpty()
                        val rate = (call.argument<Double>("rate") ?: 0.85)
                            .toFloat()
                            .coerceIn(0.4f, 1.8f)
                        if (text.isEmpty()) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        if (ttsReady) {
                            speakNow(text, rate)
                            result.success(true)
                        } else {
                            pendingText = text
                            pendingRate = rate
                            result.success(true)
                        }
                    }
                    "stop" -> {
                        tts?.stop()
                        pendingText = null
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, sttChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "start" -> {
                        startListeningWithPermissionCheck()
                        result.success(
                            mapOf(
                                "status" to sttStatus,
                                "text" to sttText,
                                "error" to sttError,
                            )
                        )
                    }
                    "stop" -> {
                        stopListening()
                        result.success(
                            mapOf(
                                "status" to sttStatus,
                                "text" to sttText,
                                "error" to sttError,
                            )
                        )
                    }
                    "state" -> {
                        result.success(
                            mapOf(
                                "status" to sttStatus,
                                "text" to sttText,
                                "error" to sttError,
                            )
                        )
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun startListeningWithPermissionCheck() {
        val granted = checkSelfPermission(Manifest.permission.RECORD_AUDIO) ==
            PackageManager.PERMISSION_GRANTED
        if (!granted) {
            waitingForPermission = true
            sttStatus = "permission"
            sttError = "Please allow microphone permission to practice speaking."
            requestPermissions(
                arrayOf(Manifest.permission.RECORD_AUDIO),
                audioPermissionRequestCode,
            )
            return
        }
        startSpeechRecognizer()
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == audioPermissionRequestCode && waitingForPermission) {
            waitingForPermission = false
            val granted = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED
            if (granted) {
                startSpeechRecognizer()
            } else {
                sttStatus = "error"
                sttError = "Microphone permission was denied. Enable it in Settings to speak."
            }
        }
    }

    private fun startSpeechRecognizer() {
        runOnUiThread {
            if (!SpeechRecognizer.isRecognitionAvailable(this)) {
                sttStatus = "unavailable"
                sttError = "Speech recognition is unavailable on this device."
                return@runOnUiThread
            }

            tts?.stop()
            sttText = ""
            sttError = ""
            sttStatus = "listening"

            if (speechRecognizer == null) {
                speechRecognizer = SpeechRecognizer.createSpeechRecognizer(this)
                speechRecognizer?.setRecognitionListener(object : RecognitionListener {
                    override fun onReadyForSpeech(params: Bundle?) {
                        sttStatus = "listening"
                    }

                    override fun onBeginningOfSpeech() {}
                    override fun onRmsChanged(rmsdB: Float) {}
                    override fun onBufferReceived(buffer: ByteArray?) {}

                    override fun onEndOfSpeech() {
                        if (sttStatus == "listening") {
                            sttStatus = "processing"
                        }
                    }

                    override fun onError(error: Int) {
                        if (error == SpeechRecognizer.ERROR_NO_MATCH ||
                            error == SpeechRecognizer.ERROR_SPEECH_TIMEOUT
                        ) {
                            sttStatus = "error"
                            sttError = "No speech detected. Tap the mic and speak clearly."
                        } else if (error == SpeechRecognizer.ERROR_INSUFFICIENT_PERMISSIONS) {
                            sttStatus = "error"
                            sttError = "Microphone permission is required."
                        } else {
                            sttStatus = "error"
                            sttError = "Could not recognize speech. Please try again."
                        }
                    }

                    override fun onResults(results: Bundle?) {
                        val matches = results
                            ?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                        sttText = matches?.firstOrNull().orEmpty().trim()
                        sttStatus = if (sttText.isEmpty()) "error" else "done"
                        if (sttText.isEmpty()) {
                            sttError = "No speech detected. Tap the mic and try again."
                        }
                    }

                    override fun onPartialResults(partialResults: Bundle?) {
                        val matches = partialResults
                            ?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                        val partial = matches?.firstOrNull().orEmpty().trim()
                        if (partial.isNotEmpty()) {
                            sttText = partial
                        }
                    }

                    override fun onEvent(eventType: Int, params: Bundle?) {}
                })
            }

            val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                putExtra(
                    RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                    RecognizerIntent.LANGUAGE_MODEL_FREE_FORM,
                )
                putExtra(RecognizerIntent.EXTRA_LANGUAGE, "en-US")
                putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true)
                putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)
            }
            speechRecognizer?.startListening(intent)
        }
    }

    private fun stopListening() {
        runOnUiThread {
            speechRecognizer?.stopListening()
            if (sttStatus == "listening" || sttStatus == "processing") {
                sttStatus = if (sttText.isNotEmpty()) "done" else "idle"
            }
        }
    }

    override fun onInit(status: Int) {
        if (status == TextToSpeech.SUCCESS) {
            val langResult = tts?.setLanguage(Locale.US)
            ttsReady = langResult != TextToSpeech.LANG_MISSING_DATA &&
                langResult != TextToSpeech.LANG_NOT_SUPPORTED
            if (!ttsReady) {
                val fallback = tts?.setLanguage(Locale.getDefault())
                ttsReady = fallback != TextToSpeech.LANG_MISSING_DATA &&
                    fallback != TextToSpeech.LANG_NOT_SUPPORTED
            }
            val queued = pendingText
            if (ttsReady && queued != null) {
                speakNow(queued, pendingRate)
                pendingText = null
            }
        }
    }

    private fun speakNow(text: String, rate: Float) {
        tts?.setSpeechRate(rate)
        tts?.speak(text, TextToSpeech.QUEUE_FLUSH, null, "speakora_utterance")
    }

    override fun onDestroy() {
        speechRecognizer?.destroy()
        speechRecognizer = null
        tts?.stop()
        tts?.shutdown()
        tts = null
        super.onDestroy()
    }
}
