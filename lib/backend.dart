import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class BasitBackend {
  static const _url = String.fromEnvironment('SUPABASE_URL');
  static const _anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const _branchId = String.fromEnvironment('BASIT_BRANCH_ID');

  /// Domain used to turn a phone number into an email-style account, so that
  /// customers can sign in with their number + a password even when SMS
  /// delivery is not set up on the backend.
  static const _phoneAccountDomain = 'phone.abusitta.app';

  static bool get isConfigured =>
      _url.startsWith('https://') &&
      _anonKey.isNotEmpty &&
      _branchId.isNotEmpty;

  static Future<void> initialize() async {
    if (!isConfigured) return;
    await Supabase.initialize(
      url: _url,
      anonKey: _anonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
  }

  static SupabaseClient get client => Supabase.instance.client;

  static String get branchId => _branchId;

  static bool get hasSession => client.auth.currentUser != null;

  /// Legacy account format retained only so old password-based phone sessions
  /// can be identified and signed out. New phone authentication uses SMS OTP.
  static String phoneEmail(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    return 'p$digits@$_phoneAccountDomain';
  }

  static bool isLegacyPhonePasswordUser(User? user) =>
      user?.email?.endsWith('@$_phoneAccountDomain') ?? false;

  static Future<Map<String, dynamic>> loadCatalog() async {
    if (!isConfigured) throw StateError('backend_not_configured');
    final result = await client
        .rpc('get_public_catalog', params: {'p_branch_id': _branchId});
    if (result is Map<String, dynamic>) return result;
    if (result is Map) return Map<String, dynamic>.from(result);
    throw StateError('invalid_catalog_response');
  }

  // ---------------------------------------------------------------- phone OTP
  static Future<void> sendPhoneOtp(String phone) async {
    if (!isConfigured) throw StateError('backend_not_configured');
    await client.auth.signInWithOtp(phone: phone);
  }

  static Future<AuthResponse> verifyPhoneOtp({
    required String phone,
    required String code,
  }) async {
    if (!isConfigured) throw StateError('backend_not_configured');
    final response = await client.auth.verifyOTP(
      phone: phone,
      token: code,
      type: OtpType.sms,
    );
    if (response.session == null || response.user == null) {
      throw StateError('phone_not_verified');
    }
    return response;
  }

  // -------------------------------------------------------------- email auth
  static Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (!isConfigured) throw StateError('backend_not_configured');
    return client.auth.signInWithPassword(email: email, password: password);
  }

  static Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    if (!isConfigured) throw StateError('backend_not_configured');
    return client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': name},
    );
  }

  static Future<void> resetPassword(String email) async {
    if (!isConfigured) throw StateError('backend_not_configured');
    await client.auth.resetPasswordForEmail(email);
  }

  // ------------------------------------------------------------------ Google
  /// Whether the backend has a Google client configured. Until it does, the
  /// provider answers 400 and the browser ends on an error page, so the app
  /// checks first and says what to do instead.
  static Future<Map<String, dynamic>> _authSettings() async {
    if (!isConfigured) return const {};
    try {
      final response = await http.get(
        Uri.parse('$_url/auth/v1/settings'),
        headers: {'apikey': _anonKey},
      ).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return const {};
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic>) return body;
      if (body is Map) return Map<String, dynamic>.from(body);
      return const {};
    } catch (_) {
      return const {};
    }
  }

  static Future<bool> googleSignInEnabled() async {
    final external = (await _authSettings())['external'];
    if (external is! Map) return false;
    return external['google'] == true;
  }

  /// True once an SMS provider is set up on the backend; until then a code
  /// can never arrive, so the app says so instead of waiting for one.
  static Future<bool> phoneOtpEnabled() async {
    final settings = await _authSettings();
    if (settings.isEmpty) return false;

    final smsProvider = settings['sms_provider'];
    if (smsProvider is String && smsProvider.trim().isNotEmpty) return true;

    final external = settings['external'];
    if (external is Map && external['phone'] == true) return true;

    final phoneEnabled = settings['phone_enabled'];
    if (phoneEnabled == true) return true;

    return settings['phone_autoconfirm'] == true &&
        settings['sms_provider'] is String &&
        (settings['sms_provider'] as String).isNotEmpty;
  }

  static Future<bool> signInWithGoogle() async {
    if (!isConfigured) throw StateError('backend_not_configured');
    return client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'io.supabase.basit://login-callback/',
    );
  }

  static Future<void> updateProfile({String? name, String? phone}) async {
    if (!isConfigured || client.auth.currentUser == null) return;
    await client.auth.updateUser(
      UserAttributes(
        data: {
          if (name != null && name.isNotEmpty) 'full_name': name,
          if (phone != null && phone.isNotEmpty) 'phone': phone,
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
      'place_order',
      params: {
        'p_branch_id': _branchId,
        'p_delivery_zone_id': zoneId,
        'p_delivery_slot_id': slotId,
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

  static Future<void> markNotificationRead(String id) async {
    if (!isConfigured) return;
    await client.from('customer_notifications').update(
        {'read_at': DateTime.now().toUtc().toIso8601String()}).eq('id', id);
  }

  static Future<void> signOut() async {
    if (!isConfigured) return;
    await client.auth.signOut();
  }
}
