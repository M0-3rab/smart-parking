import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smart_parking/core/services/api_service.dart';
import 'package:smart_parking/core/utils/user_data.dart';

class TopUpScreen extends StatefulWidget {
  const TopUpScreen({super.key});
  @override
  State<TopUpScreen> createState() => _TopUpScreenState();
}

class _TopUpScreenState extends State<TopUpScreen> {
  static const Color brand = Color(0xFF334E77);

  final _amountCtrl = TextEditingController();
  final _user       = UserData();
  final _api        = ApiService();

  String  _payMethod   = 'Visa / Mastercard';
  bool    _loading     = false;
  String? _amountError;

  // Quick-pick amounts
  final List<int> _quickAmounts = [50, 100, 200, 500, 1000];

  @override
  void dispose() { _amountCtrl.dispose(); super.dispose(); }

  // ── Payment method has saved details? ────────────────────
  bool _hasDetails(String method) => _user.hasPaymentDetails(method);

  String _methodSubtitle(String method) {
    switch (method) {
      case 'PaySpot Wallet':    return 'Balance: EGP ${_user.balance.toStringAsFixed(2)}';
      case 'Visa / Mastercard': return _user.savedCard != null ? _user.savedCard!.display : 'Add card';
      case 'Vodafone Cash':     return _user.savedVodafoneNum != null ? 'Transfer to: ${_user.savedVodafoneNum}' : 'Add mobile number';
      case 'InstaPay':          return _user.savedInstaPayNum != null ? 'Transfer to: ${_user.savedInstaPayNum}' : 'Add InstaPay number';
      case 'Fawry':             return _user.savedFawryNum != null ? 'Ref: ${_user.savedFawryNum}' : 'Add Fawry number';
      default: return '';
    }
  }

