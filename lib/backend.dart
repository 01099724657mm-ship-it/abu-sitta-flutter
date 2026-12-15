import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

/// Thrown when a customer tries to save a phone number that is already
/// registered on a different account. Each account can hold exactly one
/// phone number, and the same number cannot be reused by another account.
class PhoneTakenError implements Exception {
  const PhoneTakenError();

  @override
  String toString() =>
      'رقم الموبايل ده مسجل بالفعل على حساب تاني. كل حساب لازم يكون له رقم موبايل مختلف.';
}

class BasitBackend {
  static const _url = String.fromEnvironment('SUPABASE_URL');
  static const _anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const _branchId = String.fromEnvironment('BASIT_BRANCH_ID');

  static bool get isConfigured =>
      _url.startsWith('https://') &&
      _anonKey.isNotEmpty &&
      _branchId.isNotEmpty;

  static Future<void> initialize() async {
    if (!isConfigured) return;
    await Supabase.initialize(
      url: _url,
      anonKey: _anonKey,
      authOptions: FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
        detectSessionInUriPredicate: _isAbuSittaAuthCallback,
      ),
    );
  }

  static bool _isAbuSittaAuthCallback(Uri uri) =>
      uri.scheme == 'io.supabase.basit' && uri.host == 'login-callback';

  static SupabaseClient get client => Supabase.instance.client;

  static String get branchId => _branchId;

  static bool get hasSession {
    if (!isConfigured) return false;
    try {
      return client.auth.currentUser != null;
    } catch (_) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> loadCatalog() async {
    if (!isConfigured) throw StateError('backend_not_configured');
    final result = await client
        .rpc('get_public_catalog', params: {'p_branch_id': _branchId});
    if (result is Map<String, dynamic>) return result;
    if (result is Map) return Map<String, dynamic>.from(result);
    throw StateError('invalid_catalog_response');
  }

  // ------------------------------------------------------------------ Google
  static Future<bool> signInWithGoogle() async {
    if (!isConfigured) throw StateError('backend_not_configured');
    return client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'io.supabase.basit://login-callback/',
    );
  }

  // ------------------------------------------------------------------ Phone
  static Future<void> sendPhoneOtp({
    required String phone,
    OtpChannel channel = OtpChannel.sms,
  }) async {
    if (!isConfigured) throw StateError('backend_not_configured');
    await client.auth.signInWithOtp(
      phone: phone,
      channel: channel,
      shouldCreateUser: true,
    );
  }

  static Future<AuthResponse> verifyPhoneOtp({
    required String phone,
    required String token,
  }) async {
    if (!isConfigured) throw StateError('backend_not_configured');
    return client.auth.verifyOTP(
      phone: phone,
      token: token,
      type: OtpType.sms,
    );
  }

  static Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (!isConfigured) throw StateError('backend_not_configured');
    return client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  static Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    if (!isConfigured) throw StateError('backend_not_configured');
    return client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {'full_name': name.trim()},
    );
  }

  static Future<void> updateProfile({
    String? name,
    String? contactPhone,
    String? address,
    double? latitude,
    double? longitude,
  }) async {
    if (!isConfigured || client.auth.currentUser == null) return;
    await client.auth.updateUser(
      UserAttributes(
        data: {
          if (name != null && name.isNotEmpty) 'full_name': name,
          if (contactPhone != null) 'contact_phone': contactPhone,
          if (address != null && address.isNotEmpty)
            'delivery_address': address,
          if (latitude != null) 'address_lat': latitude,
          if (longitude != null) 'address_lng': longitude,
        },
      ),
    );
  }

  // ------------------------------------------------------------------ orders
  static Future<String> placeOrder({
    required String zoneId,
    required String slotId,
    required Map<String, dynamic> address,
    required List<Map<String, dynamic>> items,
    String couponCode = '',
    required String note,
  }) async {
    if (!isConfigured) throw StateError('backend_not_configured');
    if (client.auth.currentUser == null) {
      throw const AuthException('authentication_required');
    }
    final result = await client.rpc(
      'place_order_v2',
      params: {
        'p_branch_id': _branchId,
        'p_delivery_zone_id': zoneId.isEmpty ? null : zoneId,
        'p_delivery_slot_id': slotId.isEmpty ? null : slotId,
        'p_address': address,
        'p_payment_method': 'cash_on_delivery',
        'p_note': note,
        'p_items': items,
        'p_coupon_code': couponCode,
        'p_client_request_id': const Uuid().v4(),
      },
    );
    return result.toString();
  }

  // ------------------------------------------------------------------ catalog
  /// Reads the live catalog tables the admin app maintains for this branch.
  /// Returns null when the backend is not configured or the read fails, so
  /// callers can fall back to the GitHub catalog file untouched.
  static Future<Map<String, dynamic>?> serverCatalogRows() async {
    if (!isConfigured) return null;
    try {
      final productRows = await client
          .from('products')
          .select('*, categories(name)')
          .eq('branch_id', _branchId);
      final offerRows = await client
          .from('store_offers')
          .select()
          .eq('branch_id', _branchId)
          .eq('is_active', true);
      final announcementRows = await client
          .from('announcements')
          .select()
          .eq('branch_id', _branchId)
          .order('published_at', ascending: false)
          .limit(20);
      final categoryRows = await client
          .from('categories')
          .select('name')
          .eq('branch_id', _branchId)
          .eq('is_active', true);
      return {
        'products': productRows as List<dynamic>,
        'offers': offerRows as List<dynamic>,
        'announcements': announcementRows as List<dynamic>,
        'categories': categoryRows as List<dynamic>,
      };
    } catch (_) {
      return null;
    }
  }

  /// Coupons and delivery configuration for the checkout (zones, slot
  /// options, fees, opening hours). Read straight from the tables the admin
  /// app writes so every save reaches customers within one refresh, with the
  /// public catalog RPC as a fallback for older deployments.
  static Future<Map<String, dynamic>> storeExtras() async {
    final empty = <String, dynamic>{
      'coupons': const <dynamic>[],
      'deliveryZones': const <dynamic>[],
      'deliveryOptions': const <dynamic>[],
      'deliverySlots': const <dynamic>[],
      'deliveryTime': null,
      'deliveryFee': null,
      'freeDeliveryAbove': null,
    };
    if (!isConfigured) return empty;

    List<dynamic> coupons = const [];
    List<dynamic> zones = const [];
    List<dynamic> options = const [];
    num? deliveryFee;
    num? freeDeliveryAbove;
    String? deliveryTime;
    var direct = false;

    try {
      final couponRows = await client
          .from('coupons')
          .select('code, discount_percent, minimum_subtotal, is_active')
          .eq('branch_id', _branchId)
          .eq('is_active', true);
      coupons = (couponRows as List<dynamic>)
          .map((row) => {
                'code': (row as Map)['code'],
                'discountPercent': row['discount_percent'],
                'minimumSubtotal': row['minimum_subtotal'],
                'label': row['code'],
              })
          .toList(growable: false);

      final zoneRows = await client
          .from('delivery_zones')
          .select('id, name, delivery_fee, minimum_order')
          .eq('branch_id', _branchId)
          .eq('is_active', true);
      zones = (zoneRows as List<dynamic>)
          .map((row) => {
                'id': (row as Map)['id'],
                'name': row['name'],
                'fee': row['delivery_fee'],
                'minimumOrder': row['minimum_order'],
              })
          .toList(growable: false);

      final now = DateTime.now().toUtc().toIso8601String();
      final slotRows = await client
          .from('delivery_slots')
          .select('id, zone_id, starts_at, ends_at')
          .eq('branch_id', _branchId)
          .eq('is_active', true)
          .gt('ends_at', now)
          .order('starts_at', ascending: true)
          .limit(30);
      options = (slotRows as List<dynamic>)
          .map((row) {
            final map = Map<String, dynamic>.from(row as Map);
            final id = (map['id'] ?? '').toString();
            final zoneId = (map['zone_id'] ?? '').toString();
            final label = slotLabel(map['starts_at'], map['ends_at']);
            if (id.isEmpty || label.isEmpty) return null;
            return <String, dynamic>{
              'id': id,
              'zoneId': zoneId,
              'label': label,
            };
          })
          .whereType<Map<String, dynamic>>()
          .toList(growable: false);

      try {
        final settings = await client
            .from('store_settings')
            .select(
                'delivery_fee, free_delivery_above, delivery_time, delivery_slots')
            .eq('branch_id', _branchId)
            .maybeSingle();
        if (settings != null) {
          final row = settings as Map;
          deliveryFee = row['delivery_fee'] as num?;
          freeDeliveryAbove = row['free_delivery_above'] as num?;
          deliveryTime = row['delivery_time']?.toString();
          final savedSlots = row['delivery_slots'];
          if (savedSlots is List && savedSlots.isNotEmpty) {
            options = [
              ...options,
              for (final slot in savedSlots)
                if (slot.toString().trim().isNotEmpty)
                  <String, dynamic>{
                    'id': '',
                    'zoneId': zones.isNotEmpty
                        ? ((zones.first as Map)['id'] ?? '').toString()
                        : '',
                    'label': slot.toString().trim(),
                  },
            ];
          }
        }
      } catch (_) {
        // Older projects may not have the delivery columns yet.
      }

      if (deliveryFee == null && zones.isNotEmpty) {
        deliveryFee = (zones.first as Map)['fee'] as num?;
      }
      direct = true;
    } catch (_) {
      direct = false;
    }

    if (!direct) {
      try {
        final rpc = await client.rpc(
          'get_public_catalog',
          params: {'p_branch_id': _branchId},
        );
        if (rpc is Map) {
          final live = Map<String, dynamic>.from(rpc);
          return {
            'coupons': live['coupons'] as List<dynamic>? ?? const [],
            'deliveryZones':
                live['deliveryZones'] as List<dynamic>? ?? const [],
            'deliveryOptions':
                live['deliveryOptions'] as List<dynamic>? ?? const [],
            'deliverySlots':
                live['deliverySlots'] as List<dynamic>? ?? const [],
            'deliveryTime': live['deliveryTime'],
            'deliveryFee': live['deliveryFee'],
            'freeDeliveryAbove': live['freeDeliveryAbove'],
          };
        }
      } catch (_) {}
      return empty;
    }

    return {
      'coupons': coupons,
      'deliveryZones': zones,
      'deliveryOptions': options,
      'deliverySlots': const <dynamic>[],
      'deliveryTime': deliveryTime,
      'deliveryFee': deliveryFee,
      'freeDeliveryAbove': freeDeliveryAbove,
    };
  }

  /// Human label for a delivery window, e.g. "اليوم ٢:٠٠ م - ٤:٠٠ م".
  static String slotLabel(Object? startsAt, Object? endsAt) {
    final start = DateTime.tryParse((startsAt ?? '').toString())?.toLocal();
    if (start == null) return '';
    final end = DateTime.tryParse((endsAt ?? '').toString())?.toLocal();
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));
    final day = (start.year == now.year &&
            start.month == now.month &&
            start.day == now.day)
        ? 'اليوم'
        : (start.year == tomorrow.year &&
                start.month == tomorrow.month &&
                start.day == tomorrow.day)
            ? 'غداً'
            : '${start.day}/${start.month}';
    String clock(DateTime d) {
      final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
      final minute = d.minute.toString().padLeft(2, '0');
      return '$hour:$minute ${d.hour < 12 ? 'ص' : 'م'}';
    }

    return end == null ? '$day ${clock(start)}' : '$day ${clock(start)} - ${clock(end)}';
  }

  /// The signed-in customer's server orders, newest first, with their items.
  static Future<List<Map<String, dynamic>>> myOrders() async {
    if (!isConfigured) return const [];
    final user = client.auth.currentUser;
    if (user == null) return const [];
    final result = await client.rpc('my_orders');
    return (result as List<dynamic>)
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList(growable: false);
  }

  /// Cancels the signed-in customer's own order. The server policy
  /// (set_order_status) only allows this while the order is still 'received'.
  static Future<void> cancelMyOrder(String orderId) async {
    if (!isConfigured) throw StateError('backend_not_configured');
    final user = client.auth.currentUser;
    if (user == null) throw const AuthException('authentication_required');
    await client.rpc(
      'set_order_status',
      params: {
        'p_order_id': orderId,
        'p_new_status': 'cancelled',
        'p_note': '',
      },
    );
  }

  /// Rates the delivery driver of a delivered order (1..5 stars).
  /// Returns the driver's updated average and rating count.
  static Future<Map<String, dynamic>> rateDriver(
      String orderId, int rating) async {
    if (!isConfigured) throw StateError('backend_not_configured');
    final user = client.auth.currentUser;
    if (user == null) throw const AuthException('authentication_required');
    final result = await client.rpc(
      'rate_driver',
      params: {'p_order_id': orderId, 'p_rating': rating},
    );
    return Map<String, dynamic>.from(result as Map);
  }

  static Future<List<Map<String, dynamic>>> notifications() async {
    if (!isConfigured) return const [];
    final user = client.auth.currentUser;
    if (user == null) return const [];
    final result = await client
        .from('customer_notifications')
        .select()
        .eq('customer_id', user.id)
        .isFilter('read_at', null)
        .order('created_at', ascending: false);
    return result
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList(growable: false);
  }

  // ------------------------------------------------------------------ support
  /// Uploads a picked chat photo to the public support-images bucket and
  /// returns its public URL so the admin app can display it.
  static Future<String> uploadSupportImage(String localPath) async {
    if (!isConfigured) throw StateError('backend_not_configured');
    final user = client.auth.currentUser;
    if (user == null) throw const AuthException('authentication_required');
    final bytes = await File(localPath).readAsBytes();
    final ext = localPath.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
    final path =
        'chat/${user.id}/${DateTime.now().millisecondsSinceEpoch}.$ext';
    await client.storage.from('support-images').uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            upsert: false,
          ),
        );
    return client.storage.from('support-images').getPublicUrl(path);
  }

  static Future<void> sendSupportMessage({
    required String body,
    String? imagePath,
  }) async {
    if (!isConfigured) throw StateError('backend_not_configured');
    final user = client.auth.currentUser;
    if (user == null) throw const AuthException('authentication_required');
    final meta = user.userMetadata ?? const {};
    await client.from('chat_messages').insert({
      'branch_id': _branchId,
      'customer_id': user.id,
      'customer_name': (meta['full_name'] ?? meta['name'] ?? '').toString(),
      'customer_phone': (meta['contact_phone'] ?? user.phone ?? '').toString(),
      'sender': 'customer',
      'body': body,
      if (imagePath != null && imagePath.isNotEmpty) 'image_path': imagePath,
    });
  }

  /// Full conversation history with the support team, oldest first.
  static Future<List<Map<String, dynamic>>> chatHistory() async {
    if (!isConfigured) return const [];
    final user = client.auth.currentUser;
    if (user == null) return const [];
    final result = await client
        .from('chat_messages')
        .select()
        .eq('customer_id', user.id)
        .order('created_at', ascending: true)
        .limit(200);
    return result
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList(growable: false);
  }

  /// Customer-driver conversation for one order, oldest first.
  static Future<List<Map<String, dynamic>>> driverChat(String orderId) async {
    if (!isConfigured) return const [];
    final user = client.auth.currentUser;
    if (user == null) return const [];
    final result = await client
        .from('order_chat_messages')
        .select('id, sender, body, image_url, created_at')
        .eq('order_id', orderId)
        .order('created_at', ascending: true)
        .limit(200)
        .timeout(const Duration(seconds: 15));
    return result
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList(growable: false);
  }

  /// Sends one message to the driver (text and/or a photo URL).
  static Future<void> sendDriverChat(
    String orderId,
    String body, {
    String? imageUrl,
  }) async {
    await client.from('order_chat_messages').insert({
      'order_id': orderId,
      'sender': 'customer',
      'body': body,
      if (imageUrl != null) 'image_url': imageUrl,
    }).timeout(const Duration(seconds: 15));
  }

  /// Uploads a chat photo and returns its public URL.
  static Future<String> uploadChatImage(String filePath) async {
    final file = File(filePath);
    final ext = filePath.contains('.')
        ? filePath.split('.').last.toLowerCase()
        : 'jpg';
    final name =
        'chat/${client.auth.currentUser!.id}-${DateTime.now().millisecondsSinceEpoch}.$ext';
    await client.storage
        .from('support-images')
        .uploadBinary(
          name,
          await file.readAsBytes(),
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            upsert: false,
          ),
        )
        .timeout(const Duration(seconds: 30));
    return client.storage.from('support-images').getPublicUrl(name);
  }

  static Future<void> markNotificationRead(String id) async {
    if (!isConfigured) return;
    await client.from('customer_notifications').update(
        {'read_at': DateTime.now().toUtc().toIso8601String()}).eq('id', id);
  }

  // ------------------------------------------------------------------- jobs
  static Future<void> submitJobApplication({
    required String name,
    required String phone,
    required String age,
    required String details,
  }) async {
    if (!isConfigured) throw StateError('backend_not_configured');
    final user = client.auth.currentUser;
    if (user == null) throw const AuthException('authentication_required');
    await client.from('job_applications').insert({
      'branch_id': _branchId,
      'name': name,
      'phone': phone,
      'age': age,
      'details': details,
    });
  }

  static Future<void> signOut() async {
    if (!isConfigured) return;
    await client.auth.signOut();
  }

  // ------------------------------------------------------- phone uniqueness

  /// Returns false when [phone] is already registered on a different
  /// customer account. Returns true whenever the check cannot run (backend
  /// not configured, guest session, RPC not deployed yet, or network
  /// failure) so the caller can fall back to saving and let the server
  /// trigger be the backstop.
  static Future<bool> contactPhoneAvailable(String phone) async {
    final trimmed = phone.trim();
    if (!isConfigured || trimmed.isEmpty || client.auth.currentUser == null) {
      return true;
    }
    try {
      final result = await client.rpc(
        'contact_phone_available',
        params: {'p_phone': trimmed},
      );
      return result != false;
    } catch (_) {
      return true;
    }
  }

  /// Guards [save] against a phone number claimed by another account:
  /// runs the server-side availability check first and maps the server
  /// rejection (unique index / trigger) to [PhoneTakenError].
  static Future<void> guardContactPhone(
    String phone,
    Future<void> Function() save,
  ) async {
    if (!(await contactPhoneAvailable(phone))) {
      throw const PhoneTakenError();
    }
    try {
      await save();
    } catch (error) {
      final text = error.toString().toLowerCase();
      if (text.contains('phone_already_in_use') ||
          text.contains('profiles_phone_unique')) {
        throw const PhoneTakenError();
      }
      rethrow;
    }
  }
}
