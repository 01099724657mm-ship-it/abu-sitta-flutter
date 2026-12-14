import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:workmanager/workmanager.dart';

import 'notifications_bg.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import 'auth.dart';
import 'fcm.dart';
import 'backend.dart';
import 'models.dart';
import 'pages.dart';
import 'profile_required.dart';
import 'sheets.dart';
import 'theme.dart';
import 'widgets.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BasitBackend.initialize();
  // Background worker: delivers store notifications (chat replies, order
  // updates) as system notifications even when the app is closed.
  await Workmanager().initialize(
    callbackDispatcher,
    isInDebugMode: false,
  );
  unawaited(Workmanager().registerPeriodicTask(
    'abu_sitta_bg_poll',
    'abuSittaPoll',
    frequency: const Duration(minutes: 15),
    constraints: Constraints(networkType: NetworkType.connected),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
  ));
  // FCM push notifications (in addition to the local poller above).
  unawaited(PushNotifications.initialize(
    role: 'customer',
    apiKey: 'AIzaSyAnhLvUAO9MoErZFHvYKuqTKNZ3A9BZ3cs',
    appId: '1:483919556951:android:2f3158e587a5aa9f610e12',
  ));
  final prefs = await SharedPreferences.getInstance();
  // Release hardening: unexpected widget/async errors must not show the
  // grey error screen to store users — log them and show a friendly panel.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };
  ErrorWidget.builder = (details) => _FriendlyErrorScreen(details: details);
  await SentryFlutter.init(
    (options) {
      options.dsn = 'https://d7eda2088de6b20483c1066346d82c3e@o4512597450227712.ingest.us.sentry.io/4512597464907776';
      options.environment = 'production';
      options.tracesSampleRate = 0.1;
    },
    appRunner: () async => runApp(AbuSittaApp(prefs: prefs)),
  );
}

