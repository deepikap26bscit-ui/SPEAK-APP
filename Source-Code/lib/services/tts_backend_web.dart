import 'dart:js_interop';

@JS('speakoraSpeak')
external bool _speakoraSpeak(
  String text,
  double rate,
  double pitch,
  String locale,
);

@JS('speakoraPause')
external void _speakoraPause();

@JS('speakoraResume')
external bool _speakoraResume();

@JS('speakoraStop')
external void _speakoraStop();

Future<bool> speakText(
  String text, {
  double rate = 0.85,
  double pitch = 1.0,
  String locale = 'en-US',
}) async {
  try {
    return _speakoraSpeak(text, rate, pitch, locale);
  } catch (_) {
    return false;
  }
}

Future<void> pauseSpeaking() async {
  try {
    _speakoraPause();
  } catch (_) {
    // Ignore browser speech synthesis pause errors.
  }
}

Future<bool> resumeSpeaking() async {
  try {
    return _speakoraResume();
  } catch (_) {
    return false;
  }
}

Future<void> stopSpeaking() async {
  try {
    _speakoraStop();
  } catch (_) {
    // Ignore browser speech synthesis cancellation errors.
  }
}