  IconData _methodIcon(String method) {
    switch (method) {
      case 'Visa / Mastercard': return Icons.credit_card;
      case 'Vodafone Cash':     return Icons.phone_android;
      case 'InstaPay':          return Icons.flash_on;
      case 'Fawry':             return Icons.store;
      default:                  return Icons.payment;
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
                decoration: BoxDecoration(color: Colors.grey[700], borderRadius: BorderRadius.circular(2))),
            const Text('Select Payment Method',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(color: Colors.white24, height: 24),
            _payOpt(setM, 'Visa / Mastercard', Icons.credit_card),
            _payOpt(setM, 'Fawry',             Icons.store),
            _payOpt(setM, 'Vodafone Cash',     Icons.phone_android),
            _payOpt(setM, 'InstaPay',          Icons.flash_on),
            const SizedBox(height: 12),
          ]),
        );
      }),
    );
  }

  Widget _payOpt(StateSetter setM, String method, IconData icon) {
    final bool isSel = _payMethod == method;
    return ListTile(
      onTap: () async {
        if (!_hasDetails(method)) {
          Navigator.pop(context);
          await _collectDetails(method);
          if (mounted) setState(() {});
          if (mounted && _hasDetails(method)) {
            setState(() => _payMethod = method);
          } else {
            if (mounted) _openPayPicker();
          }
          return;
        }
        setM(() {});
        setState(() => _payMethod = method);
        Navigator.pop(context);
      },
      leading: CircleAvatar(
          backgroundColor: isSel ? brand : Colors.grey[800],
          child: Icon(icon, color: Colors.white, size: 20)),
      title: Text(method,
          style: TextStyle(color: Colors.white,
              fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
      subtitle: Text(_methodSubtitle(method),
          style: const TextStyle(color: Colors.white54, fontSize: 11)),
      trailing: Icon(isSel ? Icons.radio_button_checked : Icons.radio_button_off,
          color: isSel ? Colors.green : Colors.white38),
    );
  }

  // ── Collect payment details ───────────────────────────────
  Future<void> _collectDetails(String method) async {
    if (method == 'Visa / Mastercard') {
      await _cardDialog();
    } else {
      await _phoneDialog(method);
    }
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
        title: const Text('Add Card Details', style: TextStyle(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Visa',       label: Text('Visa')),
              ButtonSegment(value: 'Mastercard', label: Text('Mastercard')),
            ],
            selected: {type},
            onSelectionChanged: (s) => setD(() => type = s.first),
          ),
          const SizedBox(height: 14),
          _dlgField('Cardholder Name',   nameC, TextInputType.name),
          _dlgField('Card Number (16 digits)', numC, TextInputType.number,
              fmt: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(16)]),
          _dlgField('Expiry (MM/YY)',    expC, TextInputType.number,
              fmt: [LengthLimitingTextInputFormatter(5)]),
          _dlgField('CVV',              cvvC, TextInputType.number,
              fmt: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)]),
          if (err != null) Padding(padding: const EdgeInsets.only(top: 8),
              child: Text(err!, style: const TextStyle(color: Colors.red, fontSize: 12))),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () {
              if (nameC.text.isEmpty || numC.text.length < 16 ||
                  expC.text.length < 5 || cvvC.text.length < 3) {
                setD(() => err = 'Please fill all fields correctly');
                return;
              }
              _user.savedCard = SavedCard(
                  holderName: nameC.text.trim(),
                  last4: numC.text.substring(12),
                  expiry: expC.text, type: type);

              // Save to backend
              ApiService().saveCard(
                  holder: nameC.text.trim(),
                  last4:  numC.text.substring(12),
                  expiry: expC.text, type: type);

              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: brand,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            child: const Text('Save Card', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ));
    Future.microtask(() {
      nameC.dispose(); numC.dispose(); expC.dispose(); cvvC.dispose();
    });
  }

  Future<void> _phoneDialog(String method) async {
    final ctrl = TextEditingController();
    String? err;
    await showDialog(context: context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Add $method', style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Enter your $method number', style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 12),
          TextField(controller: ctrl,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+\- ]'))],
              decoration: InputDecoration(errorText: err,
                  hintText: '+20 1XX XXX XXXX',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: brand, width: 2)))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () {
              final v = ctrl.text.trim();
              if (v.length < 6) { setD(() => err = 'Enter a valid number'); return; }
              if (method == 'Vodafone Cash') _user.savedVodafoneNum = v;
              else if (method == 'InstaPay') _user.savedInstaPayNum = v;
              else if (method == 'Fawry')    _user.savedFawryNum    = v;

              // Save to backend
              ApiService().savePhonePayment(method: method, number: v);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: brand,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ));
    Future.microtask(() { ctrl.dispose(); });
  }

  TextField _dlgField(String label, TextEditingController ctrl, TextInputType kt,
      {List<TextInputFormatter>? fmt}) =>
      TextField(controller: ctrl, keyboardType: kt, inputFormatters: fmt,
        decoration: InputDecoration(labelText: label,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: brand, width: 2)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
      );

  // ── Top Up ────────────────────────────────────────────────
  Future<void> _onTopUp() async {
    final raw    = _amountCtrl.text.trim();
    final amount = double.tryParse(raw) ?? 0;

    if (raw.isEmpty || amount <= 0) {
      setState(() => _amountError = 'Enter an amount'); return;
    }
    if (amount < 10) {
      setState(() => _amountError = 'Minimum top-up is EGP 10'); return;
    }
    if (amount > 5000) {
      setState(() => _amountError = 'Maximum top-up is EGP 5,000'); return;
    }
    if (!_hasDetails(_payMethod)) {
      _openPayPicker(); return;
    }

    setState(() { _loading = true; _amountError = null; });

    final res = await _api.topUp(amount: amount, paymentMethod: _payMethod);

    setState(() => _loading = false);
    if (!mounted) return;

    if (res['success'] == true) {
      _user.balance = (res['balance'] as num).toDouble();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('✓  EGP ${amount.toStringAsFixed(2)} added to your wallet!'),
          backgroundColor: Colors.green, behavior: SnackBarBehavior.floating));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(res['error'] ?? 'Top-up failed'),
          backgroundColor: Colors.red, behavior: SnackBarBehavior.floating));
    }
  }

  // ── Build ─────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: brand, elevation: 0,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context)),
        centerTitle: true,
        title: const Text('Top Up PaySpot',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // ── Balance card ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [brand, Color(0xFF1A2D4D)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: const Color(0x4D334E77),
                  blurRadius: 20, offset: const Offset(0, 8))],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Current Balance', style: TextStyle(color: Colors.white60, fontSize: 13)),
              const SizedBox(height: 8),
              Text('EGP ${_user.balance.toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.white, fontSize: 34,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('PaySpot Wallet', style: TextStyle(color: Colors.white38, fontSize: 12)),
            ]),
          ),

          const SizedBox(height: 28),

          // ── Amount input ──
          const Text('Enter Amount', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: _amountError != null ? Colors.red : Colors.grey.shade200),
              boxShadow: [BoxShadow(color: const Color(0x0A000000), blurRadius: 10)],
            ),
            child: Row(children: [
              const Text('EGP', style: TextStyle(fontWeight: FontWeight.bold,
                  color: brand, fontSize: 16)),
              const SizedBox(width: 12),
              Expanded(child: TextField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                    hintText: '0.00', border: InputBorder.none,
                    hintStyle: TextStyle(color: Colors.grey)),
                onChanged: (_) => setState(() => _amountError = null),
              )),
            ]),
          ),
          if (_amountError != null)
            Padding(padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(_amountError!,
                    style: const TextStyle(color: Colors.red, fontSize: 12))),

          const SizedBox(height: 16),

          // ── Quick amounts ──
          Wrap(spacing: 10, runSpacing: 10,
              children: _quickAmounts.map((amt) {
                final selected = _amountCtrl.text == amt.toString() ||
                    _amountCtrl.text == '$amt.0' || _amountCtrl.text == '$amt.00';
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _amountCtrl.text = amt.toString();
                      _amountError = null;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: selected ? brand : Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: selected ? brand : Colors.grey.shade300),
                      boxShadow: selected ? [BoxShadow(
                          color: const Color(0x40334E77), blurRadius: 8)] : [],
                    ),
                    child: Text('EGP $amt',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: selected ? Colors.white : Colors.black87)),
                  ),
                );
              }).toList()),

          const SizedBox(height: 28),

          // ── Payment method ──
          const Text('Payment Method', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _openPayPicker,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [BoxShadow(color: const Color(0x0A000000), blurRadius: 10)],
              ),
              child: Row(children: [
                Container(padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: const Color(0x1A334E77), shape: BoxShape.circle),
                    child: Icon(_methodIcon(_payMethod), color: brand, size: 22)),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_payMethod, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  Text(_methodSubtitle(_payMethod),
                      style: const TextStyle(color: Colors.grey, fontSize: 11)),
                  if (!_hasDetails(_payMethod))
                    const Text('⚠️  Tap to add details',
                        style: TextStyle(color: Colors.orange, fontSize: 11)),
                ])),
                const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              ]),
            ),
          ),

          const SizedBox(height: 20),

          // ── Payment instructions banner (non-Visa methods) ──
          if (_payMethod != 'Visa / Mastercard' && _hasDetails(_payMethod))
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.info_outline, color: Colors.orange, size: 18),
                  const SizedBox(width: 8),
                  Text('How to pay via $_payMethod',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.orange)),
                ]),
                const SizedBox(height: 10),
                Text(
                  _payMethod == 'Fawry'
                      ? '1. Go to any Fawry outlet or app\n2. Choose "Pay a Bill"\n3. Enter reference number below\n4. Pay the amount'
                      : '1. Open $_payMethod app\n2. Send the amount to the number below\n3. Press "Top Up Now" to confirm',
                  style: const TextStyle(fontSize: 12, height: 1.6, color: Colors.black87),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Row(children: [
                    const Icon(Icons.phone, size: 16, color: Color(0xFF334E77)),
                    const SizedBox(width: 8),
                    Text(
                      _payMethod == 'Vodafone Cash' ? (_user.savedVodafoneNum ?? '')
                          : _payMethod == 'InstaPay'    ? (_user.savedInstaPayNum ?? '')
                          : _payMethod == 'Fawry'       ? (_user.savedFawryNum    ?? '')
                          : '',
                      style: const TextStyle(fontWeight: FontWeight.bold,
                          fontSize: 15, letterSpacing: 1, color: Color(0xFF334E77)),
                    ),
                  ]),
                ),
              ]),
            ),

          const SizedBox(height: 12),

          // ── Top Up button ──
          SizedBox(width: double.infinity, height: 56,
            child: ElevatedButton(
              onPressed: _loading ? null : _onTopUp,
              style: ElevatedButton.styleFrom(
                  backgroundColor: brand,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                  elevation: 4),
              child: _loading
                  ? const SizedBox(height: 22, width: 22,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Top Up Now',
                  style: TextStyle(color: Colors.white, fontSize: 18,
                      fontWeight: FontWeight.bold)),
            ),
          ),

          const SizedBox(height: 20),

          // ── Min/Max note ──
          Center(child: Text('Min: EGP 10  ·  Max: EGP 5,000',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12))),
        ]),
      ),
    );
  }
}