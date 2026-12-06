import 'system_notifier_stub.dart'
    if (dart.library.js_interop) 'system_notifier_web.dart' as impl;

/// Lightweight device/browser system notification helper (no extra plugins needed).
abstract final class SystemNotifier {
  static Future<bool> requestPermission() => impl.requestPermission();

  static Future<void> notify({
    required String title,
    required String body,
  }) =>
      impl.notify(title: title, body: body);
}
