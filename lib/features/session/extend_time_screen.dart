import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smart_parking/core/utils/user_data.dart';
import 'package:smart_parking/core/utils/reservation_storage.dart';

class ExtendTimeScreen extends StatefulWidget {
  final ActiveReservation reservation;
  const ExtendTimeScreen({super.key, required this.reservation});
  @override
  State<ExtendTimeScreen> createState() => _ExtendTimeScreenState();
}

class _ExtendTimeScreenState extends State<ExtendTimeScreen> {
  static const Color brand       = Color(0xFF334E77);
  static const double priceBlock = 20.0; // 20 EGP per 30 min block

  final _user = UserData();
  int    _blocks        = 1;
  String _payMethod     = ''; // will be set in initState
  bool   _showPayPicker = false;

  int    get _addedMin => _blocks * 30;
  double get _cost     => _blocks * priceBlock;

  DateTime get _newExpiry => widget.reservation.startTime
      .add(Duration(minutes: widget.reservation.durationMinutes + _addedMin));

  String _fmtTime(DateTime dt) =>
      '${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}';

  bool get _canAffordWithMethod {
    if (_payMethod == 'PaySpot Wallet') return _user.balance >= _cost;
    return _user.hasPaymentDetails(_payMethod);
  }

  @override
  void initState() {
    super.initState();
    _payMethod = widget.reservation.paymentMethod;
    // If original method is PaySpot and balance insufficient → prompt to change
    if (_payMethod == 'PaySpot Wallet' && _user.balance < _cost) {
      _showPayPicker = true;
    }
  }

