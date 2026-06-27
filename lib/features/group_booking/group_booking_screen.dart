import 'package:flutter/material.dart';
import 'package:smart_parking/core/utils/user_data.dart';
import 'package:smart_parking/core/services/api_service.dart';

// ═══════════════════════════════════════════════════════════
// GROUP BOOKING SCREEN
// ═══════════════════════════════════════════════════════════
class GroupBookingScreen extends StatefulWidget {
  const GroupBookingScreen({super.key});
  @override
  State<GroupBookingScreen> createState() => _GroupBookingScreenState();
}

class _GroupBookingScreenState extends State<GroupBookingScreen> {
  static const Color brand      = Color(0xFF334E77);
  static const double priceSlot = 15.0;

  final _api  = ApiService();
  final _user = UserData();

  final List<String> _allSpots = ['A1', 'A2', 'A3', 'B1', 'B2', 'B3'];
  final List<_GroupMember> _members = [];

  int    _slots     = 2;
  String _payMethod = 'PaySpot Wallet';
  bool   _loading   = false;

  String? _selectedDate;
  String? _selectedTime;
  String? _creatorSpot;

  double get _pricePerPerson => _slots * priceSlot;
  double get _totalPrice     => _pricePerPerson * (_members.length + 1);
  int    get _totalPeople    => _members.length + 1;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = '${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}';
    _selectedTime = '${now.hour.toString().padLeft(2,'0')}:${now.minute.toString().padLeft(2,'0')}';
  }

  void _addMember() {
    if (_members.length >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Maximum 5 additional members per group booking'),
          backgroundColor: Colors.orange, behavior: SnackBarBehavior.floating));
      return;
    }
    showDialog(context: context, builder: (_) {
      final usernameCtrl = TextEditingController();
      String? selectedSpot;
      String? err;
      return StatefulBuilder(builder: (ctx, setD) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Add Member', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: usernameCtrl,
            decoration: InputDecoration(errorText: err,
                labelText: 'Username or phone',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.person)),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: selectedSpot,
            decoration: InputDecoration(labelText: 'Assign Spot',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
            items: _availableSpots().map((s) =>
                DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (v) => setD(() => selectedSpot = v),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () {
              if (usernameCtrl.text.trim().isEmpty) {
                setD(() => err = 'Enter username or phone'); return;
              }
              setState(() => _members.add(_GroupMember(
                username: usernameCtrl.text.trim(),
                spotId: selectedSpot,
              )));
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: brand,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            child: const Text('Add', style: TextStyle(color: Colors.white)),
          ),
        ],
      ));
    });
  }

  List<String> _availableSpots() {
    final usedSpots = <String>{};
    if (_creatorSpot != null) usedSpots.add(_creatorSpot!);
    for (final m in _members) if (m.spotId != null) usedSpots.add(m.spotId!);
    return _allSpots.where((s) => !usedSpots.contains(s)).toList();
  }

  Future<void> _confirmBooking() async {
    if (_creatorSpot == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please select your spot'),
          backgroundColor: Colors.orange, behavior: SnackBarBehavior.floating));
      return;
    }
    if (_payMethod == 'PaySpot Wallet' && _user.balance < _pricePerPerson) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Insufficient balance. Need EGP ${_pricePerPerson.toStringAsFixed(2)}'),
          backgroundColor: Colors.red, behavior: SnackBarBehavior.floating));
      return;
    }

    setState(() => _loading = true);

    final res = await _api.createGroupBooking(
      location: 'Galaxy Mall',
      date: _selectedDate!,
      startTime: _selectedTime!,
      slots: _slots,
      paymentMethod: _payMethod,
      creatorSpotId: _creatorSpot,
      members: _members.map((m) => {
        'username': m.username,
        if (m.spotId != null) 'spot_id': m.spotId!,
      }).toList(),
    );

    setState(() => _loading = false);
    if (!mounted) return;

    if (res['success'] == true) {
      if (_payMethod == 'PaySpot Wallet') _user.balance -= _pricePerPerson;
      if (_creatorSpot != null) _user.freezeSpot(_creatorSpot!);

      Navigator.push(context, MaterialPageRoute(
          builder: (_) => _BookingSuccessScreen(
            members: _totalPeople,
            spot: _creatorSpot!,
            duration: '$_slots × 30 min',
            totalPaid: _pricePerPerson,
          )));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(res['error'] ?? 'Booking failed'),
          backgroundColor: Colors.red, behavior: SnackBarBehavior.floating));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: brand, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Navigator.pop(context)),
        title: const Text('Group Booking', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          _card(child: Row(children: [
            Container(padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: brand, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.location_on, color: Colors.white)),
            const SizedBox(width: 14),
            const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Galaxy Mall', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text('Underground Floor · EGP 15/30min/person',
                  style: TextStyle(color: Colors.grey, fontSize: 12)),
            ]),
          ])),

          const SizedBox(height: 16),

          Row(children: [
            Expanded(child: _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Date', style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(context: context,
                      initialDate: DateTime.now(), firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                      builder: (ctx, child) => Theme(
                          data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: brand)),
                          child: child!));
                  if (picked != null) setState(() =>
                  _selectedDate = '${picked.year}-${picked.month.toString().padLeft(2,'0')}-${picked.day.toString().padLeft(2,'0')}');
                },
                child: Row(children: [
                  const Icon(Icons.calendar_today, color: brand, size: 16),
                  const SizedBox(width: 8),
                  Text(_selectedDate ?? 'Pick date',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ]),
              ),
            ]))),
            const SizedBox(width: 12),
            Expanded(child: _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Time', style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: () async {
                  final picked = await showTimePicker(context: context,
                      initialTime: TimeOfDay.now(),
                      builder: (ctx, child) => Theme(
                          data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: brand)),
                          child: child!));
                  if (picked != null) setState(() =>
                  _selectedTime = '${picked.hour.toString().padLeft(2,'0')}:${picked.minute.toString().padLeft(2,'0')}');
                },
                child: Row(children: [
                  const Icon(Icons.access_time, color: brand, size: 16),
                  const SizedBox(width: 8),
                  Text(_selectedTime ?? 'Pick time',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ]),
              ),
            ]))),
          ]),

          const SizedBox(height: 16),

          _label('Duration'),
          _card(child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _circBtn(Icons.remove, () { if (_slots > 1) setState(() => _slots--); }),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(children: [
                    Text('${_slots * 30} min',
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: brand)),
                    const Text('duration', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ])),
              _circBtn(Icons.add, () => setState(() => _slots++)),
            ]),
            const SizedBox(height: 12),
            Wrap(spacing: 8, children: [1,2,4,6].map((s) => ChoiceChip(
              label: Text('${s*30}m'), selected: _slots == s,
              onSelected: (_) => setState(() => _slots = s),
              selectedColor: brand,
              labelStyle: TextStyle(color: _slots == s ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold),
            )).toList()),
          ])),

          const SizedBox(height: 16),

          _label('Your Spot'),
          _card(child: DropdownButtonFormField<String>(
            value: _creatorSpot,
            decoration: const InputDecoration(
                labelText: 'Select your spot',
                border: InputBorder.none, isDense: true,
                prefixIcon: Icon(Icons.local_parking, color: brand)),
            items: _allSpots.map((s) => DropdownMenuItem(
                value: s, child: Text(s))).toList(),
            onChanged: (v) => setState(() => _creatorSpot = v),
          )),

          const SizedBox(height: 16),

          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _label('Members ($_totalPeople people)'),
            TextButton.icon(
                onPressed: _addMember,
                icon: const Icon(Icons.person_add, size: 18),
                label: const Text('Add'),
                style: TextButton.styleFrom(foregroundColor: brand)),
          ]),

          _memberTile(name: _user.name.isEmpty ? 'You (Creator)' : '${_user.name} (You)',
              spot: _creatorSpot ?? 'Not selected', isCreator: true),

          ..._members.asMap().entries.map((e) => _memberTile(
            name: e.value.username,
            spot: e.value.spotId ?? 'No spot',
            onRemove: () => setState(() => _members.removeAt(e.key)),
          )),

          const SizedBox(height: 16),

          _card(child: Column(children: [
            _row('Duration', '${_slots * 30} min'),
            _row('Price per person', 'EGP ${_pricePerPerson.toStringAsFixed(2)}'),
            _row('Total people', '$_totalPeople'),
            const Divider(),
            _row('Your share', 'EGP ${_pricePerPerson.toStringAsFixed(2)}', bold: true),
            _row('Total booking', 'EGP ${_totalPrice.toStringAsFixed(2)}', color: brand),
          ])),

          const SizedBox(height: 16),

          _label('Payment (Your Share)'),
          GestureDetector(
            onTap: _showPaymentSheet,
            child: _card(child: Row(children: [
              const Icon(Icons.payment, color: brand),
              const SizedBox(width: 12),
              Expanded(child: Text(_payMethod,
                  style: const TextStyle(fontWeight: FontWeight.bold))),
              if (_payMethod == 'PaySpot Wallet')
                Text('EGP ${_user.balance.toStringAsFixed(2)}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
            ])),
          ),

          const SizedBox(height: 30),

          SizedBox(width: double.infinity, height: 54,
            child: ElevatedButton(
              onPressed: _loading ? null : _confirmBooking,
              style: ElevatedButton.styleFrom(backgroundColor: brand,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28))),
              child: _loading
                  ? const SizedBox(height: 22, width: 22,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text('Confirm Group Booking · EGP ${_pricePerPerson.toStringAsFixed(0)}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
            ),
          ),
          const SizedBox(height: 30),
        ]),
      ),
    );
  }

  void _showPaymentSheet() {
    showModalBottomSheet(context: context, backgroundColor: Colors.transparent,
        builder: (_) => StatefulBuilder(builder: (ctx, setM) => Container(
          decoration: const BoxDecoration(color: Color(0xFF1A1A1A),
              borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Payment Method', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(color: Colors.white24, height: 20),
            ..._buildPayOpts(setM),
          ]),
        )));
  }

  List<Widget> _buildPayOpts(StateSetter setM) => [
    'PaySpot Wallet', 'Visa / Mastercard', 'Fawry', 'Vodafone Cash', 'InstaPay'
  ].map((m) {
    final isSel = _payMethod == m;
    return ListTile(
      onTap: () { setState(() => _payMethod = m); setM(() {}); Navigator.pop(context); },
      leading: CircleAvatar(backgroundColor: isSel ? brand : Colors.grey[800],
          child: Icon(_methodIcon(m), color: Colors.white, size: 18)),
      title: Text(m, style: TextStyle(color: Colors.white,
          fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
      trailing: Icon(isSel ? Icons.radio_button_checked : Icons.radio_button_off,
          color: isSel ? Colors.green : Colors.white38),
    );
  }).toList();

  IconData _methodIcon(String m) {
    switch (m) {
      case 'Visa / Mastercard': return Icons.credit_card;
      case 'Vodafone Cash':     return Icons.phone_android;
      case 'InstaPay':          return Icons.flash_on;
      case 'Fawry':             return Icons.store;
      default:                  return Icons.account_balance_wallet;
    }
  }

  Widget _card({required Widget child}) => Container(
      padding: const EdgeInsets.all(16), margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
          boxShadow: [const BoxShadow(color: Color(0x0A000000), blurRadius: 10)]),
      child: child);

  Widget _label(String t) => Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(t, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)));

  Widget _row(String l, String v, {bool bold = false, Color? color}) =>
      Padding(padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(l, style: TextStyle(color: Colors.grey, fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
            Text(v, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                color: color ?? (bold ? Colors.black : Colors.black87))),
          ]));

  Widget _circBtn(IconData icon, VoidCallback onTap) => GestureDetector(
      onTap: onTap,
      child: Container(width: 36, height: 36,
          decoration: const BoxDecoration(color: Color(0x1A334E77), shape: BoxShape.circle),
          child: Icon(icon, color: brand, size: 20)));

  Widget _memberTile({required String name, required String spot,
    bool isCreator = false, VoidCallback? onRemove}) =>
      Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
            color: isCreator ? const Color(0x0F334E77) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade200)),
        child: Row(children: [
          CircleAvatar(radius: 18,
              backgroundColor: isCreator ? brand : Colors.grey.shade200,
              child: Icon(Icons.person, color: isCreator ? Colors.white : Colors.grey, size: 18)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            Text('Spot: $spot', style: const TextStyle(color: Colors.grey, fontSize: 11)),
          ])),
          if (onRemove != null)
            IconButton(onPressed: onRemove, icon: const Icon(Icons.close, color: Colors.red, size: 18)),
        ]),
      );
}

