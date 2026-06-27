import 'dart:async';
import 'package:flutter/material.dart';
import 'package:smart_parking/core/utils/reservation_storage.dart';
import 'package:smart_parking/features/session/extend_time_screen.dart';
import 'package:flutter/services.dart';
import 'package:smart_parking/core/utils/user_data.dart';
import 'package:smart_parking/features/chat/chat_screen.dart';
import 'package:smart_parking/features/home/home_screen.dart';
import 'package:smart_parking/features/parking/selection_map_screen.dart';

// ═══════════════════════════════════════════════════════════
// PARKING TIMER SCREEN
// Rules:
//   • No booking → show "reserve first" screen
//   • Shows remaining time with live countdown
//   • Extend button appears ONLY in last 15 minutes
//   • Extend adds 1 hour (max 1 extend per session)
//   • Warning dialog at 5 minutes remaining
// ═══════════════════════════════════════════════════════════
class ParkingTimerScreen extends StatefulWidget {
  const ParkingTimerScreen({super.key});
  @override
  State<ParkingTimerScreen> createState() => _ParkingTimerScreenState();
}

class _ParkingTimerScreenState extends State<ParkingTimerScreen> {
  static const Color brand      = Color(0xFF334E77);
  static const Color dangerRed  = Color(0xFFB91C1C);
  static const Color warningOra = Color(0xFFE65100);

  final _user   = UserData();
  Timer? _timer;
  bool _warn5Shown  = false;
  bool _warn15Shown = false;

  ActiveReservation? get _res => _user.activeReservation;

  @override
  void initState() {
    super.initState();
    _loadAndStart();
  }

  Future<void> _loadAndStart() async {
    // If no active reservation in memory, try loading from disk
    if (_user.activeReservation == null) {
      final saved = await ReservationStorage.load();
      if (saved != null) {
        _user.activeReservation = saved;
      }
    }
    if (mounted) setState(() {});
    _startTick();
  }

