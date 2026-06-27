import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smart_parking/core/services/api_service.dart';
import 'package:smart_parking/core/utils/user_data.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});
  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  static const Color brand = Color(0xFF334E77);
  final _api        = ApiService();
  final _user       = UserData();
  final _searchCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();

  bool    _loadingHistory = true;
  bool    _searching      = false;
  bool    _sending        = false;
  String? _amountError;
  List    _searchResults  = [];
  List    _history        = [];
  Map?    _selectedUser;
  Timer?  _debounce;

  @override
  void initState() { super.initState(); _loadHistory(); }

  @override
  void dispose() {
    _searchCtrl.dispose(); _amountCtrl.dispose(); _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    setState(() => _loadingHistory = true);
    final res = await _api.getWalletHistory();
    if (!mounted) return;
    if (res['success'] == true) {
      final all = (res['transactions'] as List? ?? []);
      setState(() {
        _history = all.where((t) => t['type'] == 'transfer').toList();
        _loadingHistory = false;
      });
    } else {
      setState(() => _loadingHistory = false);
    }
  }

  void _onSearchChanged(String q) {
    _debounce?.cancel();
    if (q.length < 2) {
      setState(() { _searchResults = []; _selectedUser = null; });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 500), () => _search(q));
  }

  Future<void> _search(String q) async {
    setState(() { _searching = true; _selectedUser = null; });
    final res = await _api.searchUser(q);
    if (!mounted) return;
    setState(() {
      _searching     = false;
      _searchResults = res['success'] == true ? (res['users'] as List? ?? []) : [];
    });
  }

  void _selectUser(Map user) {
    setState(() {
      _selectedUser  = user;
      _searchCtrl.text = user['username'] as String? ?? user['phone'] as String? ?? '';
      _searchResults = [];
    });
  }

  Future<void> _send() async {
    final to     = _searchCtrl.text.trim();
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    setState(() => _amountError = null);

    if (to.isEmpty)              { setState(() => _amountError = 'Choose a recipient'); return; }
    if (amount <= 0)             { setState(() => _amountError = 'Enter a valid amount'); return; }
    if (amount > _user.balance)  { setState(() => _amountError = 'Insufficient balance'); return; }
    if (amount > 2000)           { setState(() => _amountError = 'Max transfer is EGP 2,000'); return; }

    final name = _selectedUser?['name'] as String? ?? to;
    final confirm = await _confirmDialog(
      title: 'Confirm Transfer',
      rows:  [('To', name), ('Amount', 'EGP ${amount.toStringAsFixed(2)}'),
               ('Your balance', 'EGP ${_user.balance.toStringAsFixed(2)}')],
      btnLabel: 'Send', btnColor: brand,
    );
    if (confirm != true) return;

    setState(() => _sending = true);
    final res = await _api.transfer(toUsernameOrPhone: to, amount: amount);
    setState(() => _sending = false);
    if (!mounted) return;

    if (res['success'] == true) {
      _user.balance = (res['balance'] as num).toDouble();
      _searchCtrl.clear(); _amountCtrl.clear();
      setState(() { _selectedUser = null; _searchResults = []; });
      _loadHistory();
      _snack('✓  EGP ${amount.toStringAsFixed(2)} sent to $name', Colors.green);
    } else {
      _snack(res['error'] ?? 'Transfer failed', Colors.red);
    }
  }

  Future<bool?> _confirmDialog({
    required String title,
    required List<(String, String)> rows,
    required String btnLabel,
    required Color btnColor,
  }) => showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      content: Column(mainAxisSize: MainAxisSize.min,
        children: rows.map((r) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Text('${r.$1}: ', style: const TextStyle(color: Colors.grey, fontSize: 13)),
            Text(r.$2, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ]),
        )).toList(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(backgroundColor: btnColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
          child: Text(btnLabel, style: const TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg), backgroundColor: color,
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: brand, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Navigator.pop(context)),
        centerTitle: true,
        title: const Text('Transfer', style: TextStyle(color: Colors.white,
            fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // ── Balance card ───────────────────────────────────
          Container(
            width: double.infinity, padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [brand, Color(0xFF1A2D4D)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Your Balance', style: TextStyle(color: Colors.white60, fontSize: 13)),
              const SizedBox(height: 6),
              Text('EGP ${_user.balance.toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.white, fontSize: 30,
                      fontWeight: FontWeight.bold)),
            ]),
          ),

          const SizedBox(height: 24),

          // ── Search recipient ───────────────────────────────
          const Text('Send To', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 10),
          TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Search by name, username or phone',
              prefixIcon: const Icon(Icons.person_search, color: Colors.grey),
              suffixIcon: _searching
                  ? const Padding(padding: EdgeInsets.all(12),
                      child: SizedBox(width: 16, height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: brand)))
                  : _selectedUser != null
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : null,
              filled: true, fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: brand, width: 1.5)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.grey.shade200)),
            ),
            onChanged: _onSearchChanged,
          ),

          // Search results dropdown
          if (_searchResults.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08),
                    blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: Column(
                children: _searchResults.map<Widget>((u) => ListTile(
                  leading: CircleAvatar(
                    backgroundColor: brand,
                    child: Text((u['name'] as String? ?? '?')[0].toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  title: Text(u['name'] as String? ?? '',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text('@${u['username']}  ·  ${u['phone']}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  onTap: () => _selectUser(u as Map),
                )).toList(),
              ),
            ),

          // Selected user chip
          if (_selectedUser != null)
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 18),
                const SizedBox(width: 8),
                Text('Sending to: ${_selectedUser!['name']}',
                    style: const TextStyle(color: Colors.green,
                        fontWeight: FontWeight.bold, fontSize: 13)),
              ]),
            ),

          const SizedBox(height: 20),

          // ── Amount ─────────────────────────────────────────
          const Text('Amount', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _amountError != null
                  ? Colors.red : Colors.grey.shade200),
            ),
            child: Row(children: [
              const Text('EGP', style: TextStyle(fontWeight: FontWeight.bold,
                  color: brand, fontSize: 16)),
              const SizedBox(width: 10),
              Expanded(child: TextField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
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

          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8,
            children: [50, 100, 200, 500].map((amt) {
              final sel = _amountCtrl.text == amt.toString();
              return GestureDetector(
                onTap: () => setState(() {
                  _amountCtrl.text = amt.toString(); _amountError = null;
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: sel ? brand : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: sel ? brand : Colors.grey.shade300),
                  ),
                  child: Text('EGP $amt', style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: sel ? Colors.white : Colors.black87, fontSize: 13)),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 28),

          // ── Send button ─────────────────────────────────────
          SizedBox(width: double.infinity, height: 54,
            child: ElevatedButton.icon(
              onPressed: _sending ? null : _send,
              icon: _sending
                  ? const SizedBox(width: 20, height: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.send, color: Colors.white),
              label: Text(_sending ? 'Sending...' : 'Send Money',
                  style: const TextStyle(color: Colors.white,
                      fontWeight: FontWeight.bold, fontSize: 16)),
              style: ElevatedButton.styleFrom(backgroundColor: brand,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27))),
            ),
          ),

          const SizedBox(height: 30),

          // ── Transfer history ────────────────────────────────
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Transfer History',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            if (_loadingHistory)
              const SizedBox(width: 16, height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: brand)),
          ]),
          const SizedBox(height: 10),

          if (!_loadingHistory && _history.isEmpty)
            Center(child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text('No transfers yet',
                  style: TextStyle(color: Colors.grey.shade400)),
            ))
          else
            Container(
              decoration: BoxDecoration(color: Colors.white,
                  borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: _history.map<Widget>((t) {
                  final amt   = (t['amount'] as num).toDouble();
                  final isOut = amt < 0;
                  final desc  = t['description'] as String? ?? '';
                  String date = '';
                  try {
                    final dt = DateTime.parse(t['created_at'] as String).toLocal();
                    date = '${dt.day}/${dt.month}/${dt.year}  '
                        '${dt.hour.toString().padLeft(2,'0')}:'
                        '${dt.minute.toString().padLeft(2,'0')}';
                  } catch (_) {}
                  return ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isOut ? Colors.red.shade50 : Colors.green.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(isOut ? Icons.arrow_upward : Icons.arrow_downward,
                          color: isOut ? Colors.red : Colors.green, size: 18),
                    ),
                    title: Text(desc.isNotEmpty ? desc : (isOut ? 'Sent' : 'Received'),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    subtitle: Text(date,
                        style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    trailing: Text(
                      '${isOut ? '-' : '+'}EGP ${amt.abs().toStringAsFixed(2)}',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14,
                          color: isOut ? Colors.red : Colors.green),
                    ),
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: 30),
        ]),
      ),
    );
  }
}
