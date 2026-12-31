import 'tts_backend_io.dart'
    if (dart.library.js_interop) 'tts_backend_web.dart' as backend;

abstract final class SpeechService {
  static bool _enabled = true;
  static double _speedMultiplier = 1.0;
  static double _pitch = 1.0;
  static String _locale = 'en-US';

  static bool get isEnabled => _enabled;
  static double get speedMultiplier => _speedMultiplier;
  static double get pitch => _pitch;
  static String get locale => _locale;

  static void configure({
    bool? enabled,
    double? speedMultiplier,
    double? pitch,
    String? locale,
  }) {
    if (enabled != null) _enabled = enabled;
    if (speedMultiplier != null) {
      _speedMultiplier = speedMultiplier.clamp(0.6, 1.4);
    }
    if (pitch != null) {
      _pitch = pitch.clamp(0.75, 1.35);
    }
    if (locale != null && locale.trim().isNotEmpty) {
      _locale = locale.trim();
    }
  }

  static Future<bool> speak(String text, {double rate = 0.85}) {
    if (!_enabled) return Future<bool>.value(false);
    final trimmed = text.trim();
    if (trimmed.isEmpty) return Future<bool>.value(false);
    final effectiveRate = (rate * _speedMultiplier).clamp(0.4, 1.8);
    return backend.speakText(
      trimmed,
      rate: effectiveRate,
      pitch: _pitch,
      locale: _locale,
    );
  }

  static Future<void> pause() => backend.pauseSpeaking();

  static Future<bool> resume() {
    if (!_enabled) return Future<bool>.value(false);
    return backend.resumeSpeaking();
  }

  static Future<void> stop() => backend.stopSpeaking();
}
