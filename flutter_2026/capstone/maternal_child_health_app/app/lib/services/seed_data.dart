import 'store.dart';

Future<void> seedDemoData() async {
  if (Store.current != null) {
    await Store.syncFromBackend();
  }
}