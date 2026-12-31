import 'package:flutter/services.dart';

const MethodChannel _channel = MethodChannel('com.example.speakora/notifications');

Future<bool> requestPermission() async {
  try {
    return (await _channel.invokeMethod<bool>('requestPermission')) ?? false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}

Future<bool> scheduleDaily({
  required int id,
  required String title,
  required String body,
  required int hour,
  required int minute,
}) async {
  try {
    return (await _channel.invokeMethod<bool>('scheduleDaily', <String, dynamic>{
          'id': id,
          'title': title,
          'body': body,
          'hour': hour,
          'minute': minute,
        })) ??
        false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}

Future<void> cancel(int id) async {
  try {
    await _channel.invokeMethod<bool>('cancel', <String, dynamic>{'id': id});
  } on MissingPluginException {
    // Graceful no-op in headless tests / desktop environments.
  } on PlatformException {
    // Ignore cancel errors cleanly.
  }
}

Future<bool> showTest({
  required int id,
  required String title,
  required String body,
}) async {
  try {
    return (await _channel.invokeMethod<bool>('showTest', <String, dynamic>{
          'id': id,
          'title': title,
          'body': body,
        })) ??
        false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}
