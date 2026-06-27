import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart' as map;
import 'package:latlong2/latlong.dart' as latLng;
import 'dart:async';
import 'package:smart_parking/core/utils/user_data.dart';
import 'package:smart_parking/features/session/my_activity_screen.dart';
import 'package:smart_parking/features/offers/transaction_success_screen.dart';
import 'package:smart_parking/features/offers/offer_details_screen.dart';

// ═══════════════════════════════════════════════════════════
// SELECT OPTION SCREEN
// ═══════════════════════════════════════════════════════════
class SelectOptionScreen extends StatelessWidget {
  const SelectOptionScreen({super.key});
  static const Color brand = Color(0xFF436190);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0, toolbarHeight: 80,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: brand, size: 22),
          onPressed: () => Navigator.pop(context)),
        centerTitle: true,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 45, vertical: 10),
          decoration: BoxDecoration(color: brand, borderRadius: BorderRadius.circular(30)),
          child: const Text('SELECT OPTION',
              style: TextStyle(color: Colors.white, fontSize: 18,
                  fontWeight: FontWeight.w600, letterSpacing: 0.5)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 30),
          const Text('Sublet My Spot',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: brand, height: 1.2)),
          const SizedBox(height: 12),
          const Text('Offer your reserved spot to others or find one nearby.',
              style: TextStyle(fontSize: 16, color: Colors.grey, height: 1.5)),
          const SizedBox(height: 40),
          _card(
            context,
            title: 'Offer My Spot',
            subtitle: 'Share your active reservation with other drivers.',
            icon: Icons.local_offer_outlined,
            iconColor: brand,
            iconBgColor: const Color(0xFFD1E2FF),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const OfferMySpotScreen())),
          ),
          const SizedBox(height: 24),
          _card(
            context,
            title: 'Find a Spot',
            subtitle: 'Search for available shared spots in your area.',
            icon: Icons.search,
            iconColor: const Color(0xFF6B4EFF),
            iconBgColor: const Color(0xFFE8E2FF),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const FindASpotScreen())),
          ),
          const SizedBox(height: 30),
        ]),
      ),
    );
  }

  Widget _card(BuildContext context, {
    required String title, required String subtitle,
    required IconData icon, required Color iconColor,
    required Color iconBgColor, required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: iconBgColor, borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: iconColor, size: 28)),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.grey, height: 1.4)),
          ])),
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// OFFER MY SPOT SCREEN
// Rules (same logic as reservation):
//   • Must have an active reservation to offer
//   • Price = 30 EGP/hr (same as parking rate)
//   • Duration ≤ remaining time on their reservation
//   • 30-min slots @ 15 EGP each
// ═══════════════════════════════════════════════════════════
class OfferMySpotScreen extends StatefulWidget {
  const OfferMySpotScreen({super.key});
  @override
  State<OfferMySpotScreen> createState() => _OfferMySpotScreenState();
}

class _OfferMySpotScreenState extends State<OfferMySpotScreen> {
  static const Color brand        = Color(0xFF436190);
  static const double priceBlock  = 15.0;  // 15 EGP per 30-min slot (half of 30/hr)

  final _user = UserData();
  int _slots  = 1; // 30-min slots to offer

  ActiveReservation? get _res => _user.activeReservation;
  int get _maxSlots => _res == null ? 4 : (_res!.remaining.inMinutes ~/ 30).clamp(1, 4);
  int get _addedMin => _slots * 30;
  double get _earnings => _slots * priceBlock;