  // ── Payment picker sheet ──────────────────────────────────
  void _openPayPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(builder: (ctx, setM) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF1A1A1A),
            borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(color: Colors.grey[700],
                    borderRadius: BorderRadius.circular(2))),
            const Text('Pay With', style: TextStyle(color: Colors.white, fontSize: 18,
                fontWeight: FontWeight.bold)),
            const Divider(color: Colors.white24, height: 24),
            _payOpt(setM, 'PaySpot Wallet',
                subtitle: 'Balance: EGP ${_user.balance.toStringAsFixed(2)}',
                icon: Icons.account_balance_wallet,
                available: _user.balance >= _cost),
            _payOpt(setM, 'Visa / Mastercard',
                subtitle: _user.savedCard != null ? _user.savedCard!.display : 'Add card',
                icon: Icons.credit_card, available: true),
            _payOpt(setM, 'Fawry',
                subtitle: _user.savedFawryNum ?? 'Add Fawry number',
                icon: Icons.store, available: true),
            _payOpt(setM, 'Vodafone Cash',
                subtitle: _user.savedVodafoneNum ?? 'Add number',
                icon: Icons.phone_android, available: true),
            _payOpt(setM, 'InstaPay',
                subtitle: _user.savedInstaPayNum ?? 'Add number',
                icon: Icons.flash_on, available: true),
            const SizedBox(height: 12),
          ]),
        );
      }),
    );
  }

  Widget _payOpt(StateSetter setM, String method,
      {required String subtitle, required IconData icon, required bool available}) {
    final bool isSel = _payMethod == method;
    return ListTile(
      onTap: () async {
        // If needs details and not saved → collect first
        if (method != 'PaySpot Wallet' && !_user.hasPaymentDetails(method)) {
          Navigator.pop(context);
          await _collectDetails(method);
          if (_user.hasPaymentDetails(method)) {
            setState(() { _payMethod = method; _showPayPicker = false; });
          }
          if (mounted) _openPayPicker();
          return;
        }
        setState(() { _payMethod = method; _showPayPicker = false; });
        setM(() {});
        Navigator.pop(context);
      },
      leading: CircleAvatar(
          backgroundColor: isSel ? brand : Colors.grey[800],
          child: Icon(icon, color: Colors.white, size: 20)),
      title: Text(method, style: TextStyle(color: Colors.white,
          fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 11)),
      trailing: Icon(isSel ? Icons.radio_button_checked : Icons.radio_button_off,
          color: isSel ? Colors.green : Colors.white38),
    );
  }

  Future<void> _collectDetails(String method) async {
    if (method == 'Visa / Mastercard') {
      await _cardDialog();
    } else {
      await _phoneDialog(method);
    }
    setState(() {});
  }

  Future<void> _cardDialog() async {
    final nameC = TextEditingController();
    final numC  = TextEditingController();
    final expC  = TextEditingController();
    final cvvC  = TextEditingController();
    String? err;
    String type = 'Visa';

    await showDialog(context: context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Add Card', style: TextStyle(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          SegmentedButton<String>(
            segments: const [ButtonSegment(value:'Visa',label:Text('Visa')),
                             ButtonSegment(value:'Mastercard',label:Text('Mastercard'))],
            selected: {type},
            onSelectionChanged: (s) => setD(() => type = s.first),
          ),
          const SizedBox(height: 12),
          _dlgField('Cardholder Name', nameC, TextInputType.name),
          _dlgField('Card Number', numC, TextInputType.number,
              fmt: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(16)]),
          _dlgField('Expiry MM/YY', expC, TextInputType.number,
              fmt: [LengthLimitingTextInputFormatter(5)]),
          _dlgField('CVV', cvvC, TextInputType.number,
              fmt: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)]),
          if (err != null) Text(err!, style: const TextStyle(color: Colors.red, fontSize: 12)),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () {
              if (nameC.text.isEmpty || numC.text.length < 16 || expC.text.length < 5 || cvvC.text.length < 3) {
                setD(() => err = 'Please fill all fields');
                return;
              }
              _user.savedCard = SavedCard(holderName: nameC.text.trim(),
                  last4: numC.text.substring(12), expiry: expC.text, type: type);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: brand,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ));
  }

  Future<void> _phoneDialog(String method) async {
    final ctrl = TextEditingController();
    String? err;
    await showDialog(context: context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Add $method', style: const TextStyle(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.phone,
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+\- ]'))],
          decoration: InputDecoration(
            hintText: 'Enter number', errorText: err,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: brand, width: 2)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.trim().length < 6) { setD(() => err = 'Enter a valid number'); return; }
              if (method == 'Vodafone Cash') _user.savedVodafoneNum = ctrl.text.trim();
              else if (method == 'InstaPay')  _user.savedInstaPayNum = ctrl.text.trim();
              else if (method == 'Fawry')     _user.savedFawryNum    = ctrl.text.trim();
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
      decoration: InputDecoration(labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: brand, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
    );

  // ── Confirm extend ────────────────────────────────────────
  void _confirmExtend() {
    if (_payMethod == 'PaySpot Wallet' && _user.balance < _cost) {
      setState(() => _showPayPicker = true);
      _openPayPicker();
      return;
    }
    if (_payMethod != 'PaySpot Wallet' && !_user.hasPaymentDetails(_payMethod)) {
      _openPayPicker(); return;
    }
    if (_payMethod == 'PaySpot Wallet') _user.balance -= _cost;

    _user.activeReservation = ActiveReservation(
      spot:            widget.reservation.spot,
      floor:           widget.reservation.floor,
      location:        widget.reservation.location,
      vehicleType:     widget.reservation.vehicleType,
      durationMinutes: widget.reservation.durationMinutes + _addedMin,
      startTime:       widget.reservation.startTime,
      totalPaid:       widget.reservation.totalPaid + _cost,
      paymentMethod:   _payMethod,
    );
      ReservationStorage.save(_user.activeReservation!); // persist

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('✓  Extended by $_addedMin min until ${_fmtTime(_newExpiry)}'),
      backgroundColor: Colors.green, behavior: SnackBarBehavior.floating));
  }

  // ── Build ─────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final bool walletLow = _payMethod == 'PaySpot Wallet' && _user.balance < _cost;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0, toolbarHeight: 70,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: brand, size: 20),
            onPressed: () => Navigator.pop(context)),
        centerTitle: true,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 8),
          decoration: BoxDecoration(color: brand, borderRadius: BorderRadius.circular(30)),
          child: const Text('EXTEND SESSION',
              style: TextStyle(color: Colors.white, fontSize: 14,
                  fontWeight: FontWeight.bold, letterSpacing: 1.1)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(children: [

          // ── Active session info ──
          _neumCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('ACTIVE SESSION',
                style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(widget.reservation.location,
                style: const TextStyle(color: Color(0xFF3B5998), fontSize: 20,
                    fontWeight: FontWeight.bold)),
            const Divider(height: 20),
            Row(children: [
              const Icon(Icons.timer_outlined, color: Colors.orange, size: 18),
              const SizedBox(width: 8),
              Text('${widget.reservation.remaining.inMinutes} min remaining',
                  style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
              const Spacer(),
              Text('Spot: ${widget.reservation.spot}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ]),
          ])),

          const SizedBox(height: 20),

          // ── Blocks picker ──
          const Align(alignment: Alignment.centerLeft,
            child: Text('Add Time', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
          const SizedBox(height: 12),
          _blockTile(1, '+30 Min', 'EGP 20'),
          const SizedBox(height: 10),
          _blockTile(2, '+60 Min', 'EGP 40'),
          const SizedBox(height: 10),
          _blockTile(3, '+90 Min', 'EGP 60'),
          const SizedBox(height: 10),
          // Custom blocks
          _neumCard(child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Custom', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            Row(children: [
              _circBtn(Icons.remove, () { if (_blocks > 1) setState(() => _blocks--); }),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('${_addedMin}m',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: brand))),
              _circBtn(Icons.add, () => setState(() => _blocks++)),
            ]),
          ])),

          const SizedBox(height: 20),

          // ── Summary ──
          _neumCard(child: Column(children: [
            _srow('New Expiry', _fmtTime(_newExpiry), Colors.grey, const Color(0xFF2D3E50)),
            const SizedBox(height: 10),
            const Divider(),
            const SizedBox(height: 10),
            _srow('Total Cost', 'EGP ${_cost.toStringAsFixed(0)}',
                Colors.grey, const Color(0xFF2563EB)),
          ])),

          const SizedBox(height: 16),

          // ── Payment method selector ──
          GestureDetector(
            onTap: _openPayPicker,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(16),
                border: Border.all(color: walletLow ? Colors.red : Colors.grey.shade200)),
              child: Row(children: [
                Icon(Icons.payment, color: walletLow ? Colors.red : brand),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_payMethod,
                      style: TextStyle(fontWeight: FontWeight.bold,
                          color: walletLow ? Colors.red : Colors.black)),
                  if (_payMethod == 'PaySpot Wallet')
                    Text('Balance: EGP ${_user.balance.toStringAsFixed(2)}',
                        style: TextStyle(fontSize: 11,
                            color: walletLow ? Colors.red : Colors.green)),
                  if (walletLow)
                    const Text('⚠️  Insufficient — tap to change payment method',
                        style: TextStyle(fontSize: 11, color: Colors.red)),
                ])),
                const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              ]),
            ),
          ),

          const SizedBox(height: 28),

          // ── Confirm button ──
          SizedBox(width: double.infinity, height: 55,
            child: ElevatedButton(
              onPressed: _confirmExtend,
              style: ElevatedButton.styleFrom(
                backgroundColor: brand,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                elevation: 4),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text('Confirm & Pay',
                    style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
                const SizedBox(width: 12),
                const Icon(Icons.arrow_forward, color: Colors.white, size: 20),
              ]),
            ),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _neumCard({required Widget child}) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: const Color(0xFFF0F4F8), borderRadius: BorderRadius.circular(20),
      boxShadow: [
        const BoxShadow(color: Colors.white, offset: Offset(-5, -5), blurRadius: 10),
        BoxShadow(color: Colors.black.withOpacity(0.1), offset: const Offset(5, 5), blurRadius: 10),
      ],
    ),
    child: child);

  Widget _blockTile(int val, String label, String price) {
    final bool sel = _blocks == val;
    return GestureDetector(
      onTap: () => setState(() => _blocks = val),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: sel ? brand : const Color(0xFFF0F4F8),
          borderRadius: BorderRadius.circular(18),
          boxShadow: sel
              ? [BoxShadow(color: brand.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))]
              : [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(4, 4)),
                 const BoxShadow(color: Colors.white, blurRadius: 8, offset: Offset(-4, -4))],
        ),
        child: Row(children: [
          Icon(sel ? Icons.check_circle : Icons.radio_button_off,
              color: sel ? Colors.white : Colors.grey),
          const SizedBox(width: 14),
          Text(label, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,
              color: sel ? Colors.white : Colors.black87)),
          const Spacer(),
          Text(price, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold,
              color: sel ? Colors.white70 : const Color(0xFF2563EB))),
        ]),
      ),
    );
  }

  Widget _circBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(width: 36, height: 36,
      decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)]),
      child: Icon(icon, color: brand, size: 20)));

  Widget _srow(String l, String v, Color lc, Color vc) =>
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(l, style: TextStyle(color: lc, fontSize: 13)),
      Text(v, style: TextStyle(color: vc, fontSize: 16, fontWeight: FontWeight.bold)),
    ]);
}
