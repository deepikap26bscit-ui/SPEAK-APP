import 'dart:convert';
import 'dart:js_interop';

@JS('speakoraSttStart')
external String _speakoraSttStart();

@JS('speakoraSttStop')
external String _speakoraSttStop();

@JS('speakoraSttState')
external String _speakoraSttState();

Map<String, String> _decode(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      return <String, String>{
        'status': (decoded['status'] ?? 'idle').toString(),
        'text': (decoded['text'] ?? '').toString(),
        'error': (decoded['error'] ?? '').toString(),
      };
    }
  } catch (_) {}
  return const <String, String>{
    'status': 'error',
    'text': '',
    'error': 'Could not read speech recognition state.',
  };
}

Future<Map<String, String>> startStt() async {
  try {
    return _decode(_speakoraSttStart());
  } catch (_) {
    return const <String, String>{
      'status': 'unavailable',
      'text': '',
      'error': 'Browser speech recognition is unavailable.',
    };
  }
}

Future<Map<String, String>> stopStt() async {
  try {
    return _decode(_speakoraSttStop());
  } catch (_) {
    return const <String, String>{'status': 'idle', 'text': '', 'error': ''};
  }
}

Future<Map<String, String>> getSttState() async {
  try {
    return _decode(_speakoraSttState());
  } catch (_) {
    return const <String, String>{'status': 'idle', 'text': '', 'error': ''};
  }
}