  @override
  Widget build(BuildContext context) {
    // ── No active reservation ──────────────────────────────
    if (_res == null || _res!.isExpired) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: _appBar(),
        body: Center(child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(color: brand.withOpacity(0.08), shape: BoxShape.circle),
              child: const Icon(Icons.local_offer_outlined, size: 72, color: brand)),
            const SizedBox(height: 28),
            const Text('No Active Reservation',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: brand)),
            const SizedBox(height: 12),
            const Text(
              'You need an active parking reservation to offer your spot.\n'
              'Book a spot first, then come back here to sublet it.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, height: 1.6)),
            const SizedBox(height: 40),
            SizedBox(width: 240, height: 50,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                label: const Text('Go Back', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: brand,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
              ),
            ),
          ]),
        )),
      );
    }

    // ── Has active reservation ─────────────────────────────
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: _appBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 16),

          // ── Active reservation banner ──
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: brand.withOpacity(0.08), borderRadius: BorderRadius.circular(16),
              border: Border.all(color: brand.withOpacity(0.2))),
            child: Row(children: [
              const Icon(Icons.local_parking, color: brand, size: 22),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Your Spot: ${_res!.spot}  ·  ${_res!.location}',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: brand)),
                Text('${_res!.remaining.inMinutes} min remaining',
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ])),
            ]),
          ),

          const SizedBox(height: 24),
          _label('Location'),
          _card(child: Column(children: [
            _infoRow('Location', _res!.location),
            const SizedBox(height: 10),
            _infoRow('Spot',     _res!.spot),
            const SizedBox(height: 10),
            _infoRow('Floor',    _res!.floor),
            const SizedBox(height: 14),
            // Map
            ClipRRect(borderRadius: BorderRadius.circular(14),
              child: SizedBox(height: 140,
                child: map.FlutterMap(
                  options: map.MapOptions(
                    initialCenter: latLng.LatLng(30.0074, 30.9733), initialZoom: 14),
                  children: [
                    map.TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.app'),
                    map.MarkerLayer(markers: [map.Marker(
                      point: latLng.LatLng(30.0074, 30.9733),
                      width: 60, height: 60,
                      child: Icon(Icons.location_on, color: brand, size: 38))]),
                  ],
                ),
              ),
            ),
          ])),

          const SizedBox(height: 20),
          _label('Set Your Price per 30 min'),
          _card(child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _circleBtn(Icons.remove, () {
              if (_slots > 1) setState(() => _slots--);
            }),
            Column(children: [
              Text('EGP ${priceBlock.toStringAsFixed(0)}', // fixed price
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: brand)),
              const Text('per 30 min', style: TextStyle(color: Colors.grey, fontSize: 12)),
            ]),
            _circleBtn(Icons.add, () {
              if (_slots < _maxSlots) setState(() => _slots++);
            }),
          ])),

          const SizedBox(height: 20),
          _label('Duration to Offer (max: remaining time)'),
          _card(child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('$_addedMin min',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              Text('${_slots} × 30 min slots',
                  style: TextStyle(color: brand, fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 12),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                  trackHeight: 6,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10)),
              child: Slider(
                value: _slots.toDouble(), min: 1, max: _maxSlots.toDouble(),
                divisions: _maxSlots - 1,
                activeColor: brand, inactiveColor: Colors.black12,
                onChanged: (v) => setState(() => _slots = v.round()),
              ),
            ),
            // Quick chips
            Wrap(spacing: 8, children: [1, 2, 3, 4].where((s) => s <= _maxSlots).map((s) =>
              ChoiceChip(
                label: Text('${s * 30}m'),
                selected: _slots == s,
                onSelected: (_) => setState(() => _slots = s),
                selectedColor: brand,
                labelStyle: TextStyle(
                    color: _slots == s ? Colors.white : Colors.black,
                    fontWeight: FontWeight.bold),
              )).toList()),
          ])),

          const SizedBox(height: 20),
          _card(child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('EARNINGS POTENTIAL',
                  style: TextStyle(fontSize: 11, color: Colors.grey, letterSpacing: 0.5, fontWeight: FontWeight.bold)),
              SizedBox(height: 6),
            ]),
            Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              Text(_earnings.toStringAsFixed(0),
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
              const SizedBox(width: 6),
              const Text('EGP', style: TextStyle(fontSize: 16, color: Colors.grey)),
            ]),
          ])),

          const SizedBox(height: 28),
          SizedBox(width: double.infinity, height: 58,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => SpotStatusScreen(
                    spot: _res!.spot, location: _res!.location,
                    duration: _addedMin, earnings: _earnings,
                  ))),
              icon: const Icon(Icons.sensors, color: Colors.white, size: 20),
              label: const Text('Confirm & Broadcast',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: brand,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                elevation: 6),
            ),
          ),
          const SizedBox(height: 40),
        ]),
      ),
    );
  }

  AppBar _appBar() => AppBar(
    backgroundColor: Colors.transparent, elevation: 0, toolbarHeight: 80,
    leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: brand, size: 20),
        onPressed: () => Navigator.pop(context)),
    centerTitle: true,
    title: Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
      decoration: BoxDecoration(color: brand, borderRadius: BorderRadius.circular(30)),
      child: const Text('OFFER A SPOT',
          style: TextStyle(color: Colors.white, fontSize: 16,
              fontWeight: FontWeight.bold, letterSpacing: 1.1)),
    ),
  );

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(left: 8, bottom: 10),
    child: Text(t, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black54)));

  Widget _card({required Widget child}) => Container(
    padding: const EdgeInsets.all(20),
    margin: const EdgeInsets.only(bottom: 4),
    decoration: BoxDecoration(
      color: Colors.white, borderRadius: BorderRadius.circular(24),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 8))]),
    child: child);

  Widget _infoRow(String label, String val) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
    ]);

  Widget _circleBtn(IconData icon, VoidCallback onTap) => Container(
    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4))]),
    child: IconButton(icon: Icon(icon, color: brand, size: 22), onPressed: onTap));
}

