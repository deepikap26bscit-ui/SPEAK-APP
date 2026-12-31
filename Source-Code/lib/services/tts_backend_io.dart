import 'package:flutter/services.dart';

const MethodChannel _channel = MethodChannel('com.example.speakora/tts');

Future<bool> speakText(
  String text, {
  double rate = 0.85,
  double pitch = 1.0,
  String locale = 'en-US',
}) async {
  try {
    final result = await _channel.invokeMethod<bool>('speak', <String, dynamic>{
      'text': text,
      'rate': rate,
      'pitch': pitch,
      'locale': locale,
    });
    return result ?? false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}

Future<void> pauseSpeaking() async {
  // Android TextToSpeech has stop() rather than mid-utterance pause().
  await stopSpeaking();
}

Future<bool> resumeSpeaking() async {
  return false;
}

Future<void> stopSpeaking() async {
  try {
    await _channel.invokeMethod<bool>('stop');
  } on MissingPluginException {
    // No native TTS handler available in test/unsupported environments.
  } on PlatformException {
    // Ignore stop failures cleanly.
  }
}
