import 'dart:async';
import 'package:flutter/material.dart';
import 'package:smart_parking/core/utils/user_data.dart';
import 'package:smart_parking/features/home/home_screen.dart';
import 'package:smart_parking/features/parking/payment_screen.dart';
import 'package:smart_parking/features/session/parking_timer_screen.dart';
import 'package:smart_parking/features/session/extend_time_screen.dart';

// ═══════════════════════════════════════════════════════════
// PARKING SESSION SCREEN  (reads from UserData)
// ═══════════════════════════════════════════════════════════
class ParkingSessionScreen extends StatefulWidget {
  const ParkingSessionScreen({super.key});
  @override
  State<ParkingSessionScreen> createState() => _ParkingSessionScreenState();
}

class _ParkingSessionScreenState extends State<ParkingSessionScreen> {
  static const Color brand    = Color(0xFF334E77);
  static const Color accent   = Color(0xFF3B5998);
  final _user = UserData();
  Timer? _timer;

  ActiveReservation? get _res => _user.activeReservation;

  @override
  void initState() {
    super.initState();
    // tick every second to refresh UI
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  String _fmt(Duration d) {
    if (d.isNegative) return '00:00:00';
    final h = d.inHours.toString().padLeft(2, '0');
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  void _endSession() {
    final spot = _res?.spot;
    _timer?.cancel();
    _user.activeReservation = null;
    if (spot != null) _user.releaseSpot(spot);
    if (mounted) {
      Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (_) => const ParkingSummaryScreen()),
          (r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    // No active reservation → redirect to ParkingTimerScreen which shows "no booking" UI
    if (_res == null || _res!.isExpired) {
      return const ParkingTimerScreen();
    }

    final rem      = _res!.remaining;
    final total    = Duration(minutes: _res!.durationMinutes);
    final progress = 1.0 - (rem.inSeconds / total.inSeconds).clamp(0.0, 1.0);
    final isDanger  = rem.inMinutes <= 5;
    final isWarn    = rem.inMinutes <= 15;
    final Color ringColor = isDanger ? Colors.red : (isWarn ? Colors.orange : accent);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0, toolbarHeight: 70,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: brand, size: 20),
          onPressed: () => Navigator.pop(context)),
        centerTitle: true,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 8),
          decoration: BoxDecoration(color: brand, borderRadius: BorderRadius.circular(30)),
          child: const Text('PARKING SESSION',
              style: TextStyle(color: Colors.white, fontSize: 14,
                  fontWeight: FontWeight.bold, letterSpacing: 1.1)),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(children: [
          const SizedBox(height: 20),

          // ── Timer ring ──
          Center(child: SizedBox(width: 220, height: 220,
            child: Stack(alignment: Alignment.center, children: [
              SizedBox(width: 220, height: 220,
                child: CircularProgressIndicator(
                  value: progress, strokeWidth: 10,
                  backgroundColor: const Color(0xFFE2E8F0),
                  valueColor: AlwaysStoppedAnimation<Color>(ringColor),
                ),
              ),
              Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('REMAINING',
                    style: TextStyle(color: Colors.grey, letterSpacing: 1.2, fontSize: 11)),
                Text(_fmt(rem),
                    style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold,
                        color: isDanger ? Colors.red : const Color(0xFF2D3E50))),
                const SizedBox(height: 5),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                      color: const Color(0xFFE0E7FF), borderRadius: BorderRadius.circular(10)),
                  child: Text(isDanger ? '⚠️ EXPIRING' : 'ACTIVE',
                      style: TextStyle(
                          color: isDanger ? Colors.red : const Color(0xFF3B5998),
                          fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ]),
            ]),
          )),

          const SizedBox(height: 30),

          // ── Info card ──
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(25),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 8))],
            ),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('LOCATION', style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Text(_res!.location, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D3E50))),
                ]),
                Container(padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.local_parking, color: Colors.white)),
              ]),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(child: _detail('SPOT',     _res!.spot)),
                const SizedBox(width: 15),
                Expanded(child: _detail('RATE',     'EGP ${(30).toStringAsFixed(0)}/HR')),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: _detail('PAYMENT',  _res!.paymentMethod)),
                const SizedBox(width: 15),
                Expanded(child: _detail('DURATION', '${_res!.durationMinutes} min')),
              ]),
            ]),
          ),

          const SizedBox(height: 25),

          // ── Extend / End buttons ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(children: [
              Expanded(child: ElevatedButton.icon(
                onPressed: _res!.canExtend
                    ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => ExtendTimeScreen(reservation: _res!)))
                    : null,
                icon: Icon(Icons.add_circle_outline,
                    color: _res!.canExtend ? accent : Colors.grey),
                label: Text(
                  _res!.canExtend ? 'Add Time' : 'Extend Closed',
                  style: TextStyle(
                      color: _res!.canExtend ? const Color(0xFF2D3E50) : Colors.grey,
                      fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white, elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
              )),
              const SizedBox(width: 15),
              Expanded(child: ElevatedButton.icon(
                onPressed: () => showDialog(context: context, builder: (_) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  title: const Text('End Session?', style: TextStyle(fontWeight: FontWeight.bold)),
                  content: const Text('Are you sure you want to end your parking session now?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
                    ElevatedButton(onPressed: () { Navigator.pop(context); _endSession(); },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                      child: const Text('End', style: TextStyle(color: Colors.white))),
                  ],
                )),
                icon: const Icon(Icons.stop_circle_outlined, color: Colors.red),
                label: const Text('End Session', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFEE2E2), elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
              )),
            ]),
          ),
          const SizedBox(height: 30),
        ]),
      ),
    );
  }

  Widget _detail(String label, String value) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(15)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
      const SizedBox(height: 5),
      Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF3B5998))),
    ]),
  );
}

// ─── Keep these stubs so other files don't break ──────────────────────────────
class ExtendParkingReceipt extends StatelessWidget {
  const ExtendParkingReceipt({super.key});
  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class SessionSummaryScreen extends StatelessWidget {
  const SessionSummaryScreen({super.key});
  @override
  Widget build(BuildContext context) => const ParkingSummaryScreen();
}