// ═══════════════════════════════════════════════════════════
// SPOT STATUS SCREEN
// ═══════════════════════════════════════════════════════════
class SpotStatusScreen extends StatefulWidget {
  final String spot;
  final String location;
  final int duration;
  final double earnings;

  const SpotStatusScreen({
    super.key,
    required this.spot, required this.location,
    required this.duration, required this.earnings,
  });
  @override
  State<SpotStatusScreen> createState() => _SpotStatusScreenState();
}

class _SpotStatusScreenState extends State<SpotStatusScreen> {
  static const Color brand = Color(0xFF436190);
  int _elapsed = 0;
  Timer? _timer;
  bool _offerAccepted = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsed++);
      // Simulate offer accepted after 8 seconds (demo)
      if (_elapsed == 8 && !_offerAccepted) {
        setState(() => _offerAccepted = true);
        _showAcceptedDialog();
      }
    });
  }

  void _showAcceptedDialog() {
    showDialog(context: context, barrierDismissible: false, builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Row(children: [
        Icon(Icons.check_circle, color: Colors.green, size: 28),
        SizedBox(width: 8),
        Text('Offer Accepted!', style: TextStyle(fontWeight: FontWeight.bold)),
      ]),
      content: Text(
        'A driver accepted your spot at ${widget.location}.\n'
        'EGP ${widget.earnings.toStringAsFixed(0)} will be added to your wallet.',
        style: const TextStyle(height: 1.5)),
      actions: [
        ElevatedButton(
          onPressed: () {
            UserData().balance += widget.earnings;
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ReceiveOffersScreen()));
          },
          style: ElevatedButton.styleFrom(backgroundColor: brand,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
          child: const Text('View Details', style: TextStyle(color: Colors.white)),
        ),
      ],
    ));
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0, toolbarHeight: 80,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: brand, size: 20),
            onPressed: () => Navigator.pop(context)),
        centerTitle: true,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
          decoration: BoxDecoration(color: brand, borderRadius: BorderRadius.circular(30)),
          child: const Text('SPOT STATUS', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ),
      body: Center(child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          // Animated broadcast icon
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.9, end: 1.1),
            duration: const Duration(milliseconds: 800),
            builder: (ctx, val, child) => Transform.scale(scale: val, child: child),
            child: Container(
              width: 130, height: 130,
              decoration: BoxDecoration(
                color: brand.withOpacity(0.08), shape: BoxShape.circle,
                border: Border.all(color: brand.withOpacity(0.2), width: 3)),
              child: Icon(
                _offerAccepted ? Icons.check_circle : Icons.sensors,
                size: 64, color: _offerAccepted ? Colors.green : brand)),
          ),
          const SizedBox(height: 28),
          Text(
            _offerAccepted ? 'Offer Accepted! 🎉' : 'Broadcasting Your Spot...',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold,
                color: _offerAccepted ? Colors.green : brand)),
          const SizedBox(height: 12),
          Text(
            _offerAccepted
                ? 'EGP ${widget.earnings.toStringAsFixed(0)} added to your wallet'
                : 'Drivers nearby can see your spot offer.\nWaiting for someone to accept...',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, height: 1.6)),
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)]),
            child: Column(children: [
              _srow('Spot',     widget.spot),
              const Divider(height: 20),
              _srow('Location', widget.location),
              const Divider(height: 20),
              _srow('Duration', '${widget.duration} min'),
              const Divider(height: 20),
              _srow('Earnings', 'EGP ${widget.earnings.toStringAsFixed(0)}',
                  valueColor: Colors.green),
            ]),
          ),
          const SizedBox(height: 30),
          if (!_offerAccepted)
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14)),
              child: const Text('Cancel Offer', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            ),
        ]),
      )),
    );
  }

  Widget _srow(String l, String v, {Color? valueColor}) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(l, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      Text(v, style: TextStyle(fontWeight: FontWeight.bold, color: valueColor ?? Colors.black87)),
    ]);
}

