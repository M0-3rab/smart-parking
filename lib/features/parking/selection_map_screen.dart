import 'dart:async';
import 'package:flutter/material.dart';
import 'package:smart_parking/core/services/api_service.dart';
import 'package:smart_parking/core/utils/reservation_storage.dart';
import 'package:flutter/services.dart';
import 'package:smart_parking/core/utils/user_data.dart';
import 'package:smart_parking/features/parking/order_screen.dart';

// ═══════════════════════════════════════════════════════════
// SELECTION MAP SCREEN
// ═══════════════════════════════════════════════════════════
class SelectionMapScreen extends StatefulWidget {
  const SelectionMapScreen({super.key});
  @override
  State<SelectionMapScreen> createState() => _SelectionMapScreenState();
}

class _SelectionMapScreenState extends State<SelectionMapScreen> {
  static const Color brand           = Color(0xFF334E77);
  static const Color colAvail        = Color(0xFFC4C4C4);   // grey  – free
  static const Color colOccupied     = Color(0xFF4A6B9D);   // blue  – car parked now
  static const Color colReserved     = Color(0xFFE67E22);   // orange – reserved later
  static const Color colOccReserved  = Color(0xFF8E44AD);   // purple – parked + reserved
  static const Color colSel          = Color(0xFF27AE60);   // green – selected

  final _user = UserData();
  final _api  = ApiService();
  String? _selectedSpotId;

  // حالة الأماكن من الـ API  (status string per spot)
  // values: 'available' | 'occupied' | 'reserved' | 'occupied_reserved'
  Map<String, Map<String, dynamic>> _spotsData = {};
  bool _loadingSpots = true;
  String? _loadError;

  Timer? _pollingTimer;
  static const _pollInterval = Duration(seconds: 2);

  List<String> get _spotIds => ['A1', 'A2', 'A3', 'B1', 'B2', 'B3'];
  int get _availableCount => _spotIds.where((id) => _getStatus(id) == 'available').length;

  String _getStatus(String id) {
    return (_spotsData[id]?['status'] as String?) ?? 'available';
  }

  bool _canBook(String id) {
    return (_spotsData[id]?['can_book'] as bool?) ?? true;
  }

  Map<String, dynamic>? _nextRes(String id) {
    return _spotsData[id]?['next_reservation'] as Map<String, dynamic>?;
  }

  @override
  void initState() {
    super.initState();
    _fetchSpots();
    _pollingTimer = Timer.periodic(_pollInterval, (_) => _fetchSpots(silent: true));
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchSpots({bool silent = false}) async {
    if (!silent) setState(() { _loadingSpots = true; _loadError = null; });
    final res = await _api.getSpots();
    if (!mounted) return;
    if (res['success'] == true) {
      final spots = res['spots'] as List<dynamic>;
      final map = <String, Map<String, dynamic>>{};
      for (final s in spots) {
        final id = s['id'] as String;
        map[id] = s as Map<String, dynamic>;
        // sync local booked map for backward compat
        _user.spotBookedMap[id] = s['is_occupied'] as bool? ?? false;
      }
      setState(() { _spotsData = map; _loadingSpots = false; });
    } else {
      if (!silent) {
        setState(() { _loadingSpots = false; _loadError = res['error'] ?? 'Failed to load spots'; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: false,
        child: Column(children: [
          _header(),
          _legend(),
          const SizedBox(height: 10),
          _badge(),
          const SizedBox(height: 16),
          if (_loadingSpots)
            const Expanded(child: Center(child: CircularProgressIndicator(color: brand)))
          else if (_loadError != null)
            Expanded(child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              Text(_loadError!, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _fetchSpots,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(backgroundColor: brand),
              ),
            ])))
          else
            Expanded(child: _grid()),
          _bottomBtn(),
        ]),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────
  Widget _header() => Container(
    height: 150, width: double.infinity,
    decoration: const BoxDecoration(
      color: brand,
      borderRadius: BorderRadius.only(bottomLeft: Radius.circular(60)),
    ),
    child: Stack(children: [
      Positioned(top: 50, left: 15,
        child: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context))),
      const Positioned(top: 82, right: 30,
        child: Text('Galaxy Mall',
            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold))),
      const Positioned(bottom: 14, left: 25,
        child: Row(children: [
          Icon(Icons.directions_car, color: Colors.white70, size: 18),
          SizedBox(width: 6),
          Text('Car  ·  Underground Floor',
              style: TextStyle(color: Colors.white70, fontSize: 13)),
        ])),
      Positioned(top: 50, right: 15,
        child: IconButton(
          tooltip: 'Refresh spots',
          icon: _loadingSpots
              ? const SizedBox(width: 20, height: 20,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Icon(Icons.refresh, color: Colors.white),
          onPressed: _loadingSpots ? null : () => _fetchSpots(),
        )),
    ]),
  );

  // ── Legend ────────────────────────────────────────────────
  Widget _legend() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Wrap(spacing: 12, runSpacing: 6, children: [
      _dot('Available',       colAvail),
      _dot('Parked now',      colOccupied),
      _dot('Reserved',        colReserved),
      _dot('Parked+Reserved', colOccReserved),
      _dot('Selected',        colSel),
    ]),
  );

