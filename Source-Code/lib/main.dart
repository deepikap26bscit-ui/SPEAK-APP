import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'providers/speakora_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = SpeakoraStore();
  await store.load();
  runApp(SpeakoraApp(store: store));
}