// ═══════════════════════════════════════════════════════════
// RECEIVE OFFERS SCREEN
// ═══════════════════════════════════════════════════════════
class ReceiveOffersScreen extends StatelessWidget {
  const ReceiveOffersScreen({super.key});
  static const Color brand = Color(0xFF436190);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0, toolbarHeight: 80,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: brand, size: 20),
            onPressed: () => Navigator.pop(context)),
        centerTitle: true,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
          decoration: BoxDecoration(color: brand, borderRadius: BorderRadius.circular(30)),
          child: const Text('SPOT OFFERS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        _offerCard(context, name: 'Ahmed Kamal', spot: 'A2', duration: '30 min',
            price: 'EGP 15', time: '2 min ago'),
        const SizedBox(height: 16),
        _offerCard(context, name: 'Sara Mostafa', spot: 'B3', duration: '60 min',
            price: 'EGP 30', time: '5 min ago'),
      ]),
    );
  }

  Widget _offerCard(BuildContext context, {
    required String name, required String spot, required String duration,
    required String price, required String time,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)]),
      child: Column(children: [
        Row(children: [
          CircleAvatar(radius: 22, backgroundColor: brand.withOpacity(0.1),
              child: Text(name[0], style: TextStyle(color: brand, fontWeight: FontWeight.bold))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            Text(time, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ])),
          Text(price, style: TextStyle(color: brand, fontWeight: FontWeight.bold, fontSize: 16)),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          _chip(Icons.local_parking, spot),
          const SizedBox(width: 10),
          _chip(Icons.timer_outlined, duration),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            child: const Text('Decline', style: TextStyle(color: Colors.red)),
          )),
          const SizedBox(width: 12),
          Expanded(child: ElevatedButton(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => AcceptedOffersScreen(
                  name: name, spot: spot, duration: duration, price: price))),
            style: ElevatedButton.styleFrom(backgroundColor: brand,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            child: const Text('Accept', style: TextStyle(color: Colors.white)),
          )),
        ]),
      ]),
    );
  }

  Widget _chip(IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(20)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 14, color: brand),
      const SizedBox(width: 6),
      Text(label, style: TextStyle(fontSize: 12, color: brand, fontWeight: FontWeight.bold)),
    ]));
}

// ═══════════════════════════════════════════════════════════
// ACCEPTED OFFERS SCREEN
// ═══════════════════════════════════════════════════════════
class AcceptedOffersScreen extends StatelessWidget {
  final String name;
  final String spot;
  final String duration;
  final String price;

