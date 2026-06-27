import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _baseUrl = 'https://web-production-6723d.up.railway.app/api';
const String _tokenKey = 'auth_token';

// ═══════════════════════════════════════════════════════════
// API SERVICE  (singleton)
// ═══════════════════════════════════════════════════════════
class ApiService {
  static final ApiService _i = ApiService._();
  factory ApiService() => _i;
  ApiService._();

  String? _token;

  // ── Token persistence ─────────────────────────────────────
  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
  }

  Future<void> _saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> logout() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  bool get isLoggedIn => _token != null;

  // ── HTTP helpers ──────────────────────────────────────────
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  Future<Map<String, dynamic>> _post(String path, Map body) async {
    try {
      final res = await http.post(Uri.parse('$_baseUrl$path'),
          headers: _headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 15));
      return _parse(res);
    } catch (e) {
      return {'success': false, 'error': 'Network error: $e'};
    }
  }

  Future<Map<String, dynamic>> _get(String path) async {
    try {
      final res = await http.get(Uri.parse('$_baseUrl$path'), headers: _headers)
          .timeout(const Duration(seconds: 15));
      return _parse(res);
    } catch (e) {
      return {'success': false, 'error': 'Network error: $e'};
    }
  }

  Future<Map<String, dynamic>> _put(String path, Map body) async {
    try {
      final res = await http.put(Uri.parse('$_baseUrl$path'),
          headers: _headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 15));
      return _parse(res);
    } catch (e) {
      return {'success': false, 'error': 'Network error: $e'};
    }
  }

  Future<Map<String, dynamic>> _delete(String path) async {
    try {
      final res = await http.delete(Uri.parse('$_baseUrl$path'), headers: _headers)
          .timeout(const Duration(seconds: 15));
      return _parse(res);
    } catch (e) {
      return {'success': false, 'error': 'Network error: $e'};
    }
  }

  Map<String, dynamic> _parse(http.Response res) {
    try {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (kDebugMode) debugPrint('[API] ${res.statusCode} → $data');
      return data;
    } catch (_) {
      final preview = res.body.length > 120 ? res.body.substring(0, 120) : res.body;
      if (kDebugMode) debugPrint('[API ERR] ${res.statusCode} → ${res.body}');
            return {'success': false, 'error': 'HTTP ${res.statusCode}: $preview'};
    }
  }

  // ══════════════════════════════════════════════════════════
  // AUTH
  // ══════════════════════════════════════════════════════════

  Future<Map<String, dynamic>> register({
    required String name, required String username,
    required String email, required String phone,
    required String password, String dob = '',
  }) async {
    final res = await _post('/auth/register', {
      'name': name, 'username': username, 'email': email,
      'phone': phone, 'password': password, 'dob': dob,
    });
    if (res['success'] == true) await _saveToken(res['token']);
    return res;
  }

  Future<Map<String, dynamic>> login({
    required String emailOrUsername,
    required String password,
  }) async {
    final res = await _post('/auth/login', {
      'email': emailOrUsername, 'password': password,
    });
    if (res['success'] == true) await _saveToken(res['token']);
    return res;
  }

  Future<Map<String, dynamic>> getMe() => _get('/auth/me');

  Future<Map<String, dynamic>> sendOtp(String emailOrUsername) =>
      _post('/auth/send-otp', {'email_or_username': emailOrUsername});

  Future<Map<String, dynamic>> verifyOtp({
    required String emailOrUsername, required String otp}) async {
    final res = await _post('/auth/verify-otp',
        {'email_or_username': emailOrUsername, 'otp': otp});
    if (res['success'] == true) await _saveToken(res['reset_token']);
    return res;
  }

  Future<Map<String, dynamic>> resetPassword(String newPassword) =>
      _post('/auth/reset-password', {'new_password': newPassword});

  // ══════════════════════════════════════════════════════════
  // PROFILE
  // ══════════════════════════════════════════════════════════
  Future<Map<String, dynamic>> getProfile() => _get('/profile');
  Future<Map<String, dynamic>> updateProfile({
    String? name, String? username, String? phone, String? dob}) =>
      _put('/profile', {
        if (name != null) 'name': name, if (username != null) 'username': username,
        if (phone != null) 'phone': phone, if (dob != null) 'dob': dob,
      });
  Future<Map<String, dynamic>> changePassword({
    required String currentPassword, required String newPassword}) =>
      _put('/profile/change-password', {
        'current_password': currentPassword, 'new_password': newPassword});
  Future<Map<String, dynamic>> saveCard({
    required String holder, required String last4,
    required String expiry, required String type}) =>
      _put('/profile/payment-methods', {
        'method': 'Visa / Mastercard',
        'holder': holder, 'last4': last4, 'expiry': expiry, 'type': type});
  Future<Map<String, dynamic>> savePhonePayment({
    required String method, required String number}) =>
      _put('/profile/payment-methods', {'method': method, 'number': number});
  Future<Map<String, dynamic>> deleteAccount() => _delete('/profile');

  // ══════════════════════════════════════════════════════════
  // SPOTS
  // ══════════════════════════════════════════════════════════
  Future<Map<String, dynamic>> getSpots() => _get('/spots');
  Future<Map<String, dynamic>> getSpot(String id) => _get('/spots/$id');

  // ══════════════════════════════════════════════════════════
  // RESERVATIONS
  // ══════════════════════════════════════════════════════════
  Future<Map<String, dynamic>> createReservation({
    required String spotId, required int slots,
    required String paymentMethod, String vehicleType = 'Car',
    DateTime? startTime}) =>
      _post('/reservations', {
        'spot_id': spotId, 'slots': slots,
        'payment_method': paymentMethod, 'vehicle_type': vehicleType,
        if (startTime != null) 'start_time': startTime.toIso8601String(),
      });
  Future<Map<String, dynamic>> getActiveReservation() =>
      _get('/reservations/active');
  Future<Map<String, dynamic>> getReservationHistory() =>
      _get('/reservations/history');
  Future<Map<String, dynamic>> extendReservation({
    required int reservationId, required int blocks,
    required String paymentMethod}) =>
      _post('/reservations/$reservationId/extend',
          {'blocks': blocks, 'payment_method': paymentMethod});
  Future<Map<String, dynamic>> endReservation(int reservationId) =>
      _post('/reservations/$reservationId/end', {});

  // ══════════════════════════════════════════════════════════
  // WALLET
  // ══════════════════════════════════════════════════════════
  Future<Map<String, dynamic>> getWallet() => _get('/wallet');
  Future<Map<String, dynamic>> topUp({
    required double amount, required String paymentMethod}) =>
      _post('/wallet/topup',
          {'amount': amount, 'payment_method': paymentMethod});
  Future<Map<String, dynamic>> transfer({
    required String toUsernameOrPhone, required double amount}) =>
      _post('/wallet/transfer', {'to': toUsernameOrPhone, 'amount': amount});
  Future<Map<String, dynamic>> getWalletHistory() => _get('/wallet/history');
  Future<Map<String, dynamic>> searchUser(String q) => _get('/wallet/search-user?q=${Uri.encodeComponent(q)}');
  Future<Map<String, dynamic>> requestMoney({
    required String to, required double amount, String note = '',
  }) => _post('/wallet/request', {'to': to, 'amount': amount, 'note': note});

  // ══════════════════════════════════════════════════════════
  // SUBLET
  // ══════════════════════════════════════════════════════════
  Future<Map<String, dynamic>> createSubletOffer(int slots) =>
      _post('/sublet/offer', {'slots': slots});
  Future<Map<String, dynamic>> getAvailableSublets() =>
      _get('/sublet/available');
  Future<Map<String, dynamic>> acceptSubletOffer({
    required int offerId, required String paymentMethod}) =>
      _post('/sublet/$offerId/accept', {'payment_method': paymentMethod});
  Future<Map<String, dynamic>> cancelSubletOffer(int offerId) =>
      _delete('/sublet/$offerId');
  Future<Map<String, dynamic>> getMySubletOffers() =>
      _get('/sublet/my-offers');

  // ══════════════════════════════════════════════════════════
  // REPORTS
  // ══════════════════════════════════════════════════════════
  Future<Map<String, dynamic>> submitReport({
    required String category, required String description, String? spotId}) =>
      _post('/reports', {
        'category': category, 'description': description,
        if (spotId != null) 'spot_id': spotId});
  Future<Map<String, dynamic>> getMyReports() => _get('/reports/my');

  // ══════════════════════════════════════════════════════════
  // GROUP BOOKING
  // ══════════════════════════════════════════════════════════
  Future<Map<String, dynamic>> createGroupBooking({
    required String location, required String date,
    required String startTime, required int slots,
    required String paymentMethod, String? creatorSpotId,
    List<Map<String, String>> members = const []}) =>
      _post('/group/book', {
        'location': location, 'date': date, 'start_time': startTime,
        'slots': slots, 'payment_method': paymentMethod,
        if (creatorSpotId != null) 'creator_spot_id': creatorSpotId,
        'members': members});
  Future<Map<String, dynamic>> getMyGroupBookings() => _get('/group/my');

  // ══════════════════════════════════════════════════════════════════════════
  // ADMIN
  // ══════════════════════════════════════════════════════════════════════════
  Future<Map<String, dynamic>> getAdminAnalytics() => _get('/admin/analytics');

  // Spot availability with time windows
  Future<Map<String, dynamic>> getSpotAvailability() =>
      _get('/reservations/spot-availability');

  // Delay session start (running late)
  Future<Map<String, dynamic>> delayStart({
    required int reservationId,
    required int blocks,           // each = 15 min @ EGP 15
    required String paymentMethod,
  }) =>
      _post('/reservations/\$reservationId/delay-start', {
        'blocks':         blocks,
        'payment_method': paymentMethod,
      });
}
