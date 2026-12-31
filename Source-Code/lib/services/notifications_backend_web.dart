import 'dart:js_interop';

@JS('speakoraNotifRequest')
external bool _requestNotif();

@JS('speakoraNotifShow')
external bool _showNotif(String title, String body);

Future<bool> requestPermission() async {
  try {
    return _requestNotif();
  } catch (_) {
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
  // Browsers cannot schedule background alarms when closed; keep preference locally.
  return true;
}

Future<void> cancel(int id) async {}

Future<bool> showTest({
  required int id,
  required String title,
  required String body,
}) async {
  try {
    return _showNotif(title, body);
  } catch (_) {
    return false;
  }
}