  const AcceptedOffersScreen({
    super.key,
    required this.name, required this.spot,
    required this.duration, required this.price,
  });
  static const Color brand = Color(0xFF436190);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0, toolbarHeight: 80,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: brand, size: 20),
            onPressed: () => Navigator.pop(context)),
        centerTitle: true,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
          decoration: BoxDecoration(color: brand, borderRadius: BorderRadius.circular(30)),
          child: const Text('ACCEPTED', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const CircleAvatar(radius: 50, backgroundColor: Color(0xFFD1E2FF),
              child: Icon(Icons.check_circle, color: Color(0xFF436190), size: 60)),
          const SizedBox(height: 20),
          const Text('Offer Accepted!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(name, style: TextStyle(color: brand, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 30),
          Container(padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)]),
            child: Column(children: [
              _row('Spot', spot),
              const Divider(height: 20),
              _row('Duration', duration),
              const Divider(height: 20),
              _row('Amount', price, valueColor: Colors.green),
            ]),
          ),
          const Spacer(),
          SizedBox(width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: () => Navigator.pushAndRemoveUntil(context,
                  MaterialPageRoute(builder: (_) => const ReceivePaymentScreen()),
                  (r) => r.isFirst),
              style: ElevatedButton.styleFrom(backgroundColor: brand,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
              child: const Text('View Payment', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _row(String l, String v, {Color? valueColor}) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(l, style: const TextStyle(color: Colors.grey)),
      Text(v, style: TextStyle(fontWeight: FontWeight.bold, color: valueColor ?? Colors.black87)),
    ]);
}

// ═══════════════════════════════════════════════════════════
// RECEIVE PAYMENT SCREEN
// ═══════════════════════════════════════════════════════════
class ReceivePaymentScreen extends StatelessWidget {
  const ReceivePaymentScreen({super.key});
  static const Color brand = Color(0xFF436190);

  @override
  Widget build(BuildContext context) {
    final bal = UserData().balance;
    return Scaffold(
      backgroundColor: brand,
      body: Center(child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const CircleAvatar(radius: 60, backgroundColor: Colors.white,
              child: Icon(Icons.account_balance_wallet, color: brand, size: 60)),
          const SizedBox(height: 30),
          const Text('Payment Received!',
              style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text('Your wallet balance: EGP ${bal.toStringAsFixed(2)}',
              style: const TextStyle(color: Colors.white70, fontSize: 16)),
          const SizedBox(height: 50),
          SizedBox(width: 240, height: 50,
            child: ElevatedButton(
              onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
              child: const Text('Back to Home', style: TextStyle(color: brand, fontWeight: FontWeight.bold)),
            ),
          ),
        ]),
      )),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// FIND A SPOT SCREEN
// ═══════════════════════════════════════════════════════════
class FindASpotScreen extends StatelessWidget {
  const FindASpotScreen({super.key});
  static const Color brand = Color(0xFF436190);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0, toolbarHeight: 80,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: brand, size: 20),
            onPressed: () => Navigator.pop(context)),
        centerTitle: true,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
          decoration: BoxDecoration(color: brand, borderRadius: BorderRadius.circular(30)),
          child: const Text('FIND A SPOT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const SizedBox(height: 10),
        // Search bar
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12)]),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search by location or mall...',
              prefixIcon: const Icon(Icons.search, color: brand),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 16)),
          ),
        ),
        const SizedBox(height: 20),
        _spotCard(context, location: 'Galaxy Mall', spot: 'A2',
            duration: '60 min', price: 'EGP 30', distance: '0.3 km'),
        const SizedBox(height: 14),
        _spotCard(context, location: 'Mall of Arabia', spot: 'B1',
            duration: '30 min', price: 'EGP 15', distance: '1.2 km'),
        const SizedBox(height: 14),
        _spotCard(context, location: 'City Centre', spot: 'C3',
            duration: '90 min', price: 'EGP 45', distance: '2.5 km'),
      ]),
    );
  }

  Widget _spotCard(BuildContext context, {
    required String location, required String spot,
    required String duration, required String price, required String distance,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12)]),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: brand.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.local_parking, color: brand, size: 26)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(location, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 4),
          Text('Spot $spot  ·  $duration  ·  $distance',
              style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(price, style: TextStyle(color: brand, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 6),
          ElevatedButton(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => AcceptedOffersScreen(
                  name: 'Anonymous', spot: spot, duration: duration, price: price))),
            style: ElevatedButton.styleFrom(
              backgroundColor: brand, minimumSize: const Size(70, 32),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            child: const Text('Book', style: TextStyle(color: Colors.white, fontSize: 12)),
          ),
        ]),
      ]),
    );
  }
}
