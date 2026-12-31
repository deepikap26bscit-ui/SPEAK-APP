import 'dart:js_interop';

@JS('speakoraSpeak')
external bool _speakoraSpeak(String text, double rate);

@JS('speakoraPause')
external void _speakoraPause();

@JS('speakoraResume')
external bool _speakoraResume();

@JS('speakoraStop')
external void _speakoraStop();

Future<bool> speakText(String text, {double rate = 0.85}) async {
  try {
    return _speakoraSpeak(text, rate);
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