/// Shown instead of the grey error box when a widget fails to build.
class _FriendlyErrorScreen extends StatelessWidget {
  final FlutterErrorDetails details;
  const _FriendlyErrorScreen({required this.details});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF0F0808),
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline_rounded,
                    color: Color(0xFFD93A3F), size: 52),
                const SizedBox(height: 18),
                const Text(
                  'حصل خطأ غير متوقع',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFF6EFE7),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'جرّب تقفل الصفحة دي وترجع تاني. لو المشكلة قامت تاني اعمل تحديث للتطبيق.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    height: 1.5,
                    color: Color(0xFFBBAFA4),
                  ),
                ),
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: () =>
                      Navigator.maybePop(context),
                  child: const Text('رجوع'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AbuSittaApp extends StatefulWidget {
  final SharedPreferences prefs;
  const AbuSittaApp({super.key, required this.prefs});

  @override
  State<AbuSittaApp> createState() => _AbuSittaAppState();
}

class _AbuSittaAppState extends State<AbuSittaApp> with WidgetsBindingObserver {
  late ThemeMode _theme;
  late ShopCatalog _catalog;
  bool _showSplash = true;
  late bool _signedIn;
  late String _authMethod;
  late String _customerName;
  late String _customerPhone;
  late String _customerEmail;
  late String _customerPhotoPath;
  late String _address;
  late String _selectedSlot;
  late String _lastSynced;
  late Set<String> _favorites;
  List<OrderRecord> _orders = [];
  List<Announcement> _announcements = [];
  bool _syncing = false;
  bool _googleAuthPending = false;
  String? _authError;
  int _unreadAnnouncements = 0;
  Timer? _announcementTimer;
  Timer? _supportReplyTimer;
  StreamSubscription<AuthState>? _authSubscription;
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initNotifications();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ensureNotificationPermission();
    });
    _theme = ThemeMode.values.firstWhere(
      (m) => m.name == widget.prefs.getString('theme'),
      orElse: () => ThemeMode.system,
    );
    _catalog = _loadCachedCatalog();
    _authMethod = widget.prefs.getString('authMethod') ?? 'guest';
    final authUser =
        BasitBackend.isConfigured ? BasitBackend.client.auth.currentUser : null;
    _signedIn = authUser != null;
    if (authUser != null) {
      _authMethod =
          authUser.appMetadata['provider'] == 'google' ? 'google' : 'email';
    }
    _customerName = widget.prefs.getString('customerName') ?? '';
    _customerPhone = widget.prefs.getString('customerPhone') ?? '';
    _customerEmail = widget.prefs.getString('customerEmail') ?? '';
    _customerPhotoPath = widget.prefs.getString(_profilePhotoPrefsKey) ?? '';
    _address = widget.prefs.getString('address') ?? '';
    _selectedSlot = widget.prefs.getString('selectedSlot') ??
        (_catalog.deliverySlots.isNotEmpty
            ? _catalog.deliverySlots.first
            : 'أقرب وقت');
    _lastSynced = widget.prefs.getString('lastSynced') ?? '';
    _favorites = (widget.prefs.getStringList('favorites') ?? []).toSet();

    final storedOrders = widget.prefs.getString('orders');
    if (storedOrders != null && storedOrders.isNotEmpty) {
      try {
        _orders = (jsonDecode(storedOrders) as List<dynamic>)
            .map((o) => OrderRecord.fromJson(o as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _orders = [];
      }
    }
    final storedAnnouncements = widget.prefs.getString('announcements');
    if (storedAnnouncements != null && storedAnnouncements.isNotEmpty) {
      try {
        _announcements = (jsonDecode(storedAnnouncements) as List<dynamic>)
            .map((a) => Announcement.fromJson(a as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _announcements = [];
      }
    }
    _unreadAnnouncements = widget.prefs.getInt('unreadAnnouncements') ?? 0;
    _hydrateFromSession();
    _syncCatalog(silent: true);
    if (BasitBackend.isConfigured) {
      _authSubscription =
          BasitBackend.client.auth.onAuthStateChange.listen((event) {
        final user = event.session?.user;
        if (user == null) {
          if (event.event == AuthChangeEvent.signedOut && mounted) {
            setState(() {
              _signedIn = false;
              _authMethod = 'guest';
              _googleAuthPending = false;
            });
            widget.prefs
              ..setBool('signedIn', false)
              ..setString('authMethod', 'guest');
          }
          return;
        }
        if (mounted) {
          setState(() {
            _authError = null;
            _googleAuthPending = false;
          });
        }
        final meta = user.userMetadata ?? const {};
        completeAuth(AuthResult(
          method: user.appMetadata['provider'] == 'google' ? 'google' : 'email',
          name: (meta['full_name'] ?? meta['name'] ?? '').toString(),
          phone: user.phone ?? '',
          email: user.email ?? '',
        ));
      }, onError: (Object error, StackTrace stackTrace) {
        if (!mounted || _signedIn) return;
        _googleAuthPending = false;
        final raw = error.toString().toLowerCase();
        final message = raw.contains('code verifier') ||
                raw.contains('code_verifier') ||
                raw.contains('pkce')
            ? 'تعذر استعادة جلسة Google. راجع إعداد رابط الرجوع في Supabase ثم أعد المحاولة.'
            : raw.contains('redirect')
                ? 'رابط الرجوع من Google غير مقبول في إعدادات Supabase.'
                : 'لم يكتمل تسجيل الدخول. تحقق من الاتصال وإعدادات Google ثم أعد المحاولة.';
        setState(() => _authError = message);
      });
    }
    _announcementTimer = Timer.periodic(
        const Duration(minutes: 1), (_) => _syncCatalog(silent: true));
    _supportReplyTimer = Timer.periodic(
        const Duration(seconds: 20), (_) => _pollSupportReplies());
    unawaited(_pollSupportReplies());
  }

  /// Shows a system notification for every unseen store notification
  /// (admin chat replies, order updates) so the customer never has to open
  /// the chat to discover an answer.
  Future<void> _pollSupportReplies() async {
    if (!BasitBackend.isConfigured ||
        BasitBackend.client.auth.currentUser == null) {
      return;
    }
    try {
      final rows = await BasitBackend.notifications();
      final seen =
          (widget.prefs.getStringList('seenNotifications') ?? []).toSet();
      var changed = false;
      Future<void> notify(String id, String title, String body) async {
        if (id.isEmpty || !seen.add(id)) return;
        changed = true;
        await _notifications.show(
          id.hashCode,
          title.isEmpty ? 'رد جديد من ${_catalog.appName}' : title,
          body.isEmpty ? 'افتح التطبيق لقراءة الرسالة' : body,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'abu_sitta_support',
              'ردود خدمة العملاء',
              channelDescription:
                  'ردود فريق خدمة عملاء أبو سته وتحديثات الطلبات',
              importance: Importance.max,
              priority: Priority.high,
            ),
          ),
        );
      }

      for (final row in rows) {
        await notify(
          (row['id'] ?? '').toString(),
          (row['title'] ?? '').toString().trim(),
          (row['body'] ?? '').toString().trim(),
        );
      }

      // Fallback: admin chat replies land in chat_messages even when the
      // notify_customer RPC is missing, so poll them too.
      try {
        final chat = await BasitBackend.chatHistory();
        for (final row in chat) {
          if ((row['sender'] ?? '').toString() != 'admin') continue;
          final id =
              'chat:${(row['id'] ?? row['created_at'] ?? '').toString()}';
          await notify(
            id,
            'رد جديد من ${_catalog.appName}',
            (row['body'] ?? '').toString().trim(),
          );
        }
      } catch (_) {}

      if (changed) {
        final trimmed = seen.toList();
        await widget.prefs.setStringList(
            'seenNotifications',
            trimmed.length > 100
                ? trimmed.sublist(trimmed.length - 100)
                : trimmed);
        // Keep the background poller in sync: replies the customer already
        // saw in-app must not fire a second system notification after the
        // app is closed.
        final bgSeen =
            (widget.prefs.getStringList('bgSeenNotifications') ?? []).toSet();
        final merged = bgSeen.union(seen).toList();
        await widget.prefs.setStringList(
            'bgSeenNotifications',
            merged.length > 100
                ? merged.sublist(merged.length - 100)
                : merged);
      }
    } catch (_) {
      // Offline or signed out: try again on the next tick.
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh the catalog on every return to the app so admin edits show
      // up immediately instead of waiting for the periodic timer.
      _syncCatalog(silent: true);
    }
    if (state != AppLifecycleState.resumed || !_googleAuthPending) {
      return;
    }

    _waitForGoogleSession();
  }

  Future<void> _waitForGoogleSession() async {
    for (var attempt = 0; attempt < 20; attempt++) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted || !_googleAuthPending) return;
      final user = BasitBackend.isConfigured
          ? BasitBackend.client.auth.currentUser
          : null;
      if (user != null) {
        final meta = user.userMetadata ?? const {};
        completeAuth(AuthResult(
          method: user.appMetadata['provider'] == 'google' ? 'google' : 'email',
          name: (meta['full_name'] ?? meta['name'] ?? '').toString(),
          phone: user.phone ?? '',
          email: user.email ?? '',
        ));
        return;
      }
    }

    if (!mounted || !_googleAuthPending) return;
    setState(() {
      _googleAuthPending = false;
      _authError =
          'عاد التطبيق من Google دون جلسة دخول. راجع رابط الرجوع المسموح في إعدادات Supabase.';
    });
  }

  Future<void> _hydrateFromSession() async {
    if (!BasitBackend.isConfigured) return;
    final user = BasitBackend.client.auth.currentUser;
    if (user == null) return;
    final meta = user.userMetadata ?? const {};
    final name = (meta['full_name'] ?? meta['name'] ?? '').toString();
    if (name.isNotEmpty) _customerName = name;
    if (_customerPhone.isEmpty) {
      final contactPhone = (meta['contact_phone'] ?? '').toString();
      if (contactPhone.isNotEmpty) {
        _customerPhone = contactPhone;
      } else if ((user.phone ?? '').isNotEmpty) {
        _customerPhone = user.phone!;
      }
    }
    // Restore the confirmed delivery profile tied to this account, so a
    // returning customer (even after reinstalling) skips the profile step.
    final serverAddress = (meta['delivery_address'] ?? '').toString();
    if (serverAddress.isNotEmpty && _address.isEmpty) {
      _address = serverAddress;
      await widget.prefs.setString('address', serverAddress);
    }
    final lat = (meta['address_lat'] as num?)?.toDouble();
    final lng = (meta['address_lng'] as num?)?.toDouble();
    if (lat != null && lng != null) {
      await widget.prefs.setDouble('addressLat', lat);
      await widget.prefs.setDouble('addressLng', lng);
    }
    if ((user.email ?? '').isNotEmpty && _customerEmail.isEmpty) {
      final email = user.email!;
      _customerEmail = email;
    }
    if (mounted) setState(() {});
    unawaited(_restoreAvatarFromServer());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _announcementTimer?.cancel();
    _supportReplyTimer?.cancel();
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initNotifications() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _notifications.initialize(
      const InitializationSettings(android: android),
      onDidReceiveNotificationResponse: (response) async {
        final url = response.payload;
        if (url != null && url.isNotEmpty) {
          final uri = Uri.tryParse(url);
          if (uri != null)
            await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
    );
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  /// Makes sure the app actually holds the Android 13+ notification
  /// permission. Store notifications are delivered both while the app is
  /// open and, through the background poller, after it is closed — but both
  /// fail silently when POST_NOTIFICATIONS was never granted, so the user
  /// gets one clear system prompt and, if it was permanently denied, a
  /// shortcut to the system settings.
  Future<void> _ensureNotificationPermission() async {
    try {
      final status = await Permission.notification.status;
      if (status.isGranted) {
        _hintBackgroundIfNeeded();
        return;
      }
      if (status.isPermanentlyDenied || status.isRestricted) {
        _openNotificationSettingsDialog();
        return;
      }
      final result = await Permission.notification.request();
      if (result.isGranted) {
        _hintBackgroundIfNeeded();
      } else if (result.isPermanentlyDenied) {
        _openNotificationSettingsDialog();
      }
    } catch (_) {
      // The dialog could not be shown on this ROM: the settings entry in
      // حسابي still lets the user grant it manually.
    }
  }

  /// Chinese OEMs (OPPO/ColorOS included) kill background workers of apps
  /// left in their battery-restricted list. Ask once, through the app's own
  /// system-settings page, to allow background activity so the closed-app
  /// poller keeps delivering messages.
  Future<void> _hintBackgroundIfNeeded() async {
    if (widget.prefs.getBool('backgroundHintShown') ?? false) return;
    if (!mounted) return;
    widget.prefs.setBool('backgroundHintShown', true);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('شغل الإشعارات في الخلفية'),
          content: const Text(
            'عشان توصلك رسائل أبو سته وأخبار الطلبات حتى لو التطبيق مقفول، '
            'افتح إعدادات التطبيق من الزرار وشغّل «السماح للنشاط في الخلفية» '
            'وقفل «توفير البطارية» للتطبيق.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('لاحقًا'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                openAppSettings();
              },
              child: const Text('فتح الإعدادات'),
            ),
          ],
        ),
      ),
    );
  }

  void _openNotificationSettingsDialog() {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('الإشعارات مقفولة'),
          content: const Text(
            'عشان تعرف رسائل فريق أبو سته وتحديثات طلبك أول بأول، '
            'افتح إعدادات الهاتف واسمح لتطبيق أبو سته بالإشعارات.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('لاحقًا'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                openAppSettings();
              },
              child: const Text('فتح الإعدادات'),
            ),
          ],
        ),
      ),
    );
  }

  ShopCatalog _loadCachedCatalog() {
    final cached = widget.prefs.getString('catalogJson');
    if (cached != null && cached.isNotEmpty) {
      try {
        final catalog =
            ShopCatalog.fromJson(jsonDecode(cached) as Map<String, dynamic>);
        if (catalog.version >= 5) return catalog;
      } catch (_) {}
    }
    return ShopCatalog.fallback();
  }

  Future<void> _syncAnnouncements(Map<String, dynamic> decoded) async {
    final items = (decoded['announcements'] as List<dynamic>? ?? [])
        .map((e) => Announcement.fromJson(e as Map<String, dynamic>))
        .where((a) => a.id.isNotEmpty)
        .toList();
    if (items.isEmpty) return;

    final encoded = jsonEncode(items
        .map((a) => {
              'id': a.id,
              'title': a.title,
              'body': a.body,
              'createdAt': a.createdAt,
              'postUrl': a.postUrl,
              'image': a.image,
            })
        .toList());
    await widget.prefs.setString('announcements', encoded);

    final previousSeen = widget.prefs.getString('lastSeenAnnouncement');
    final newest = items.first;
    final unreadBefore = widget.prefs.getInt('unreadAnnouncements') ?? 0;
    var unread = unreadBefore;

    if (previousSeen != null && previousSeen != newest.id) {
      unread = unreadBefore + 1;
      await _notifications.show(
        newest.id.hashCode,
        newest.title,
        newest.body.isEmpty ? 'عرض أو تحديث جديد من صفحة أبو سته' : newest.body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'abu_sitta_news',
            'إشعارات أبو سته',
            channelDescription: 'العروض والفيديوهات والمنشورات الجديدة',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        payload: newest.postUrl,
      );
    }

    await widget.prefs.setString('lastSeenAnnouncement', newest.id);
    await widget.prefs.setInt('unreadAnnouncements', unread);
    if (mounted) {
      setState(() {
        _announcements = items;
        _unreadAnnouncements = unread;
      });
    }
  }

  Future<void> markAnnouncementsRead() async {
    await widget.prefs.setInt('unreadAnnouncements', 0);
    if (mounted) setState(() => _unreadAnnouncements = 0);
  }

  Future<void> _syncCatalog({bool silent = false}) async {
    if (_syncing) return;
    setState(() => _syncing = true);
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      Map<String, dynamic> decoded = const {};
      var remoteLoaded = false;
      try {
        final uri = Uri.parse(
            '$remoteCatalogUrl?t=${DateTime.now().millisecondsSinceEpoch}');
        final req = await client.getUrl(uri);
        final res = await req.close().timeout(const Duration(seconds: 10));
        if (res.statusCode == 200) {
          final body = await res.transform(utf8.decoder).join();
          decoded = jsonDecode(body) as Map<String, dynamic>;
          remoteLoaded = true;
        }
      } catch (_) {
        // The live database below can still serve the catalog when the
        // GitHub file is unreachable.
      }
      final server = await BasitBackend.serverCatalogRows();
      if (server != null) {
        final extras = await BasitBackend.storeExtras();
        decoded = mergeServerCatalog(
          base: decoded,
          products: server['products'] as List<dynamic>,
          offers: server['offers'] as List<dynamic>,
          announcements: server['announcements'] as List<dynamic>,
          categories: server['categories'] as List<dynamic>,
          coupons: extras['coupons'] as List<dynamic>,
          deliveryZones: extras['deliveryZones'] as List<dynamic>,
          deliveryOptions: extras['deliveryOptions'] as List<dynamic>,
          deliverySlots: extras['deliverySlots'] as List<dynamic>,
          deliveryTime: extras['deliveryTime']?.toString(),
          deliveryFee: extras['deliveryFee'] as num?,
          freeDeliveryAbove: extras['freeDeliveryAbove'] as num?,
        );
        remoteLoaded = true;
      }
      if (!remoteLoaded) {
        // Offline: keep the cached or bundled fallback catalog.
        return;
      }
      final fresh = ShopCatalog.fromJson(decoded);
      if (fresh.products.isNotEmpty) {
        final stamp = nowLabel();
        await widget.prefs.setString('catalogJson', jsonEncode(decoded));
        await widget.prefs.setString('lastSynced', stamp);
        if (mounted) {
          setState(() {
            _catalog = fresh;
            _lastSynced = stamp;
          });
        }
      }
      await _syncAnnouncements(decoded);
    } catch (_) {
      // Keep cached or bundled fallback catalog when offline.
    } finally {
      client.close(force: true);
      if (mounted) {
        setState(() => _syncing = false);
      }
    }
  }

  Future<void> setTheme(ThemeMode mode) async {
    setState(() => _theme = mode);
    await widget.prefs.setString('theme', mode.name);
  }

  void completeAuth(AuthResult res) {
    if (!mounted) return;
    setState(() {
      _signedIn = true;
      _googleAuthPending = false;
      _authError = null;
      _authMethod = res.method;
      if (res.name.isNotEmpty && res.name != 'زائر') _customerName = res.name;
      if (_customerPhone.isEmpty && res.phone.isNotEmpty) {
        _customerPhone = res.phone;
      }
      _customerPhotoPath = widget.prefs.getString(_profilePhotoPrefsKey) ?? '';
      if (res.email.isNotEmpty) {
        _customerEmail = res.email;
      }
    });
    widget.prefs
      ..setBool('signedIn', true)
      ..setString('authMethod', res.method)
      ..setString('customerName', _customerName)
      ..setString('customerPhone', _customerPhone)
      ..setString('customerEmail', _customerEmail);
    // Pull any profile details already saved on the server for this account
    // (e.g. the customer reinstalled and signed in with the same email).
    _hydrateFromSession();
  }

  String get _profilePhotoOwnerId {
    final userId = BasitBackend.isConfigured
        ? BasitBackend.client.auth.currentUser?.id
        : null;
    return (userId ?? 'local').replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
  }

  String get _profilePhotoPrefsKey => 'customerPhotoPath_$_profilePhotoOwnerId';

  bool get _needsProfileDetails => _customerPhone.isEmpty || _address.isEmpty;

  Future<void> _confirmProfileDetails({
    required String name,
    required String phone,
    required String address,
    required double latitude,
    required double longitude,
    String? photoPath,
  }) async {
    try {
      await savePersonalInfo(
        name: name,
        contactPhone: phone,
        address: address,
        latitude: latitude,
        longitude: longitude,
      );
    } on PhoneTakenError {
      // A different account already owns this phone number: surface it to
      // the profile form instead of saving local values that would never
      // be accepted server-side.
      rethrow;
    } catch (_) {
      // Server profile update is best-effort; the local values below are
      // what the order flow uses.
    }
    if (photoPath != null && photoPath.isNotEmpty) {
      try {
        await saveProfilePhoto(photoPath);
      } catch (_) {}
      unawaited(_uploadAvatarToServer(photoPath));
    }
    if (!mounted) return;
    saveDelivery(
      customerName: name,
      customerPhone: phone,
      address: address,
      selectedSlot: _selectedSlot,
    );
    widget.prefs
      ..setDouble('addressLat', latitude)
      ..setDouble('addressLng', longitude);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم تأكيد بياناتك. أهلاً بك في ${_catalog.appName}!',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Compresses the avatar and stores it in Supabase Storage under the
  /// signed-in user's id, so it survives reinstalling the app.
  Future<void> _uploadAvatarToServer(String sourcePath) async {
    if (!BasitBackend.isConfigured) return;
    final user = BasitBackend.client.auth.currentUser;
    if (user == null) return;
    try {
      final bytes = await File(sourcePath).readAsBytes();
      var image = img.decodeImage(bytes);
      if (image == null) return;
      if (image.width > 512) {
        image = img.copyResize(image, width: 512);
      }
      final jpeg = img.encodeJpg(image, quality: 85);
      try {
        await BasitBackend.client.storage.createBucket(
          'avatars',
          BucketOptions(public: true),
        );
      } catch (_) {
        // Bucket already exists, or creation is not allowed for the anon key;
        // the upload below decides whether it works.
      }
      await BasitBackend.client.storage.from('avatars').uploadBinary(
            '${user.id}/avatar.jpg',
            jpeg,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );
    } catch (_) {
      // Server avatar is best-effort; the local photo still works.
    }
  }

  /// Restores the avatar from Supabase Storage after a reinstall.
  Future<void> _restoreAvatarFromServer() async {
    if (!BasitBackend.isConfigured) return;
    if (_customerPhotoPath.isNotEmpty) return;
    final user = BasitBackend.client.auth.currentUser;
    if (user == null) return;
    try {
      final bytes = await BasitBackend.client.storage.from('avatars').download(
            '${user.id}/avatar.jpg',
          );
      if (bytes.isEmpty) return;
      final documents = await getApplicationDocumentsDirectory();
      final dir = Directory('${documents.path}/profile');
      await dir.create(recursive: true);
      final file = File('${dir.path}/avatar_server_$_profilePhotoOwnerId.jpg');
      await file.writeAsBytes(bytes);
      if (!mounted) return;
      setState(() => _customerPhotoPath = file.path);
      await widget.prefs.setString(_profilePhotoPrefsKey, file.path);
    } catch (_) {
      // No server avatar yet; the local photo or placeholder is used.
    }
  }

  Future<void> savePersonalInfo({
    required String name,
    required String contactPhone,
    String? address,
    double? latitude,
    double? longitude,
  }) async {
    if (BasitBackend.isConfigured &&
        BasitBackend.client.auth.currentUser != null) {
      await BasitBackend.guardContactPhone(contactPhone, () async {
        await BasitBackend.updateProfile(
          name: name,
          contactPhone: contactPhone,
          address: address,
          latitude: latitude,
          longitude: longitude,
        );
      });
    }
    if (!mounted) return;
    setState(() {
      _customerName = name;
      _customerPhone = contactPhone;
    });
    await widget.prefs.setString('customerName', name);
    await widget.prefs.setString('customerPhone', contactPhone);
  }

  Future<void> saveProfilePhoto(String? sourcePath) async {
    final documents = await getApplicationDocumentsDirectory();
    final profileDirectory = Directory('${documents.path}/profile');
    await profileDirectory.create(recursive: true);
    final photoFile =
        File('${profileDirectory.path}/avatar_$_profilePhotoOwnerId');

    if (sourcePath == null) {
      if (await photoFile.exists()) await photoFile.delete();
      await widget.prefs.remove(_profilePhotoPrefsKey);
      if (mounted) setState(() => _customerPhotoPath = '');
      return;
    }

    final source = File(sourcePath);
    if (!await source.exists()) {
      throw FileSystemException('الصورة المحددة غير موجودة');
    }
    await source.copy(photoFile.path);
    await widget.prefs.setString(_profilePhotoPrefsKey, photoFile.path);
    if (mounted) setState(() => _customerPhotoPath = photoFile.path);
  }

  Future<void> reopenAuth() async {
    if (BasitBackend.isConfigured &&
        BasitBackend.client.auth.currentUser != null) {
      await BasitBackend.signOut();
    }
    if (!mounted) return;
    setState(() {
      _signedIn = false;
      _authMethod = 'guest';
    });
    await widget.prefs.setBool('signedIn', false);
    await widget.prefs.setString('authMethod', 'guest');
  }

  void toggleFavorite(String name) {
    setState(() {
      if (_favorites.contains(name)) {
        _favorites.remove(name);
      } else {
        _favorites.add(name);
      }
    });
    widget.prefs.setStringList('favorites', _favorites.toList());
  }

  void saveDelivery({
    required String customerName,
    required String customerPhone,
    required String address,
    required String selectedSlot,
  }) {
    setState(() {
      _customerName = customerName;
      _customerPhone = customerPhone;
      _address = address;
      _selectedSlot = selectedSlot;
    });
    widget.prefs
      ..setString('customerName', customerName)
      ..setString('customerPhone', customerPhone)
      ..setString('address', address)
      ..setString('selectedSlot', selectedSlot);
  }

  OrderRecord addOrder({
    required List<CartLine> lines,
    required int subtotal,
    required int deliveryFee,
    required int discount,
    required int total,
    required String customerName,
    required String customerPhone,
    required String address,
    required String deliverySlot,
    required String note,
  }) {
    final now = DateTime.now();
    final record = OrderRecord(
      id: '#${now.millisecondsSinceEpoch.toString().substring(6)}',
      date: nowLabel(),
      items: lines
          .map((l) => OrderItem(
                l.option.isEmpty
                    ? l.product.name
                    : '${l.product.name} (${l.option})',
                l.product.category,
                l.qty,
                l.unitPrice,
                unit: l.product.unit,
              ))
          .toList(),
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      discount: discount,
      total: total,
      customerName: customerName,
      customerPhone: customerPhone,
      address: address,
      deliverySlot: deliverySlot,
      note: note,
      step: 0,
    );
    setState(() => _orders.insert(0, record));
    widget.prefs.setString(
        'orders', jsonEncode(_orders.map((o) => o.toJson()).toList()));
    return record;
  }

  void clearOrders() {
    setState(() => _orders.clear());
    widget.prefs.remove('orders');
  }

  Future<String?> placeServerOrder({
    required String zoneId,
    required String slotId,
    required Map<String, dynamic> address,
    required List<Map<String, dynamic>> items,
    required String couponCode,
    required String note,
  }) async {
    if (!BasitBackend.isConfigured) return null;
    return BasitBackend.placeOrder(
      zoneId: zoneId,
      slotId: slotId,
      address: address,
      items: items,
      couponCode: couponCode,
      note: note,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ابو سته',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: _theme,
      home: Builder(builder: (context) {
        final dark = Theme.of(context).brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: dark ? espressoBg : creamBg,
            statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
            statusBarBrightness: dark ? Brightness.dark : Brightness.light,
            systemNavigationBarColor: dark ? espressoBg : creamBg,
            systemNavigationBarIconBrightness:
                dark ? Brightness.light : Brightness.dark,
            systemNavigationBarDividerColor:
                dark ? espressoSoft : const Color(0xFFEFE2D2),
            systemNavigationBarContrastEnforced: false,
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: _showSplash
                ? SplashScreen(
                    onDone: () {
                      if (mounted) setState(() => _showSplash = false);
                    },
                  )
                : !_signedIn
                    ? AuthScreen(
                        authError: _authError,
                        onGoogle: () async {
                          if (mounted) {
                            setState(() {
                              _authError = null;
                              _googleAuthPending = true;
                            });
                          }
                          try {
                            final launched =
                                await BasitBackend.signInWithGoogle();
                            if (!launched && mounted) {
                              setState(() => _googleAuthPending = false);
                            }
                            return launched;
                          } catch (_) {
                            if (mounted) {
                              setState(() => _googleAuthPending = false);
                            }
                            rethrow;
                          }
                        },
                        onManualAuth: ({
                          required email,
                          required password,
                          required name,
                          required signUp,
                        }) async {
                          final response = signUp
                              ? await BasitBackend.signUpWithEmail(
                                  email: email,
                                  password: password,
                                  name: name,
                                )
                              : await BasitBackend.signInWithEmail(
                                  email: email,
                                  password: password,
                                );
                          final user = response.user;
                          if (user == null || response.session == null) {
                            throw StateError('email_confirmation_required');
                          }
                          final metadata = user.userMetadata ?? const {};
                          return AuthResult(
                            method: 'email',
                            name: (metadata['full_name'] ??
                                    metadata['name'] ??
                                    name)
                                .toString(),
                            phone: user.phone ?? '',
                            email: user.email ?? email,
                          );
                        },
                        onAuthenticated: completeAuth,
                      )
                    : _needsProfileDetails
                        ? ProfileRequiredScreen(
                            key: const ValueKey('profile-required'),
                            initialName: _customerName,
                            initialPhone: _customerPhone,
                            initialAddress: _address,
                            onConfirm: _confirmProfileDetails,
                          )
                        : ShopHome(
                            catalog: _catalog,
                            theme: _theme,
                            authMethod: _authMethod,
                            customerName: _customerName,
                            customerPhone: _customerPhone,
                            customerEmail: _customerEmail,
                            customerPhotoPath: _customerPhotoPath,
                            onSavePersonalInfo: savePersonalInfo,
                            onSaveProfilePhoto: saveProfilePhoto,
                            address: _address,
                            selectedSlot: _selectedSlot,
                            lastSynced: _lastSynced,
                            syncing: _syncing,
                            favorites: _favorites,
                            orders: _orders,
                            announcements: _announcements,
                            unreadAnnouncements: _unreadAnnouncements,
                            onMarkAnnouncementsRead: markAnnouncementsRead,
                            onThemeChanged: setTheme,
                            onSaveDelivery: saveDelivery,
                            onToggleFavorite: toggleFavorite,
                            onCreateOrder: addOrder,
                            onPlaceServerOrder: placeServerOrder,
                            onClearOrders: clearOrders,
                            onSyncCatalog: () => _syncCatalog(silent: false),
                            onOpenAuth: reopenAuth,
                          ),
          ),
        );
      }),
    );
  }
}

