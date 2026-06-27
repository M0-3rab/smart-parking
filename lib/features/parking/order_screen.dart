import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smart_parking/core/utils/user_data.dart';
import 'package:smart_parking/features/home/home_screen.dart';

// ═══════════════════════════════════════════════════════════
// SUCCESS RESERVATION → auto-navigate to PIN screen
// ═══════════════════════════════════════════════════════════
class SuccessReservationScreen extends StatefulWidget {
  final String location;
  final String floor;
  final String slot;
  final String type;
  const SuccessReservationScreen({
    super.key,
    required this.location, required this.floor,
    required this.slot,     required this.type,
  });
  @override
  State<SuccessReservationScreen> createState() => _SuccessReservationScreenState();
}

class _SuccessReservationScreenState extends State<SuccessReservationScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      final res = UserData().activeReservation;
      Navigator.pushReplacement(context, MaterialPageRoute(
        builder: (_) => BookingPinScreen(
          spot:     res?.spot     ?? widget.slot,
          location: res?.location ?? widget.location,
          floor:    res?.floor    ?? widget.floor,
        ),
      ));
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: Color(0xFF334E77),
    body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      CircleAvatar(radius: 60, backgroundColor: Colors.white,
          child: Icon(Icons.check, size: 80, color: Color(0xFF334E77))),
      SizedBox(height: 40),
      Text("Reservation Confirmed! 🎉",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
      SizedBox(height: 12),
      Text("Generating your entry PIN...",
          style: TextStyle(color: Colors.white70, fontSize: 14)),
    ])),
  );
}

// ═══════════════════════════════════════════════════════════
// BOOKING PIN SCREEN  (gate entry code)
// ═══════════════════════════════════════════════════════════
class BookingPinScreen extends StatefulWidget {
  final String spot;
  final String location;
  final String floor;
  const BookingPinScreen({
    super.key,
    required this.spot, required this.location, required this.floor,
  });
  @override
  State<BookingPinScreen> createState() => _BookingPinScreenState();
}

class _BookingPinScreenState extends State<BookingPinScreen> {
  static const Color brand = Color(0xFF334E77);
  late final String _pin;

  @override
  void initState() {
    super.initState();
    // Generate 6-digit PIN deterministically from spot + time
    final seed = widget.spot.hashCode ^ DateTime.now().minute;
    _pin = (100000 + Random(seed).nextInt(899999)).toString();
  }

  void _copyPin() {
    Clipboard.setData(ClipboardData(text: _pin));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('PIN copied to clipboard'),
      behavior: SnackBarBehavior.floating, backgroundColor: Colors.green,
      duration: Duration(seconds: 2)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [

            // ── Header ──
            Container(
              width: double.infinity, padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: brand, borderRadius: BorderRadius.circular(24)),
              child: Column(children: [
                const CircleAvatar(radius: 35, backgroundColor: Colors.white,
                    child: Icon(Icons.vpn_key_rounded, color: brand, size: 36)),
                const SizedBox(height: 16),
                const Text('Your Entry PIN', style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 8),
                // PIN digits
                Row(mainAxisAlignment: MainAxisAlignment.center,
                    children: _pin.split('').map((d) => Container(
                      width: 42, height: 52, margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white30),
                      ),
                      alignment: Alignment.center,
                      child: Text(d, style: const TextStyle(color: Colors.white,
                          fontSize: 26, fontWeight: FontWeight.bold)),
                    )).toList()),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: _copyPin,
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: const [
                    Icon(Icons.copy, color: Colors.white60, size: 16),
                    SizedBox(width: 6),
                    Text('Tap to copy', style: TextStyle(color: Colors.white60, fontSize: 13)),
                  ]),
                ),
              ]),
            ),

            const SizedBox(height: 24),

            // ── Booking details ──
            Container(
              width: double.infinity, padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(children: [
                _detailRow(Icons.local_parking,  'Spot',     widget.spot),
                const Divider(height: 20),
                _detailRow(Icons.location_on,    'Location', widget.location),
                const Divider(height: 20),
                _detailRow(Icons.layers,         'Floor',    widget.floor),
              ]),
            ),

            const SizedBox(height: 20),

            // ── Instructions ──
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.shade50, borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(Icons.info_outline, color: Colors.orange, size: 18),
                  SizedBox(width: 8),
                  Text('How to use your PIN', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
                ]),
                SizedBox(height: 10),
                Text('1. Go to the parking gate at Galaxy Mall\n'
                     '2. Enter this 6-digit PIN on the keypad\n'
                     '3. The gate will open automatically\n'
                     '4. Your session timer starts immediately',
                    style: TextStyle(fontSize: 13, height: 1.6, color: Colors.black87)),
              ]),
            ),

            const Spacer(),

            // ── Go to session button ──
            SizedBox(width: double.infinity, height: 52,
              child: ElevatedButton(
                onPressed: () => Navigator.pushAndRemoveUntil(context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()), (r) => false),
                style: ElevatedButton.styleFrom(backgroundColor: brand,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
                child: const Text('Go to Home', style: TextStyle(color: Colors.white,
                    fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) =>
    Row(children: [
      Container(padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: brand.withOpacity(0.1), shape: BoxShape.circle),
        child: Icon(icon, color: brand, size: 18)),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      ]),
    ]);
}

// ═══════════════════════════════════════════════════════════
// YOUR ORDER SCREEN (kept for compatibility)
// ═══════════════════════════════════════════════════════════
class YourOrderScreen extends StatelessWidget {
  final String selectedLocation;
  final String floor;
  final String selectedSpot;
  final String vehicleType;
  const YourOrderScreen({
    super.key,
    required this.selectedLocation, required this.floor,
    required this.selectedSpot,     required this.vehicleType,
  });
  @override
  Widget build(BuildContext context) => BookingPinScreen(
    spot: selectedSpot, location: selectedLocation, floor: floor);
}