  Widget _dot(String label, Color color) => Row(children: [
    Container(width: 20, height: 12,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
    const SizedBox(width: 5),
    Text(label, style: const TextStyle(fontSize: 11)),
  ]);

  // ── Availability badge ────────────────────────────────────
  Widget _badge() => Container(
    margin: const EdgeInsets.symmetric(horizontal: 20),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    decoration: BoxDecoration(
      color: brand.withOpacity(0.07),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: brand.withOpacity(0.18)),
    ),
    child: Row(children: [
      const Icon(Icons.local_parking, color: brand, size: 20),
      const SizedBox(width: 10),
      Text('$_availableCount of ${_spotIds.length} spots available',
          style: const TextStyle(color: brand, fontWeight: FontWeight.bold)),
    ]),
  );

  // ── Parking grid ──────────────────────────────────────────
  Widget _grid() {
    final rowA = ['A1', 'A2', 'A3'];
    final rowB = ['B1', 'B2', 'B3'];
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('PARKING LOT — GALAXY MALL',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold,
                  color: Colors.black45, letterSpacing: 1)),
          const SizedBox(height: 20),
          _lane(icon: Icons.arrow_upward, label: 'ENTRANCE', color: Colors.orange),
          const SizedBox(height: 16),
          _spotRow('SECTION A', rowA),
          const SizedBox(height: 10),
          Container(height: 28, width: double.infinity,
            decoration: BoxDecoration(
                color: Colors.grey.shade200, borderRadius: BorderRadius.circular(6)),
            child: const Center(
                child: Text('DRIVE LANE',
                    style: TextStyle(fontSize: 10, color: Colors.black38, letterSpacing: 2)))),
          const SizedBox(height: 10),
          _spotRow('SECTION B', rowB),
          const SizedBox(height: 16),
          _lane(icon: Icons.arrow_downward, label: 'EXIT', color: Colors.red),
        ]),
      ),
    );
  }

  Widget _lane({required IconData icon, required String label, required Color color}) =>
    Container(width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
      ]),
    );

  Widget _spotRow(String section, List<String> ids) => Row(children: [
    SizedBox(width: 80,
        child: Text(section,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black45))),
    ...ids.map(_spotTile),
  ]);

  Widget _spotTile(String id) {
    final status     = _getStatus(id);
    final canBook    = _canBook(id);
    final isSelected = _selectedSpotId == id;
    final nextR      = _nextRes(id);

    Color bg;
    IconData icon;
    String subLabel;

    if (isSelected) {
      bg = colSel; icon = Icons.check_circle; subLabel = 'SELECTED';
    } else {
      switch (status) {
        case 'occupied':
          bg = colOccupied; icon = Icons.directions_car; subLabel = 'PARKED';
          break;
        case 'reserved':
          bg = colReserved; icon = Icons.bookmark; subLabel = 'RESERVED';
          break;
        case 'occupied_reserved':
          bg = colOccReserved; icon = Icons.directions_car; subLabel = 'BUSY+RES';
          break;
        default:
          bg = colAvail; icon = Icons.local_parking; subLabel = '';
      }
    }

    return GestureDetector(
      onTap: () => canBook ? _onTap(id, status, nextR) : _showBlockedInfo(id, status, nextR),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 68, height: 56,
        margin: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [BoxShadow(color: colSel.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 3))]
              : [],
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(height: 2),
          Text(id, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
          if (subLabel.isNotEmpty)
            Text(subLabel, style: const TextStyle(color: Colors.white70, fontSize: 7)),
        ]),
      ),
    );
  }

  // ── Show info dialog when spot is fully blocked ────────────
  void _showBlockedInfo(String id, String status, Map<String, dynamic>? nextR) {
    String msg;
    if (status == 'reserved') {
      final end = nextR?['end'] != null
          ? _fmtTime(DateTime.parse(nextR!['end'] as String)) : '?';
      msg = 'Spot $id is reserved until $end. You can book it after that time.';
    } else {
      msg = 'Spot $id is currently occupied and cannot be booked right now.';
    }
    showDialog(context: context, builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(children: [
        const Icon(Icons.info_outline, color: Colors.orange),
        const SizedBox(width: 8),
        Text('Spot $id'),
      ]),
      content: Text(msg),
      actions: [TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('OK', style: TextStyle(color: Color(0xFF334E77))),
      )],
    ));
  }

  String _fmtTime(DateTime dt) =>
      '\${dt.hour.toString().padLeft(2,"0")}:\${dt.minute.toString().padLeft(2,"0")}';

  void _onTap(String id, String status, Map<String, dynamic>? nextR) {
    // Build status chip
    String statusLabel; Color statusColor;
    switch (status) {
      case 'occupied':
        statusLabel = '🚗 Car parked now — still bookable for later';
        statusColor = colOccupied;
        break;
      case 'occupied_reserved':
        statusLabel = '🚗 Parked now + has another reservation';
        statusColor = colOccReserved;
        break;
      default:
        statusLabel = '✅ Available';
        statusColor = Colors.green;
    }

    // Next reservation info
    String? nextInfo;
    if (nextR != null && nextR['start'] != null) {
      final start = _fmtTime(DateTime.parse(nextR['start'] as String));
      final end   = _fmtTime(DateTime.parse(nextR['end']   as String));
      nextInfo = 'Reserved: $start – $end';
    }

    showDialog(context: context, builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(children: [
        const Icon(Icons.local_parking, color: brand),
        const SizedBox(width: 8),
        Text('Spot $id', style: const TextStyle(fontWeight: FontWeight.bold)),
      ]),
      content: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(statusLabel,
              style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.w600)),
        ),
        if (nextInfo != null) ...[
          const SizedBox(height: 8),
          Row(children: [
            const Icon(Icons.schedule, size: 14, color: Colors.grey),
            const SizedBox(width: 6),
            Text(nextInfo, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ]),
        ],
        const SizedBox(height: 10),
        const Text('Galaxy Mall  ·  Underground Floor',
            style: TextStyle(color: Colors.grey, fontSize: 12)),
        if (status == 'occupied') ...[
          const SizedBox(height: 8),
          const Text(
            '⚠️  A car is parked here now. Your reservation will start at your chosen time.',
            style: TextStyle(color: Colors.orange, fontSize: 11, height: 1.4)),
        ],
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
        ElevatedButton(
          onPressed: () {
            setState(() => _selectedSpotId = id);
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(backgroundColor: brand,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
          child: const Text('Select', style: TextStyle(color: Colors.white)),
        ),
      ],
    ));
  }

  // ── Bottom button ──────────────────────────────────────────
  Widget _bottomBtn() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    child: ElevatedButton(
      onPressed: () {
        if (_selectedSpotId == null) {
          _noSpotDialog(); return;
        }
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => ReservationScreen(
            selectedSpot: _selectedSpotId!,
            vehicleType: 'Car',
            floor: 'Underground Floor',
          ),
        )).then((_) {
          setState(() => _selectedSpotId = null);
          _fetchSpots(); // إعادة تحميل الأماكن بعد الرجوع
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: _selectedSpotId != null ? brand : Colors.grey.shade400,
        minimumSize: const Size(double.infinity, 55),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      child: Text(
        _selectedSpotId != null
            ? 'Reserve Spot $_selectedSpotId  →'
            : 'Select a Spot to Continue',
        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ),
  );

  void _noSpotDialog() => showDialog(context: context, builder: (_) => AlertDialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    title: const Text('No Spot Selected ✋', style: TextStyle(fontWeight: FontWeight.bold)),
    content: const Text('Please tap an available spot first.'),
    actions: [Center(child: TextButton(
      onPressed: () => Navigator.pop(context),
      child: const Text('OK', style: TextStyle(color: brand, fontWeight: FontWeight.bold, fontSize: 16))))],
  ));
}