class ShopHome extends StatefulWidget {
  final ShopCatalog catalog;
  final ThemeMode theme;
  final String authMethod;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final String customerPhotoPath;
  final Future<void> Function({
    required String name,
    required String contactPhone,
  }) onSavePersonalInfo;
  final Future<void> Function(String? path) onSaveProfilePhoto;
  final String address;
  final String selectedSlot;
  final String lastSynced;
  final bool syncing;
  final Set<String> favorites;
  final List<OrderRecord> orders;
  final List<Announcement> announcements;
  final int unreadAnnouncements;
  final Future<void> Function() onMarkAnnouncementsRead;
  final ValueChanged<ThemeMode> onThemeChanged;
  final Function({
    required String customerName,
    required String customerPhone,
    required String address,
    required String selectedSlot,
  }) onSaveDelivery;
  final ValueChanged<String> onToggleFavorite;
  final OrderRecord Function({
    required List<CartLine> lines,
    required int subtotal,
    required int deliveryFee,
    required int discount,
    required int total,
    required String customerName,
    required String customerPhone,
    required String address,
    required String deliverySlot,
    required String note,
  }) onCreateOrder;
  final Future<String?> Function({
    required String zoneId,
    required String slotId,
    required Map<String, dynamic> address,
    required List<Map<String, dynamic>> items,
    required String couponCode,
    required String note,
  }) onPlaceServerOrder;
  final VoidCallback onClearOrders;
  final Future<void> Function() onSyncCatalog;
  final VoidCallback onOpenAuth;

