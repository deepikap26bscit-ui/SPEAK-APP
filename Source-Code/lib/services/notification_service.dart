import 'notifications_backend_io.dart'
    if (dart.library.js_interop) 'notifications_backend_web.dart' as backend;

abstract final class NotificationService {
  static const int vocabReminderId = 101;
  static const int learningReminderId = 102;
  static const int streakReminderId = 103;

  static Future<bool> requestPermission() => backend.requestPermission();

  static Future<bool> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) =>
      backend.scheduleDaily(
        id: id,
        title: title,
        body: body,
        hour: hour,
        minute: minute,
      );

  static Future<void> cancel(int id) => backend.cancel(id);

  static Future<bool> showTest({
    required int id,
    required String title,
    required String body,
  }) =>
      backend.showTest(id: id, title: title, body: body);
}