class _GroupMember {
  final String username;
  final String? spotId;
  const _GroupMember({required this.username, this.spotId});
}

class _BookingSuccessScreen extends StatelessWidget {
  final int    members;
  final String spot;
  final String duration;
  final double totalPaid;

  const _BookingSuccessScreen({
    required this.members, required this.spot,
    required this.duration, required this.totalPaid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF334E77),
      body: Center(child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const CircleAvatar(radius: 60, backgroundColor: Colors.white,
              child: Icon(Icons.groups, color: Color(0xFF334E77), size: 70)),
          const SizedBox(height: 30),
          const Text('Group Booking Confirmed!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Container(padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Color(0x1AFFFFFF),
                  borderRadius: BorderRadius.circular(20)),
              child: Column(children: [
                _r('Your Spot', spot),
                _r('Duration', duration),
                _r('Total People', '$members'),
                _r('Your Share', 'EGP ${totalPaid.toStringAsFixed(2)}'),
              ])),
          const SizedBox(height: 40),
          SizedBox(width: 240, height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
                child: const Text('Back to Home',
                    style: TextStyle(color: Color(0xFF334E77), fontWeight: FontWeight.bold)),
              )),
        ]),
      )),
    );
  }

  Widget _r(String l, String v) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(l, style: const TextStyle(color: Colors.white60, fontSize: 13)),
        Text(v, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ]));
}