  void _startTick() {
    if (_res == null || _res!.isExpired) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
      _checkMilestones();
    });
  }

  void _checkMilestones() {
    if (_res == null) return;
    final rem = _res!.remaining;

    // Expired → auto-end
    if (rem.isNegative) { _endSession(); return; }

    // 15-minute warning (extend window opens)
    if (!_warn15Shown && rem.inMinutes <= 15 && rem.inSeconds > 300) {
      _warn15Shown = true;
      _showAlert(
        title: '15 Minutes Left',
        icon: Icons.timer_outlined,
        color: warningOra,
        body: 'Your session ends in 15 minutes.\nYou can now extend your session if needed.',
        actions: [
          _alertBtn('Dismiss', Colors.grey, () => Navigator.pop(context)),
          _alertBtn('Extend Now', brand, () {
              Navigator.pop(context);
              if (_res != null) {
                Navigator.push(context, MaterialPageRoute(
                  builder: (_) => ExtendTimeScreen(reservation: _res!)));
              }
            }),
        ],
      );
    }

    // 5-minute warning
    if (!_warn5Shown && rem.inMinutes <= 5 && rem.inSeconds > 0) {
      _warn5Shown = true;
      _showAlert(
        title: 'Session Expiring Soon!',
        icon: Icons.warning_rounded,
        color: dangerRed,
        body: 'Your parking session ends in 5 minutes.\nPlease return to your vehicle.',
        actions: [
          _alertBtn('OK', dangerRed, () => Navigator.pop(context)),
        ],
      );
    }
  }

  // ── Extend dialog ─────────────────────────────────────────

  // ── End session ───────────────────────────────────────────
  void _endSession() {
    _timer?.cancel();
    final spot = _res?.spot;
    _user.activeReservation = null;
    ReservationStorage.clear(); // clear persisted reservation
    if (spot != null) _user.releaseSpot(spot); // unfreeze
    if (mounted) {
      Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (_) => const ParkingSummaryScreen()),
          (r) => r.isFirst);
    }
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  // ── Helpers ───────────────────────────────────────────────
  String _fmt(Duration d) {
    if (d.isNegative) return '00:00:00';
    final h = d.inHours.toString().padLeft(2, '0');
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  void _showAlert({required String title, required IconData icon, required Color color,
      required String body, required List<Widget> actions}) {
    showDialog(context: context, barrierDismissible: false, builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(children: [
        Icon(icon, color: color),
        const SizedBox(width: 8),
        Expanded(child: Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold))),
      ]),
      content: Text(body, style: const TextStyle(height: 1.5)),
      actions: actions,
    ));
  }

  ElevatedButton _alertBtn(String label, Color bg, VoidCallback onTap) => ElevatedButton(
    onPressed: onTap,
    style: ElevatedButton.styleFrom(backgroundColor: bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
    child: Text(label, style: const TextStyle(color: Colors.white)),
  );

  // ── Main build ────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    if (_res == null || _res!.isExpired) return _noBookingScreen();

    final rem       = _res!.remaining;
    final total     = Duration(minutes: _res!.durationMinutes);
    final progress  = 1.0 - (rem.inSeconds / total.inSeconds).clamp(0.0, 1.0);
    final inWarning = rem.inMinutes <= 15;
    final inDanger  = rem.inMinutes <= 5;
    final timerColor = inDanger ? dangerRed : (inWarning ? warningOra : brand);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: brand, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Navigator.pop(context)),
        title: const Text('Parking Timer',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ChatScreen()))),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [

          const SizedBox(height: 10),

          // ── Timer ring ──
          Center(child: SizedBox(width: 230, height: 230,
            child: Stack(alignment: Alignment.center, children: [
              SizedBox(width: 230, height: 230,
                child: CircularProgressIndicator(
                  value: progress, strokeWidth: 16,
                  backgroundColor: Colors.grey.shade100,
                  color: timerColor,
                ),
              ),
              Column(mainAxisSize: MainAxisSize.min, children: [
                Text(_fmt(rem),
                    style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold,
                        color: timerColor, fontFamily: 'monospace')),
                const SizedBox(height: 4),
                Text(
                  inDanger ? '⚠️  Expiring!' :
                  inWarning ? 'Less than 15 min' : 'Time Remaining',
                  style: TextStyle(color: timerColor, fontSize: 12)),
              ]),
            ]),
          )),

          const SizedBox(height: 20),

          // ── Extend button (only in last 15 min) ──
          // Extend button: visible any time except last 15 min
          if (!_res!.isExpired)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: SizedBox(width: double.infinity, height: 46,
                child: ElevatedButton.icon(
                  onPressed: !_res!.canExtend ? null : () {
                    Navigator.push(context, MaterialPageRoute(
                      builder: (_) => ExtendTimeScreen(reservation: _res!),
                    )).then((_) {
                      setState(() {});
                    });
                  },
                  icon: const Icon(Icons.more_time, color: Colors.white),
                  label: Text(
                    !_res!.canExtend
                            ? 'Extension Closed (last 15 min)'
                            : 'Extend Session (+30 min)',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: !_res!.canExtend ? Colors.grey : brand,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
                ),
              ),
            ),

          // ── Spot info card ──
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: brand, borderRadius: BorderRadius.circular(20)),
            child: Column(children: [
              Row(children: [
                const Icon(Icons.local_parking, color: Colors.white, size: 26),
                const SizedBox(width: 10),
                Text('Spot ${_res!.spot}',
                    style: const TextStyle(color: Colors.white, fontSize: 22,
                        fontWeight: FontWeight.bold)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(20)),
                  child: const Text('ACTIVE',
                      style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ]),
              const Divider(color: Colors.white24, height: 20),
              _resRow(Icons.location_on,       _res!.location),
              _resRow(Icons.layers,             _res!.floor),
              _resRow(Icons.directions_car,     _res!.vehicleType),
              _resRow(Icons.payment,            _res!.paymentMethod),
              _resRow(Icons.paid,               'EGP ${_res!.totalPaid.toStringAsFixed(2)} paid'),
              _resRow(Icons.access_time,
                  '${_res!.durationMinutes ~/ 60}h ${_res!.durationMinutes % 60 > 0 ? '${_res!.durationMinutes % 60}m ' : ''}total'),
            ]),
          ),

          const SizedBox(height: 20),

          // ── Progress bar ──
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Session Progress', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('${_res!.elapsed.inMinutes}m / ${_res!.durationMinutes}m',
                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ]),
            const SizedBox(height: 8),
            ClipRRect(borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress, minHeight: 10,
                backgroundColor: Colors.grey.shade100,
                color: inDanger ? dangerRed : (inWarning ? warningOra : Colors.green),
              ),
            ),
          ]),

          const SizedBox(height: 30),

          // ── End session button ──
          SizedBox(width: double.infinity, height: 50,
            child: ElevatedButton.icon(
              onPressed: () => showDialog(context: context, builder: (_) => AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                title: const Text('End Session?', style: TextStyle(fontWeight: FontWeight.bold)),
                content: const Text('Are you sure you want to end your parking session?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
                  ElevatedButton(
                    onPressed: () { Navigator.pop(context); _endSession(); },
                    style: ElevatedButton.styleFrom(backgroundColor: dangerRed,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                    child: const Text('End', style: TextStyle(color: Colors.white)),
                  ),
                ],
              )),
              icon: const Icon(Icons.stop_circle_outlined, color: Colors.white),
              label: const Text('End Session',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(backgroundColor: dangerRed,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
            ),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _resRow(IconData icon, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(children: [
      Icon(icon, color: Colors.white70, size: 15),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 13))),
    ]),
  );

  // ── No booking screen ─────────────────────────────────────
  Widget _noBookingScreen() => Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      backgroundColor: brand, elevation: 0,
      leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context)),
      title: const Text('Parking Timer',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      centerTitle: true,
    ),
    body: Center(child: Padding(
      padding: const EdgeInsets.all(30),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
              color: brand.withOpacity(0.08), shape: BoxShape.circle),
          child: const Icon(Icons.timer_off_outlined, size: 80, color: brand)),
        const SizedBox(height: 30),
        const Text('No Active Reservation',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: brand)),
        const SizedBox(height: 12),
        const Text(
          'You need to reserve a parking spot first.\nOnce you book, your countdown will appear here.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, height: 1.7)),
        const SizedBox(height: 40),
        SizedBox(width: 260, height: 50,
          child: ElevatedButton.icon(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SelectionMapScreen())),
            icon: const Icon(Icons.local_parking, color: Colors.white),
            label: const Text('Reserve a Spot',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            style: ElevatedButton.styleFrom(backgroundColor: brand,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
          ),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () => Navigator.pushAndRemoveUntil(context,
              MaterialPageRoute(builder: (_) => const HomeScreen()), (r) => false),
          child: const Text('Back to Home', style: TextStyle(color: Colors.grey)),
        ),
      ]),
    )),
  );
}

// ═══════════════════════════════════════════════════════════
// PARKING SUMMARY SCREEN  (shown after session ends)
// ═══════════════════════════════════════════════════════════
class ParkingSummaryScreen extends StatelessWidget {
  const ParkingSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF334E77),
      body: Center(child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(padding: const EdgeInsets.all(25),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: const Icon(Icons.check, size: 70, color: Color(0xFF334E77))),
          const SizedBox(height: 30),
          const Text('Session Ended',
              style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          const Text('Your parking session has ended.\nThank you for using Smart Parking!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.6)),
          const SizedBox(height: 50),
          SizedBox(width: 240, height: 50,
            child: ElevatedButton(
              onPressed: () => Navigator.pushAndRemoveUntil(context,
                  MaterialPageRoute(builder: (_) => const HomeScreen()), (r) => false),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
              child: const Text('Back to Home',
                  style: TextStyle(color: Color(0xFF334E77), fontWeight: FontWeight.bold)),
            ),
          ),
        ]),
      )),
    );
  }
}
