import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'user_data.dart';

/// Persists the active reservation across app restarts.
class ReservationStorage {
  static const _key = 'active_reservation_v1';

  static Future<void> save(ActiveReservation res) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode({
      'spot':            res.spot,
      'floor':           res.floor,
      'location':        res.location,
      'vehicleType':     res.vehicleType,
      'durationMinutes': res.durationMinutes,
      'startTime':       res.startTime.toIso8601String(),
      'totalPaid':       res.totalPaid,
      'paymentMethod':   res.paymentMethod,
    }));
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  static Future<ActiveReservation?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw   = prefs.getString(_key);
    if (raw == null) return null;
    try {
      final m   = jsonDecode(raw) as Map<String, dynamic>;
      final res = ActiveReservation(
        spot:            m['spot']            as String,
        floor:           m['floor']           as String,
        location:        m['location']        as String,
        vehicleType:     m['vehicleType']     as String,
        durationMinutes: m['durationMinutes'] as int,
        startTime:       DateTime.parse(m['startTime'] as String),
        totalPaid:       (m['totalPaid']      as num).toDouble(),
        paymentMethod:   m['paymentMethod']   as String,
      );
      // If already expired, discard it
      if (res.isExpired) { await clear(); return null; }
      return res;
    } catch (_) {
      await clear();
      return null;
    }
  }
}
