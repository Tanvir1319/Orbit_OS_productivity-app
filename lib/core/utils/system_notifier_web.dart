import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

Future<bool> requestPermission() async {
  try {
    final result = await web.Notification.requestPermission().toDart;
    return result.toDart == 'granted';
  } catch (_) {
    return false;
  }
}

Future<void> notify({
  required String title,
  required String body,
}) async {
  try {
    // 1. Flash the browser tab title so Desktop/Web users always see it in the tab
    final originalTitle = web.document.title;
    web.document.title = '🔔 $title';
    Timer(const Duration(seconds: 6), () {
      if (web.document.title == '🔔 $title') {
        web.document.title = originalTitle;
      }
    });

    // 2. Request permission automatically if not yet asked, then fire OS/Browser notification
    var perm = web.Notification.permission;
    if (perm == 'default') {
      final res = await web.Notification.requestPermission().toDart;
      perm = res.toDart;
    }
    if (perm == 'granted') {
      web.Notification(title, web.NotificationOptions(body: body));
    }
  } catch (_) {}
}
