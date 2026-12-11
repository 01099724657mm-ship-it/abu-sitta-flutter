import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:workmanager/workmanager.dart';

/// Background poller: keeps delivering store notifications (admin chat
/// replies, order status updates) as system notifications even when the app
/// is closed. Registered as a periodic Android worker every ~15 minutes.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      const url = String.fromEnvironment('SUPABASE_URL');
      const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
      if (!url.startsWith('https://') || anonKey.isEmpty) return true;
      await Supabase.initialize(url: url, anonKey: anonKey);
      final client = Supabase.instance.client;
      if (client.auth.currentSession == null) return true;

      final prefs = await SharedPreferences.getInstance();
      final seen =
          (prefs.getStringList('bgSeenNotifications') ?? []).toSet();
      var changed = false;

      final plugin = FlutterLocalNotificationsPlugin();
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'abu_sitta_support',
          'ردود خدمة العملاء',
          channelDescription:
              'ردود فريق خدمة عملاء أبو سته وتحديثات الطلبات',
          importance: Importance.max,
          priority: Priority.high,
        ),
      );

      Future<void> notify(String id, String title, String body) async {
        if (id.isEmpty || !seen.add(id)) return;
        changed = true;
        try {
          await plugin.show(
            id.hashCode,
            title.isEmpty ? 'رد جديد من أبو سته' : title,
            body.isEmpty ? 'افتح التطبيق لقراءة الرسالة' : body,
            details,
          );
        } catch (_) {
          // Notification permission revoked or channel missing: keep the
          // poller alive, seen stays unmarked so the in-app poller can retry.
          seen.remove(id);
          changed = true;
        }
      }

      try {
        final rows = await client
            .from('customer_notifications')
            .select('id, title, body')
            .eq('customer_id', client.auth.currentUser!.id)
            .order('created_at', ascending: false)
            .limit(20);
        for (final row in rows) {
          final map = Map<String, dynamic>.from(row as Map);
          await notify(
            (map['id'] ?? '').toString(),
            (map['title'] ?? '').toString().trim(),
            (map['body'] ?? '').toString().trim(),
          );
        }
      } catch (_) {}

      // Admin chat replies may land in chat_messages without a paired
      // customer_notifications row — poll the last messages too.
      try {
        final chat = await client
            .from('chat_messages')
            .select('id, sender, body, created_at')
            .eq('customer_id', client.auth.currentUser!.id)
            .order('created_at', ascending: false)
            .limit(10);
        for (final row in chat) {
          final map = Map<String, dynamic>.from(row as Map);
          if ((map['sender'] ?? '').toString() != 'admin') continue;
          await notify(
            'bgchat:${(map['id'] ?? map['created_at'] ?? '').toString()}',
            'رد جديد من أبو سته',
            (map['body'] ?? '').toString().trim(),
          );
        }
      } catch (_) {}

      if (changed) {
        final trimmed = seen.toList();
        await prefs.setStringList(
            'bgSeenNotifications',
            trimmed.length > 100
                ? trimmed.sublist(trimmed.length - 100)
                : trimmed);
      }
      return true;
    } catch (_) {
      // Offline, signed out, or isolate killed: workmanager retries anyway.
      return true;
    }
  });
}
