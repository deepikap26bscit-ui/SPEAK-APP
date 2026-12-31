package com.example.speakora

import android.Manifest
import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import android.speech.tts.TextToSpeech
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar
import java.util.Locale

class MainActivity : FlutterActivity(), TextToSpeech.OnInitListener {
    private val ttsChannelName = "com.example.speakora/tts"
    private val sttChannelName = "com.example.speakora/stt"
    private val notifChannelName = "com.example.speakora/notifications"
    private val audioPermissionRequestCode = 4021
    private val notifPermissionRequestCode = 4022

    private var tts: TextToSpeech? = null
    private var ttsReady = false
    private var pendingText: String? = null
    private var pendingRate: Float = 0.85f
    private var pendingPitch: Float = 1.0f
    private var pendingLocale: String = "en-US"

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
                        val pitch = (call.argument<Double>("pitch") ?: 1.0)
                            .toFloat()
                            .coerceIn(0.6f, 1.5f)
                        val locale = call.argument<String>("locale") ?: "en-US"
                        if (text.isEmpty()) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        if (ttsReady) {
                            speakNow(text, rate, pitch, locale)
                            result.success(true)
                        } else {
                            pendingText = text
                            pendingRate = rate
                            pendingPitch = pitch
                            pendingLocale = locale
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

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, notifChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "requestPermission" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            val granted = checkSelfPermission(
                                Manifest.permission.POST_NOTIFICATIONS
                            ) == PackageManager.PERMISSION_GRANTED
                            if (!granted) {
                                requestPermissions(
                                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                                    notifPermissionRequestCode,
                                )
                            }
                            result.success(granted)
                        } else {
                            result.success(true)
                        }
                    }
                    "scheduleDaily" -> {
                        val id = call.argument<Int>("id") ?: 101
                        val title = call.argument<String>("title") ?: "SPEAKORA Reminder"
                        val body = call.argument<String>("body")
                            ?: "Time for your daily English practice!"
                        val hour = (call.argument<Int>("hour") ?: 8).coerceIn(0, 23)
                        val minute = (call.argument<Int>("minute") ?: 30).coerceIn(0, 59)
                        scheduleDailyReminder(id, title, body, hour, minute)
                        result.success(true)
                    }
                    "cancel" -> {
                        val id = call.argument<Int>("id") ?: 101
                        cancelDailyReminder(id)
                        result.success(true)
                    }
                    "showTest" -> {
                        val id = call.argument<Int>("id") ?: 901
                        val title = call.argument<String>("title") ?: "SPEAKORA Reminder"
                        val body = call.argument<String>("body")
                            ?: "Your daily vocabulary reminder is active!"
                        ReminderReceiver.showNotification(this, id, title, body)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun scheduleDailyReminder(
        id: Int,
        title: String,
        body: String,
        hour: Int,
        minute: Int,
    ) {
        ReminderReceiver.ensureChannel(this)
        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(this, ReminderReceiver::class.java).apply {
            putExtra(ReminderReceiver.EXTRA_ID, id)
            putExtra(ReminderReceiver.EXTRA_TITLE, title)
            putExtra(ReminderReceiver.EXTRA_BODY, body)
        }
        val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        val pendingIntent = PendingIntent.getBroadcast(this, id, intent, flags)

        val cal = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, hour)
            set(Calendar.MINUTE, minute)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
            if (timeInMillis <= System.currentTimeMillis()) {
                add(Calendar.DAY_OF_YEAR, 1)
            }
        }
        alarmManager.setInexactRepeating(
            AlarmManager.RTC_WAKEUP,
            cal.timeInMillis,
            AlarmManager.INTERVAL_DAY,
            pendingIntent,
        )
    }

    private fun cancelDailyReminder(id: Int) {
        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(this, ReminderReceiver::class.java)
        val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        val pendingIntent = PendingIntent.getBroadcast(this, id, intent, flags)
        alarmManager.cancel(pendingIntent)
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
                speakNow(queued, pendingRate, pendingPitch, pendingLocale)
                pendingText = null
            }
        }
    }

    private fun speakNow(text: String, rate: Float, pitch: Float, localeTag: String) {
        val targetLocale = Locale.forLanguageTag(localeTag)
        val res = tts?.setLanguage(targetLocale)
        if (res == TextToSpeech.LANG_MISSING_DATA || res == TextToSpeech.LANG_NOT_SUPPORTED) {
            tts?.setLanguage(Locale.US)
        }
        tts?.setSpeechRate(rate)
        tts?.setPitch(pitch)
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