// ═══════════════════════════════════════════════════════════
// RESERVATION SCREEN
// Rules:
//   • Max booking = 2 hours from now
//   • Payment method must have saved details before confirming
//   • On confirm → freeze spot in UserData
// ═══════════════════════════════════════════════════════════
class ReservationScreen extends StatefulWidget {
  final String selectedSpot;
  final String vehicleType;
  final String floor;

  const ReservationScreen({
    super.key,
    required this.selectedSpot,
    required this.vehicleType,
    required this.floor,
  });

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  static const Color brand            = Color(0xFF334E77);
  static const double pricePerHour    = 30.0;  // EGP per hour
  // Booking window: user must book at most 2 hours BEFORE their desired start time
  // (i.e. they pick a future start time; we enforce startTime <= now + 2h)

  final _user = UserData();

  // Duration in half-hour slots (1 slot = 30 min)
  // Min: 1 slot (30 min), Max: 24 slots (12 hours)
  int    _slots         = 2;   // default 1 hour = 2 slots
  String _paymentMethod = 'PaySpot Wallet';

  // Start-time picker (defaults to now; can be up to 2 hours from now)
  DateTime _startTime   = DateTime.now();
  final DateTime _maxStartTime = DateTime.now().add(const Duration(hours: 2));

  int    get _selectedMinutes => _slots * 30;
  double get _total =>
      (pricePerHour / 2) * _slots;  // 15 EGP per 30-min slot
  bool get _canAfford =>
      _paymentMethod != 'PaySpot Wallet' || _user.balance >= _total;
  bool get _startTimeValid =>
      true; // no max start time restriction

