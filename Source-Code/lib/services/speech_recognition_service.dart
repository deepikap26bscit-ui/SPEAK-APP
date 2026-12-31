import 'stt_backend_io.dart'
    if (dart.library.js_interop) 'stt_backend_web.dart' as backend;

enum SttStatus {
  idle,
  permission,
  listening,
  processing,
  done,
  error,
  unavailable;

  static SttStatus fromKey(String key) {
    return switch (key) {
      'permission' => SttStatus.permission,
      'listening' => SttStatus.listening,
      'processing' => SttStatus.processing,
      'done' => SttStatus.done,
      'error' => SttStatus.error,
      'unavailable' => SttStatus.unavailable,
      _ => SttStatus.idle,
    };
  }
}

class SttSnapshot {
  const SttSnapshot({
    required this.status,
    required this.transcript,
    required this.error,
  });

  final SttStatus status;
  final String transcript;
  final String error;

  factory SttSnapshot.fromMap(Map<String, String> map) => SttSnapshot(
        status: SttStatus.fromKey(map['status'] ?? 'idle'),
        transcript: map['text'] ?? '',
        error: map['error'] ?? '',
      );
}

abstract final class SpeechRecognitionService {
  static Future<SttSnapshot> start() async =>
      SttSnapshot.fromMap(await backend.startStt());

  static Future<SttSnapshot> stop() async =>
      SttSnapshot.fromMap(await backend.stopStt());

  static Future<SttSnapshot> poll() async =>
      SttSnapshot.fromMap(await backend.getSttState());
}