  const ShopHome({
    super.key,
    required this.catalog,
    required this.theme,
    required this.authMethod,
    required this.customerName,
    required this.customerPhone,
    required this.customerEmail,
    required this.customerPhotoPath,
    required this.onSavePersonalInfo,
    required this.onSaveProfilePhoto,
    required this.address,
    required this.selectedSlot,
    required this.lastSynced,
    required this.syncing,
    required this.favorites,
    required this.orders,
    required this.announcements,
    required this.unreadAnnouncements,
    required this.onMarkAnnouncementsRead,
    required this.onThemeChanged,
    required this.onSaveDelivery,
    required this.onToggleFavorite,
    required this.onCreateOrder,
    required this.onPlaceServerOrder,
    required this.onClearOrders,
    required this.onSyncCatalog,
    required this.onOpenAuth,
  });

  @override
  State<ShopHome> createState() => _ShopHomeState();
}

class _ShopHomeState extends State<ShopHome> {
  int _index = 0;
  final List<CartLine> _cart = [];
  final ValueNotifier<int> _cartRevision = ValueNotifier<int>(0);
  final ValueNotifier<String> _categoryFilter = ValueNotifier<String>('الكل');

  void _changed() => _cartRevision.value++;

  Map<String, int> get _cartQtyByName {
    final map = <String, int>{};
    for (final l in _cart) {
      map[l.product.name] = (map[l.product.name] ?? 0) + l.qty;
    }
    return map;
  }