  // ── Payment method sheet ──────────────────────────────────
  void _showPaymentSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(builder: (ctx, setM) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF1A1A1A),
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 40, height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey[700], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            const Text('Payment Method',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(color: Colors.white24, height: 30),
            _payOpt(setM, 'PaySpot Wallet',
                'Balance: EGP ${_user.balance.toStringAsFixed(2)}',
                Icons.account_balance_wallet),
            _payOpt(setM, 'Visa / Mastercard',
                _user.savedCard != null
                    ? _user.savedCard!.display
                    : 'Tap to add card details',
                Icons.credit_card),
            _payOpt(setM, 'Fawry',
                _user.savedFawryNum != null
                    ? 'Ref: ${_user.savedFawryNum}'
                    : 'Tap to add Fawry number',
                Icons.store),
            _payOpt(setM, 'Vodafone Cash',
                _user.savedVodafoneNum != null
                    ? _user.savedVodafoneNum!
                    : 'Tap to add mobile number',
                Icons.phone_android),
            _payOpt(setM, 'InstaPay',
                _user.savedInstaPayNum != null
                    ? _user.savedInstaPayNum!
                    : 'Tap to add InstaPay number',
                Icons.flash_on),
            const SizedBox(height: 12),
          ]),
        );
      }),
    );
  }

  Widget _payOpt(StateSetter setM, String method, String subtitle, IconData icon) {
    final bool isSel = _paymentMethod == method;
    return ListTile(
      onTap: () async {
        // If no saved details → show entry dialog first
        if (!_user.hasPaymentDetails(method)) {
          Navigator.pop(context); // close sheet
          await _collectPaymentDetails(method);
          // Only set as selected if user actually saved their details
          if (_user.hasPaymentDetails(method)) {
            setState(() => _paymentMethod = method);
          }
          // Reopen sheet so user can see updated state or pick another method
          if (mounted) _showPaymentSheet();
          return;
        }
        setM(() {});
        setState(() => _paymentMethod = method);
        Navigator.pop(context);
      },
      leading: CircleAvatar(
          backgroundColor: isSel ? brand : Colors.grey[800],
          child: Icon(icon, color: Colors.white, size: 20)),
      title: Text(method,
          style: TextStyle(color: Colors.white,
              fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
      subtitle: Text(subtitle,
          style: const TextStyle(color: Colors.white54, fontSize: 11)),
      trailing: Icon(
          isSel ? Icons.radio_button_checked : Icons.radio_button_off,
          color: isSel ? Colors.green : Colors.white38),
    );
  }

  // ── Collect payment details dialogs ───────────────────────
  Future<void> _collectPaymentDetails(String method) async {
    switch (method) {
      case 'Visa / Mastercard':
        await _cardDialog();
        break;
      case 'Vodafone Cash':
        await _phoneDialog('Vodafone Cash', 'Enter your Vodafone number',
            '+20 10X XXX XXXX', (v) => _user.savedVodafoneNum = v);
        break;
      case 'InstaPay':
        await _phoneDialog('InstaPay', 'Enter your InstaPay number',
            'Bank account / mobile number', (v) => _user.savedInstaPayNum = v);
        break;
      case 'Fawry':
        await _phoneDialog('Fawry', 'Enter your Fawry reference number',
            'Fawry reference / phone', (v) => _user.savedFawryNum = v);
        break;
    }
    setState(() {}); // refresh subtitle
  }

  Future<void> _cardDialog() async {
    final nameC   = TextEditingController();
    final numC    = TextEditingController();
    final expiryC = TextEditingController();
    final cvvC    = TextEditingController();
    String? err;
    String cardType = 'Visa';

    await showDialog(context: context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Add Card Details', style: TextStyle(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Visa',       label: Text('Visa')),
              ButtonSegment(value: 'Mastercard', label: Text('Mastercard')),
            ],
            selected: {cardType},
            onSelectionChanged: (s) => setD(() => cardType = s.first),
          ),
          const SizedBox(height: 12),
          _dlgField('Cardholder Name', nameC, TextInputType.name),
          _dlgField('Card Number (16 digits)', numC, TextInputType.number,
              fmt: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(16)]),
          _dlgField('Expiry (MM/YY)', expiryC, TextInputType.number,
              fmt: [LengthLimitingTextInputFormatter(5)]),
          _dlgField('CVV', cvvC, TextInputType.number,
              fmt: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)]),
          if (err != null) Padding(padding: const EdgeInsets.only(top: 8),
            child: Text(err!, style: const TextStyle(color: Colors.red, fontSize: 12))),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () {
              if (nameC.text.trim().isEmpty || numC.text.length < 16 ||
                  expiryC.text.length < 5   || cvvC.text.length < 3) {
                setD(() => err = 'Please fill all fields correctly');
                return;
              }
              _user.savedCard = SavedCard(
                holderName: nameC.text.trim(),
                last4: numC.text.substring(12),
                expiry: expiryC.text,
                type: cardType,
              );
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: brand,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            child: const Text('Save Card', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ));
    nameC.dispose(); numC.dispose(); expiryC.dispose(); cvvC.dispose();
  }

  Future<void> _phoneDialog(String title, String hint, String hintText,
      void Function(String) onSave) async {
    final ctrl = TextEditingController();
    String? err;

    await showDialog(context: context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Add $title Details', style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(hint, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 12),
          TextField(
            controller: ctrl,
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+\- ]'))],
            decoration: InputDecoration(
              hintText: hintText,
              errorText: err,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: brand, width: 2)),
            ),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () {
              final v = ctrl.text.trim();
              if (v.length < 6) { setD(() => err = 'Enter a valid number'); return; }
              onSave(v);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: brand,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ));
    ctrl.dispose();
  }

  TextField _dlgField(String label, TextEditingController ctrl, TextInputType kt,
      {List<TextInputFormatter>? fmt}) =>
    TextField(
      controller: ctrl, keyboardType: kt, inputFormatters: fmt,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: brand, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );

  // ── Confirm reservation ───────────────────────────────────
  bool _confirming = false;

  Future<void> _confirmReservation() async {
    if (_confirming) return;

    // 1. Check payment details
    if (!_user.hasPaymentDetails(_paymentMethod)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Please add your $_paymentMethod details first.'),
        backgroundColor: Colors.orange, behavior: SnackBarBehavior.floating));
      _showPaymentSheet();
      return;
    }

    // 2. Check wallet balance
    if (_paymentMethod == 'PaySpot Wallet' && !_canAfford) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Insufficient PaySpot balance.'),
        backgroundColor: Colors.red, behavior: SnackBarBehavior.floating));
      return;
    }

    setState(() => _confirming = true);

    // 3. Call API
    final res = await ApiService().createReservation(
      spotId:        widget.selectedSpot,
      slots:         _slots,
      paymentMethod: _paymentMethod,
      vehicleType:   widget.vehicleType,
      startTime:     _startTime,
    );

    if (!mounted) return;
    setState(() => _confirming = false);

    if (res['success'] == true) {
      final r = res['reservation'] as Map<String, dynamic>;

      // Update local UserData
      _user.freezeSpot(widget.selectedSpot);
      if (_paymentMethod == 'PaySpot Wallet') _user.balance -= _total;
      _user.activeReservation = ActiveReservation(
        spot:            widget.selectedSpot,
        floor:           widget.floor,
        location:        'Galaxy Mall',
        vehicleType:     widget.vehicleType,
        durationMinutes: _slots * 30,
        startTime:       _startTime,
        totalPaid:       _total,
        paymentMethod:   _paymentMethod,
      );
      ReservationStorage.save(_user.activeReservation!); // persist across restarts

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => SuccessReservationScreen(
          location: 'Galaxy Mall', floor: widget.floor,
          slot: widget.selectedSpot, type: widget.vehicleType,
        )),
        (r) => r.isFirst,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(res['error'] ?? 'Booking failed. Please try again.'),
        backgroundColor: Colors.red, behavior: SnackBarBehavior.floating));
    }
  }

  // ── Build ─────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: brand, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Navigator.pop(context)),
        title: const Text('Reservation',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(24))),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 160),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // ── Spot card ──
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: brand, borderRadius: BorderRadius.circular(20)),
            child: Row(children: [
              const Icon(Icons.directions_car, color: Colors.white, size: 38),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.selectedSpot,
                    style: const TextStyle(color: Colors.white, fontSize: 28,
                        fontWeight: FontWeight.bold)),
                Text('${widget.vehicleType}  ·  ${widget.floor}',
                    style: const TextStyle(color: Colors.white70, fontSize: 13)),
                const Text('Galaxy Mall',
                    style: TextStyle(color: Colors.white54, fontSize: 12)),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(20)),
                child: const Text('SELECTED',
                    style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ]),
          ),

          const SizedBox(height: 24),

          // ── Booking window notice ──
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.shade50, borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: const Row(children: [
              Icon(Icons.info_outline, color: Colors.orange, size: 18),
              SizedBox(width: 10),
              Expanded(child: Text(
                'Choose your start time and duration. '
                'Extension (+30 min / EGP 20) can be done any time except the last 15 minutes.',
                style: TextStyle(fontSize: 12, color: Colors.orange, height: 1.4))),
            ]),
          ),

          const SizedBox(height: 24),

          // ── Start time picker ──
          const Text('Start Time',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () async {
              final now = DateTime.now();
              final picked = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.fromDateTime(_startTime),
                builder: (ctx, child) => Theme(
                  data: Theme.of(ctx).copyWith(
                      colorScheme: const ColorScheme.light(primary: brand)),
                  child: child!,
                ),
              );
              if (picked == null) return;
              final candidate = DateTime(now.year, now.month, now.day,
                  picked.hour, picked.minute);
              // Must be in range [now, now+2h]
              if (candidate.isBefore(now)) {
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Start time cannot be in the past.'),
                  backgroundColor: Colors.red, behavior: SnackBarBehavior.floating));
                return;
              }
