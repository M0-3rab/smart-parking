import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smart_parking/core/services/api_service.dart';
import 'package:smart_parking/core/utils/user_data.dart';

class RequestScreen extends StatefulWidget {
  const RequestScreen({super.key});
  @override
  State<RequestScreen> createState() => _RequestScreenState();
}

class _RequestScreenState extends State<RequestScreen> {
  static const Color brand = Color(0xFF334E77);
  final _api        = ApiService();
  final _user       = UserData();
  final _searchCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _noteCtrl   = TextEditingController();

  bool    _searching  = false;
  bool    _sending    = false;
  String? _amountError;
  List    _searchResults = [];
  Map?    _selectedUser;
  Timer?  _debounce;

  @override
  void dispose() {
    _searchCtrl.dispose(); _amountCtrl.dispose();
    _noteCtrl.dispose(); _debounce?.cancel();
    super.dispose();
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

  void _selectUser(Map u) {
    setState(() {
      _selectedUser  = u;
      _searchCtrl.text = u['username'] as String? ?? '';
      _searchResults = [];
    });
  }

  Future<void> _sendRequest() async {
    final to     = _searchCtrl.text.trim();
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    setState(() => _amountError = null);

    if (to.isEmpty)     { setState(() => _amountError = 'Choose a recipient'); return; }
    if (amount <= 0)    { setState(() => _amountError = 'Enter a valid amount'); return; }
    if (amount > 5000)  { setState(() => _amountError = 'Max request is EGP 5,000'); return; }

    final name = _selectedUser?['name'] as String? ?? to;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Send Request?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _row('Request from', name),
            _row('Amount', 'EGP ${amount.toStringAsFixed(2)}'),
            if (_noteCtrl.text.isNotEmpty) _row('Note', _noteCtrl.text),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: brand,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            child: const Text('Send Request', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _sending = true);
    final res = await _api.requestMoney(
        to: to, amount: amount, note: _noteCtrl.text.trim());
    setState(() => _sending = false);
    if (!mounted) return;

    if (res['success'] == true) {
      _searchCtrl.clear(); _amountCtrl.clear(); _noteCtrl.clear();
      setState(() { _selectedUser = null; _searchResults = []; });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('✓  Request sent to $name'),
        backgroundColor: Colors.green, behavior: SnackBarBehavior.floating,
      ));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(res['error'] ?? 'Request failed'),
        backgroundColor: Colors.red, behavior: SnackBarBehavior.floating,
      ));
    }
  }

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      Text('$label: ', style: const TextStyle(color: Colors.grey, fontSize: 13)),
      Expanded(child: Text(value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
    ]),
  );

  // ── My QR info (so others can send me money) ───────────────
  Widget _myQrCard() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
          blurRadius: 10, offset: const Offset(0, 4))],
    ),
    child: Column(children: [
      const Text('Your Account Info', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      const SizedBox(height: 4),
      const Text('Share this with friends to receive money',
          style: TextStyle(color: Colors.grey, fontSize: 12)),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: brand.withOpacity(0.06),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(children: [
          CircleAvatar(radius: 28, backgroundColor: brand,
              child: Text(_user.name.isNotEmpty ? _user.name[0].toUpperCase() : '?',
                  style: const TextStyle(color: Colors.white, fontSize: 22,
                      fontWeight: FontWeight.bold))),
          const SizedBox(height: 10),
          Text(_user.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 4),
          Text('@${_user.username}',
              style: const TextStyle(color: brand, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(_user.phone.length > 7
              ? _user.phone.substring(0, 4) + '****' + _user.phone.substring(_user.phone.length - 3)
              : _user.phone,
              style: const TextStyle(color: Colors.grey, fontSize: 13)),
        ]),
      ),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: brand, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Navigator.pop(context)),
        centerTitle: true,
        title: const Text('Request Money', style: TextStyle(color: Colors.white,
            fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // My info card
          _myQrCard(),
          const SizedBox(height: 24),

          // ── Request from ────────────────────────────────────
          const Text('Request From', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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

          // Search results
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
                  leading: CircleAvatar(backgroundColor: brand,
                      child: Text((u['name'] as String? ?? '?')[0].toUpperCase(),
                          style: const TextStyle(color: Colors.white,
                              fontWeight: FontWeight.bold))),
                  title: Text(u['name'] as String? ?? '',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text('@${u['username']}  ·  ${u['phone']}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  onTap: () => _selectUser(u as Map),
                )).toList(),
              ),
            ),

          if (_selectedUser != null)
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.green.shade50, borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 18),
                const SizedBox(width: 8),
                Text('Requesting from: ${_selectedUser!['name']}',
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
              color: Colors.white, borderRadius: BorderRadius.circular(14),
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
                decoration: const InputDecoration(hintText: '0.00',
                    border: InputBorder.none, hintStyle: TextStyle(color: Colors.grey)),
                onChanged: (_) => setState(() => _amountError = null),
              )),
            ]),
          ),
          if (_amountError != null)
            Padding(padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(_amountError!,
                    style: const TextStyle(color: Colors.red, fontSize: 12))),

          const SizedBox(height: 16),

          // ── Note ───────────────────────────────────────────
          const Text('Note (optional)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 10),
          TextField(
            controller: _noteCtrl,
            maxLength: 100,
            decoration: InputDecoration(
              hintText: 'e.g. For dinner, For parking...',
              prefixIcon: const Icon(Icons.notes, color: Colors.grey),
              filled: true, fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: brand, width: 1.5)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.grey.shade200)),
            ),
          ),

          const SizedBox(height: 24),

          // ── Send request button ─────────────────────────────
          SizedBox(width: double.infinity, height: 54,
            child: ElevatedButton.icon(
              onPressed: _sending ? null : _sendRequest,
              icon: _sending
                  ? const SizedBox(width: 20, height: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.request_page, color: Colors.white),
              label: Text(_sending ? 'Sending...' : 'Send Request',
                  style: const TextStyle(color: Colors.white,
                      fontWeight: FontWeight.bold, fontSize: 16)),
              style: ElevatedButton.styleFrom(backgroundColor: brand,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27))),
            ),
          ),
          const SizedBox(height: 30),
        ]),
      ),
    );
  }
}