  double get _cartWeightKg => _cart.fold<double>(0, (total, line) {
        final each = selectedProductWeightKg(line.product.unit, line.option);
        return total + (each == null ? 0 : each * line.qty);
      });

  void addToCart(Product p, {int qty = 1, String option = '', int? unitPrice}) {
    final key = option.isEmpty ? p.name : '${p.name} ($option)';
    final existingIndex = _cart.indexWhere((line) => line.key == key);
    final existingQty = existingIndex < 0 ? 0 : _cart[existingIndex].qty;
    final eachWeight = selectedProductWeightKg(p.unit, option);
    final otherWeight = _cart.fold<double>(0, (total, line) {
      if (line.key == key) return total;
      final each = selectedProductWeightKg(line.product.unit, line.option);
      return total + (each == null ? 0 : each * line.qty);
    });
    final maxLineQty = eachWeight == null
        ? maxOrderUnits
        : ((maxOrderWeightKg - otherWeight) / eachWeight)
            .floor()
            .clamp(0, maxOrderUnits * 4)
            .toInt();
    final acceptedQty =
        qty.clamp(0, (maxLineQty - existingQty).clamp(0, maxLineQty)).toInt();
    if (acceptedQty == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('وصلت السلة للحد الأقصى: ٣٠٬٠٠٠ كجم')),
      );
      return;
    }
    setState(() {
      if (existingIndex >= 0) {
        _cart[existingIndex].qty += acceptedQty;
      } else {
        _cart.add(
            CartLine(p, acceptedQty, option: option, unitPrice: unitPrice));
      }
    });
    _changed();
    if (acceptedQty < qty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('تم ضبط الكمية عند الحد الأقصى المسموح به')),
      );
    }
  }

  void changeProductQty(Product p, int delta) {
    setState(() {
      final i = _cart.lastIndexWhere((l) => l.product.name == p.name);
      if (i < 0) return;
      _cart[i].qty += delta;
      if (_cart[i].qty <= 0) _cart.removeAt(i);
    });
    _changed();
  }

  void changeCartLineQty(CartLine line, int delta) {
    final index = _cart.indexOf(line);
    if (index < 0) return;
    final eachWeight = selectedProductWeightKg(line.product.unit, line.option);
    final otherWeight = _cart.fold<double>(0, (total, current) {
      if (identical(current, line)) return total;
      final each =
          selectedProductWeightKg(current.product.unit, current.option);
      return total + (each == null ? 0 : each * current.qty);
    });
    final maxLineQty = eachWeight == null
        ? maxOrderUnits
        : ((maxOrderWeightKg - otherWeight) / eachWeight)
            .floor()
            .clamp(0, maxOrderUnits * 4)
            .toInt();
    if (delta > 0 && line.qty + delta > maxLineQty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الحد الأقصى للطلب ٣٠٬٠٠٠ كجم')),
      );
      return;
    }
    setState(() {
      _cart[index].qty += delta;
      if (_cart[index].qty <= 0) _cart.removeAt(index);
    });
    _changed();
  }

  void clearCart() {
    setState(() => _cart.clear());
    _changed();
  }

  void openProduct(Product p) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductSheet(
          product: p,
          fullScreen: true,
          cartCount: _count,
          onCart: _openCart,
          isFavorite: widget.favorites.contains(p.name),
          remainingOrderWeightKg: (maxOrderWeightKg - _cartWeightKg)
              .clamp(0, maxOrderWeightKg)
              .toDouble(),
          onFavorite: () => widget.onToggleFavorite(p.name),
          onAdd: (prod, {int qty = 1, String option = '', int? unitPrice}) {
            addToCart(prod, qty: qty, option: option, unitPrice: unitPrice);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('أُضيف ${prod.name} إلى السلة')),
            );
          },
        ),
      ),
    );
  }

  void _openMenu() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: dark ? espressoBg : creamBg,
            statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
            statusBarBrightness: dark ? Brightness.dark : Brightness.light,
            systemNavigationBarColor: dark ? espressoBg : creamBg,
            systemNavigationBarIconBrightness:
                dark ? Brightness.light : Brightness.dark,
            systemNavigationBarContrastEnforced: false,
          ),
          child: Scaffold(
            backgroundColor: dark ? espressoBg : creamBg,
            body: Stack(
              children: [
                const Positioned.fill(child: MenuBackdrop()),
                Column(
                  children: [
                    ValueListenableBuilder<int>(
                      valueListenable: _cartRevision,
                      builder: (_, __, ___) => MenuHeader(
                      title: 'الميني',
                      cartCount: _count,
                      onBack: () => Navigator.of(context).pop(),
                      onCart: _openCart,
                      onFavorites: () => _categoryFilter.value = 'المفضلة',
                    ),
                  ),
                  Expanded(
                    child: ValueListenableBuilder<int>(
                      valueListenable: _cartRevision,
                      builder: (_, __, ___) => ProductsPage(
                        catalog: widget.catalog,
                        cartQtyByName: _cartQtyByName,
                        onAdd: (p) => addToCart(p),
                        onRemove: (p) => changeProductQty(p, -1),
                        onOpen: openProduct,
                        favorites: widget.favorites,
                        onToggleFavorite: widget.onToggleFavorite,
                        categoryFilter: _categoryFilter,
                        // Brand footer art (mockup): rooster + logo + red waves.
                        footer: Image.asset(
                          'assets/design/menu_footer.jpg',
                          width: double.infinity,
                          fit: BoxFit.cover,
                          alignment: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }

  void addOfferToCart(Offer o) {
    openProduct(Product(
      id: o.id,
      name: o.name,
      desc: o.desc,
      category: 'عروض',
      unit: 'باقة',
      price: o.price,
      image: o.image,
    ));
  }

  void reorder(OrderRecord order) {
    var added = 0;
    var unavailable = 0;
    for (final item in order.items) {
      final matches = widget.catalog.products
          .where((p) => p.available && item.name.startsWith(p.name))
          .toList()
        ..sort((a, b) => b.name.length.compareTo(a.name.length));
      Product? currentProduct = matches.isEmpty ? null : matches.first;
      var option = '';
      if (currentProduct != null) {
        final suffix = item.name.substring(currentProduct.name.length).trim();
        if (suffix.startsWith('(') && suffix.endsWith(')')) {
          option = suffix.substring(1, suffix.length - 1).trim();
        }
      } else {
        final offer = widget.catalog.offers.cast<Offer?>().firstWhere(
              (o) => o != null && item.name == o.name,
              orElse: () => null,
            );
        if (offer != null) {
          currentProduct = Product(
            id: offer.id,
            name: offer.name,
            desc: offer.desc,
            category: 'عروض',
            unit: 'باقة',
            price: offer.price,
            image: offer.image,
          );
        }
      }
      if (currentProduct == null) {
        unavailable++;
        continue;
      }
      addToCart(currentProduct,
          qty: item.qty.clamp(1, maxOrderUnits * 4).toInt(),
          option: option,
          unitPrice: productPriceForSelection(currentProduct, option));
      added++;
    }
    if (added == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('منتجات الطلب السابق لم تعد متاحة حالياً')),
      );
      return;
    }
    _openCart();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(unavailable == 0
            ? 'أُضيفت منتجات الطلب السابق إلى السلة بالأسعار الحالية'
            : 'أُضيفت المنتجات المتاحة؛ تم تخطي $unavailable غير متاح'),
      ),
    );
  }

  void _openDeliverySetup() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => DeliverySetupSheet(
          customerName: widget.customerName,
          customerPhone: widget.customerPhone,
          address: widget.address,
          selectedSlot: widget.selectedSlot,
          slots: widget.catalog.deliverySlots,
          onSave: widget.onSaveDelivery,
          lockPhone: widget.authMethod != 'guest' && widget.customerPhone.isNotEmpty,
          validatePhone: (BasitBackend.isConfigured &&
                  BasitBackend.client.auth.currentUser != null)
              ? (phone) => BasitBackend.contactPhoneAvailable(phone)
              : null,
        ),
      ),
    );
  }

  int get _count => _cart.fold(0, (s, l) => s + l.qty);
  int get _subtotal => _cart.fold(0, (s, l) => s + l.qty * l.unitPrice);

  void _openCart() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => ValueListenableBuilder<int>(
        valueListenable: _cartRevision,
        builder: (_, __, ___) => CartSheet(
          lines: List<CartLine>.from(_cart),
          subtotal: _subtotal,
          catalog: widget.catalog,
          customerName: widget.customerName,
          customerPhone: widget.customerPhone,
          address: widget.address,
          selectedSlot: widget.selectedSlot,
          lockPhone: widget.authMethod != 'guest' && widget.customerPhone.isNotEmpty,
          onQty: changeCartLineQty,
          onClear: clearCart,
          onSaveDelivery: widget.onSaveDelivery,
          onCreateOrder: widget.onCreateOrder,
          onPlaceServerOrder: widget.onPlaceServerOrder,
        ),
      ),
    );
  }

  Future<void> _openAnnouncements() async {
    await widget.onMarkAnnouncementsRead();
    if (!mounted) return;
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => _AnnouncementsPage(announcements: widget.announcements),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final qtyMap = _cartQtyByName;

    return Scaffold(
      backgroundColor: dark ? espressoBg : creamBg,
      body: Stack(
        children: [
          IndexedStack(
            index: _index,
            children: [
              HomePage(
                catalog: widget.catalog,
                address: widget.address,
                selectedSlot: widget.selectedSlot,
                userName: widget.customerName,
                cartQtyByName: qtyMap,
                favorites: widget.favorites,
                syncing: widget.syncing,
                onRefresh: widget.onSyncCatalog,
                onAdd: (p) => addToCart(p),
                onRemove: (p) => changeProductQty(p, -1),
                onOpen: openProduct,
                onToggleFavorite: widget.onToggleFavorite,
                onAddOffer: addOfferToCart,
                goMenu: (cat) {
                  _categoryFilter.value = cat;
                  _openMenu();
                },
                onOpenCategory: (cat) {
                  _categoryFilter.value = cat == 'الكل' ? 'الكل' : cat;
                  _openMenu();
                },
                onEditDelivery: _openDeliverySetup,
                theme: widget.theme,
                onThemeChanged: widget.onThemeChanged,
                onOpenCart: _openCart,
                onOpenNotifications: _openAnnouncements,
                cartCount: _count,
                unreadAnnouncements: widget.unreadAnnouncements,
              ),
              OffersPage(
                catalog: widget.catalog,
                onAddOffer: addOfferToCart,
                onRefresh: widget.onSyncCatalog,
                onBrowse: _openMenu,
                onBack: () => setState(() => _index = 0),
                theme: widget.theme,
                onThemeChanged: widget.onThemeChanged,
                onOpenCart: _openCart,
                onOpenNotifications: _openAnnouncements,
                cartCount: _count,
                unreadAnnouncements: widget.unreadAnnouncements,
              ),
              OrdersPage(
                onOpenHome: () => setState(() => _index = 0),
                orders: widget.orders,
                shopName: widget.catalog.appName,
                shopPhone: widget.catalog.phone,
                onReorder: reorder,
                onClear: widget.onClearOrders,
                onBrowse: _openMenu,
                catalog: widget.catalog,
                theme: widget.theme,
                onThemeChanged: widget.onThemeChanged,
                onOpenCart: _openCart,
                onOpenNotifications: _openAnnouncements,
                cartCount: _count,
                unreadAnnouncements: widget.unreadAnnouncements,
              ),
              SettingsPage(
                catalog: widget.catalog,
                theme: widget.theme,
                authMethod: widget.authMethod,
                customerName: widget.customerName,
                customerPhone: widget.customerPhone,
                customerEmail: widget.customerEmail,
                customerPhotoPath: widget.customerPhotoPath,
                address: widget.address,
                selectedSlot: widget.selectedSlot,
                lastSynced: widget.lastSynced,
                syncing: widget.syncing,
                orders: widget.orders,
                onThemeChanged: widget.onThemeChanged,
                onEditDelivery: _openDeliverySetup,
                onSavePersonalInfo: widget.onSavePersonalInfo,
                onSaveProfilePhoto: widget.onSaveProfilePhoto,
                onSyncCatalog: widget.onSyncCatalog,
                onOpenAuth: widget.onOpenAuth,
                onOpenNotifications: _openAnnouncements,
                unreadAnnouncements: widget.unreadAnnouncements,
                onOpenFavorites: () {
                  _categoryFilter.value = 'المفضلة';
                  _openMenu();
                },
                favoritesCount: widget.favorites.length,
                onOpenOrders: () => setState(() => _index = 2),
                onOpenOffers: () => setState(() => _index = 1),
                profileVerified: widget.customerPhone.isNotEmpty &&
                    widget.address.isNotEmpty,
              ),
            ],
          ),
          if (_cart.isNotEmpty)
            Positioned(
              left: 14,
              right: 14,
              bottom: 12,
              child: Material(
                color: cs.primary,
                elevation: 8,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  onTap: _openCart,
                  borderRadius: BorderRadius.circular(18),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 13),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$_count',
                            style: TextStyle(
                                color: cs.onPrimary,
                                fontWeight: FontWeight.w900,
                                fontSize: 13),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'عرض السلة وتأكيد الطلب',
                          style: TextStyle(
                              color: cs.onPrimary,
                              fontWeight: FontWeight.w900,
                              fontSize: 14),
                        ),
                        const Spacer(),
                        Text(
                          '$_subtotal ج.م',
                          style: TextStyle(
                              color: cs.onPrimary,
                              fontWeight: FontWeight.w900,
                              fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: BasitBottomNav(
        index: _index,
        onSelect: (i) => setState(() => _index = i),
        destinations: const [
          BasitNavDestination(
              Icons.home_outlined, Icons.home_rounded, 'الرئيسية'),
          BasitNavDestination(
              Icons.discount_outlined, Icons.discount_rounded, 'العروض'),
          BasitNavDestination(
              Icons.assignment_outlined, Icons.assignment_rounded, 'الطلبات'),
          BasitNavDestination(
              Icons.person_outline_rounded, Icons.person_rounded, 'حسابي'),
        ],
      ),
    );
  }
}

/* ------------------------------------------------------------------ */
/* Notifications & offers page (matches the design mockup exactly)      */
/* ------------------------------------------------------------------ */

class _AnnouncementsPage extends StatelessWidget {
  const _AnnouncementsPage({required this.announcements});

  final List<Announcement> announcements;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final empty = announcements.isEmpty;

    final pageBg = dark ? const Color(0xFF171010) : const Color(0xFFFDF1F1);
    final cardBg = dark ? const Color(0xFF241818) : const Color(0xFFFEFDFD);
    final wave1 = dark ? const Color(0xFF2A1717) : const Color(0xFFF9DCDD);
    final wave2 = dark ? const Color(0xFF3A1E1E) : const Color(0xFFF3BFC2);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: pageBg,
        body: Stack(
          children: [
            // soft pink wave at the bottom
            Align(
              alignment: Alignment.bottomCenter,
              child: IgnorePointer(
                child: SizedBox(
                  width: double.infinity,
                  height: 220,
                  child: CustomPaint(
                      painter: _PinkWavesPainter(wave1: wave1, wave2: wave2)),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // red curved header
                  ClipPath(
                    clipper: _CurvedHeaderClipper(),
                    child: Container(
                      color: brandRed,
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Colors.white.withValues(alpha: .85),
                                  width: 2),
                            ),
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                                  size: 20, color: Colors.white),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ),
                          const Expanded(
                            child: Text(
                              'الإشعارات والعروض',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const Icon(Icons.card_giftcard_rounded,
                              size: 30, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          color: cardBg,
                          width: double.infinity,
                          child: empty
                              ? _EmptyState(dark: dark)
                              : _AnnouncementsList(
                                  announcements: announcements,
                                  dark: dark,
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _announcementTimeLabel(String createdAt) {
  final parsed = DateTime.tryParse(createdAt)?.toLocal();
  if (parsed == null) return '';
  final diff = DateTime.now().difference(parsed);
  if (diff.inMinutes < 1) return 'الآن';
  if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
  if (diff.inHours < 24) {
    return diff.inHours == 1 ? 'منذ ساعة' : 'منذ ${diff.inHours} ساعات';
  }
  if (diff.inDays < 30) {
    return diff.inDays == 1 ? 'منذ يوم' : 'منذ ${diff.inDays} أيام';
  }
  final months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];
  return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
}

class _AnnouncementsList extends StatelessWidget {
  const _AnnouncementsList({required this.announcements, required this.dark});

  final List<Announcement> announcements;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final titleColor = dark ? const Color(0xFFF6EFE7) : const Color(0xFF2B2B33);
    final bodyColor = dark ? const Color(0xFFBBAFA4) : const Color(0xFF5A5A64);
    final divider = dark ? const Color(0xFF3A2A2A) : const Color(0xFFF6E4E4);

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
      itemCount: announcements.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final a = announcements[i];
        final time = _announcementTimeLabel(a.createdAt);
        return Material(
          color: dark ? const Color(0xFF2E2020) : const Color(0xFFFFF7F6),
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () async {
              final uri = Uri.tryParse(a.postUrl);
              if (uri != null) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: divider),
              ),
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [Color(0xFFE21B23), Color(0xFFB8080E)],
                      ),
                    ),
                    child: const Icon(Icons.campaign_rounded,
                        size: 24, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: titleColor,
                          ),
                        ),
                        if (a.body.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            a.body,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.5,
                              color: bodyColor,
                            ),
                          ),
                        ],
                        if (time.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(Icons.schedule_rounded,
                                  size: 13,
                                  color: bodyColor.withValues(alpha: .8)),
                              const SizedBox(width: 4),
                              Text(
                                time,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: bodyColor.withValues(alpha: .8),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (a.postUrl.isNotEmpty)
                    Icon(Icons.open_in_new_rounded,
                        size: 18, color: bodyColor.withValues(alpha: .7)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.dark});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    final titleColor = dark ? const Color(0xFFF6EFE7) : const Color(0xFF2B2B33);
    final bodyColor = dark ? const Color(0xFFBBAFA4) : const Color(0xFF5A5A64);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      child: Column(
        children: [
          const Spacer(flex: 2),
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset(
              'assets/design/empty-notifications.jpg',
              width: 260,
              fit: BoxFit.contain,
            ),
          ),
          const Spacer(flex: 1),
          Text(
            'لا توجد إشعارات حالياً',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'ستظهر الإشعارات والعروض الجديدة هنا عند توفرها.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              height: 1.6,
              color: bodyColor,
            ),
          ),
          const Spacer(flex: 3),
          SizedBox(
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(99),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFE21B23), Color(0xFFC40A12)],
                ),
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.card_giftcard_rounded,
                        size: 24, color: Colors.white),
                    SizedBox(width: 10),
                    Text(
                      'استمتع بعروض أبو ستّه',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
        ],
      ),
    );
  }
}