// No max advance booking restriction
              setState(() => _startTime = candidate);
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(children: [
                const Icon(Icons.access_time, color: brand),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    '${_startTime.hour.toString().padLeft(2,'0')}:${_startTime.minute.toString().padLeft(2,'0')}',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: brand)),
                  Text(
                    _startTime.difference(DateTime.now()).inMinutes <= 1
                        ? 'Starting now'
                        : 'In ${_startTime.difference(DateTime.now()).inMinutes} minutes',
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ])),
                const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              ]),
            ),
          ),

          const SizedBox(height: 20),

          // ── Duration picker (30-min slots) ──
          const Text('Select Duration',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade200),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                IconButton(
                  onPressed: _slots > 1 ? () => setState(() => _slots--) : null,
                  icon: const Icon(Icons.remove_circle_outline, size: 30),
                  color: _slots > 1 ? brand : Colors.grey.shade300,
                ),
                const SizedBox(width: 20),
                Column(children: [
                  Text(
                    _selectedMinutes >= 60
                        ? '${_selectedMinutes ~/ 60}h${_selectedMinutes % 60 > 0 ? ' ${_selectedMinutes % 60}m' : ''}'
                        : '${_selectedMinutes}m',
                    style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: brand)),
                  const Text('duration', style: TextStyle(color: Colors.grey, fontSize: 13)),
                ]),
                const SizedBox(width: 20),
                IconButton(
                  onPressed: _slots < 24 ? () => setState(() => _slots++) : null,
                  icon: const Icon(Icons.add_circle_outline, size: 30),
                  color: _slots < 24 ? brand : Colors.grey.shade300,
                ),
              ]),
              const SizedBox(height: 12),
              // Quick-pick chips
              Wrap(spacing: 8, runSpacing: 8, children: [
                _chip('30m', 1),
                _chip('1h',  2),
                _chip('2h',  4),
                _chip('3h',  6),
                _chip('6h',  12),
                _chip('12h', 24),
              ]),
              if (_slots == 24)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('Maximum duration reached (12 hours)',
                      style: TextStyle(color: Colors.orange, fontSize: 12)),
                ),
            ]),
          ),

          const SizedBox(height: 24),

          // ── Price summary ──
          const Text('Payment Summary',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: brand.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: brand.withOpacity(0.12)),
            ),
            child: Column(children: [
              _row('Price per 30 min', 'EGP ${(pricePerHour / 2).toStringAsFixed(2)}'),
              _row('Duration', '${_selectedMinutes}min (${_slots} × 30 min)'),
              const Divider(),
              _row('Total', 'EGP ${_total.toStringAsFixed(2)}', bold: true),
              if (_paymentMethod == 'PaySpot Wallet') ...[
                const Divider(),
                _row('Your Balance', 'EGP ${_user.balance.toStringAsFixed(2)}',
                    color: _canAfford ? Colors.green : Colors.red),
              ],
            ]),
          ),

          const SizedBox(height: 24),

          // ── Payment method ──
          const Text('Payment Method',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _showPaymentSheet,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(
                    color: _user.hasPaymentDetails(_paymentMethod)
                        ? Colors.grey.shade300
                        : Colors.orange),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(children: [
                Icon(Icons.payment,
                    color: _user.hasPaymentDetails(_paymentMethod) ? brand : Colors.orange),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_paymentMethod,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  if (!_user.hasPaymentDetails(_paymentMethod))
                    const Text('⚠️  Tap to add payment details',
                        style: TextStyle(color: Colors.orange, fontSize: 11)),
                ])),
                const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              ]),
            ),
          ),

          if (!_canAfford)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                '⚠️  Insufficient balance — please top up or choose another method.',
                style: TextStyle(color: Colors.red, fontSize: 12)),
            ),
        ]),
      ),

      // ── Bottom confirm sheet ──
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Total', style: TextStyle(color: Colors.white60, fontSize: 12)),
              Text('EGP ${_total.toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.white, fontSize: 22,
                      fontWeight: FontWeight.bold)),
            ])),
            Text(_paymentMethod, style: const TextStyle(color: Colors.white54, fontSize: 11)),
          ]),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: _confirmReservation,
              style: ElevatedButton.styleFrom(
                backgroundColor: (_canAfford && _user.hasPaymentDetails(_paymentMethod))
                    ? brand : Colors.grey,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              ),
              child: _confirming
                  ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Confirm Reservation', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _chip(String label, int slotVal) => ChoiceChip(
    label: Text(label),
    selected: _slots == slotVal,
    onSelected: (_) => setState(() => _slots = slotVal),
    selectedColor: brand,
    labelStyle: TextStyle(
        color: _slots == slotVal ? Colors.white : Colors.black,
        fontWeight: FontWeight.bold),
  );


  Widget _row(String label, String val, {bool bold = false, Color? color}) =>
    Padding(padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label,
            style: TextStyle(color: Colors.black54,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
        Text(val,
            style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                color: color ?? (bold ? Colors.black : Colors.black87),
                fontSize: bold ? 16 : 14)),
      ]),
    );
}
