import 'package:flutter/services.dart';

const MethodChannel _sttChannel = MethodChannel('com.example.speakora/stt');

Map<String, String> _parse(Object? raw) {
  if (raw is Map) {
    return <String, String>{
      'status': (raw['status'] ?? 'idle').toString(),
      'text': (raw['text'] ?? '').toString(),
      'error': (raw['error'] ?? '').toString(),
    };
  }
  return const <String, String>{
    'status': 'unavailable',
    'text': '',
    'error': 'Speech recognition is unavailable on this device.',
  };
}

Future<Map<String, String>> startStt() async {
  try {
    final res = await _sttChannel.invokeMethod<Object?>('start');
    return _parse(res);
  } on MissingPluginException {
    return const <String, String>{
      'status': 'unavailable',
      'text': '',
      'error': 'Microphone recognition is unavailable in this environment. You can type what you said below.',
    };
  } on PlatformException catch (e) {
    return <String, String>{
      'status': 'error',
      'text': '',
      'error': e.message ?? 'Could not start microphone.',
    };
  }
}

Future<Map<String, String>> stopStt() async {
  try {
    final res = await _sttChannel.invokeMethod<Object?>('stop');
    return _parse(res);
  } on MissingPluginException {
    return const <String, String>{'status': 'idle', 'text': '', 'error': ''};
  } on PlatformException {
    return const <String, String>{'status': 'idle', 'text': '', 'error': ''};
  }
}

Future<Map<String, String>> getSttState() async {
  try {
    final res = await _sttChannel.invokeMethod<Object?>('state');
    return _parse(res);
  } on MissingPluginException {
    return const <String, String>{
      'status': 'unavailable',
      'text': '',
      'error': 'Microphone recognition is unavailable.',
    };
  } on PlatformException {
    return const <String, String>{'status': 'error', 'text': '', 'error': ''};
  }
}
