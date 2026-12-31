import 'tts_backend_io.dart'
    if (dart.library.js_interop) 'tts_backend_web.dart' as backend;

abstract final class SpeechService {
  static Future<bool> speak(String text, {double rate = 0.85}) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return Future<bool>.value(false);
    return backend.speakText(trimmed, rate: rate);
  }

  static Future<void> pause() => backend.pauseSpeaking();

  static Future<bool> resume() => backend.resumeSpeaking();

  static Future<void> stop() => backend.stopSpeaking();
}