class _CurvedHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()..lineTo(0, size.height - 26);
    path.quadraticBezierTo(
        size.width * .25, size.height + 6, size.width * .5, size.height - 8);
    path.quadraticBezierTo(
        size.width * .75, size.height - 22, size.width, size.height - 30);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _PinkWavesPainter extends CustomPainter {
  const _PinkWavesPainter({required this.wave1, required this.wave2});

  final Color wave1;
  final Color wave2;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;

    void wave(double yTop, double yMid, double yEnd, Color color) {
      final paint = Paint()..color = color;
      final path = Path()
        ..moveTo(0, h)
        ..lineTo(0, yTop)
        ..quadraticBezierTo(w * .25, yMid, w * .5, yTop)
        ..quadraticBezierTo(w * .75, yEnd, w, yMid)
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(path, paint);
    }

    wave(h * .55, h * .95, h * .55, wave1);
    wave(h * .75, h * .45, h * .85, wave2);
  }

  @override
  bool shouldRepaint(covariant _PinkWavesPainter oldDelegate) =>
      oldDelegate.wave1 != wave1 || oldDelegate.wave2 != wave2;
}

/* ------------------------------------------------------------------ */
/* Splash screen (shown as-is on first open)                            */
/* ------------------------------------------------------------------ */

class SplashScreen extends StatefulWidget {
  final VoidCallback onDone;
  const SplashScreen({super.key, required this.onDone});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  VideoPlayerController? _video;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      final controller = VideoPlayerController.asset('assets/video/intro.mp4');
      await controller.initialize();
      if (!mounted) {
        controller.dispose();
        return;
      }
      controller.addListener(() {
        if (controller.value.position >= controller.value.duration &&
            !controller.value.isBuffering) {
          _finish();
        }
      });
      setState(() => _video = controller);
      await controller.play();
    } catch (_) {
      // video unavailable (e.g. tests) — skip straight to the app
      _finish();
    }
  }

  void _finish() {
    if (_done || !mounted) return;
    _done = true;
    widget.onDone();
  }

  @override
  void dispose() {
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final video = _video;
    final ready = video != null && video.value.isInitialized;
    return GestureDetector(
      onTap: _finish,
      behavior: HitTestBehavior.opaque,
      child: Container(
        color: Colors.black,
        alignment: Alignment.center,
        child: ready
            ? Stack(
                fit: StackFit.expand,
                children: [
                  // blurred blow-up of the video fills taller screens
                  ClipRect(
                    child: ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
                      child: Transform.scale(
                        scale: 1.25,
                        child: FittedBox(
                          fit: BoxFit.cover,
                          child: SizedBox(
                            width: video.value.size.width,
                            height: video.value.size.height,
                            child: VideoPlayer(video),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // the full, uncropped video on top
                  Center(
                    child: AspectRatio(
                      aspectRatio: video.value.aspectRatio,
                      child: VideoPlayer(video),
                    ),
                  ),
                ],
              )
            : const ColoredBox(color: Colors.black),
      ),
    );
  }
}
