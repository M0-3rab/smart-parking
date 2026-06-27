import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:smart_parking/core/services/api_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  static const _brand     = Color(0xFF334E77);
  static const _brandDark = Color(0xFF1A2A4D);
  static const _bg        = Color(0xFFF8FAFC);
  static const _green     = Color(0xFF2ECC71);
  static const _orange    = Color(0xFFE67E22);
  static const _red       = Color(0xFFE74C3C);
  static const _blue      = Color(0xFF3498DB);

  bool    _loading      = true;
  Timer?  _refreshTimer;
  String? _error;
  bool    _usedFallback = false;

  // KPI values
  int    _totalSpots   = 0;
  int    _occupied     = 0;
  int    _totalRes     = 0;
  double _totalRevenue = 0;
  int    _totalReports = 0;
  List   _dailyRevenue = [];
  Map    _payMethods   = {};
  List   _topSpots     = [];
  List   _peakHours    = [];
  List   _topUsers     = [];
  Map    _resStatus    = {};

  @override
  void initState() {
    super.initState();
    _load();
    _refreshTimer = Timer.periodic(const Duration(seconds: 60), (_) => _load());
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    final api = ApiService();
    final res = await api.getAdminAnalytics();

    if (res['success'] == true) {
      _applyAdmin(res);
      setState(() { _loading = false; _usedFallback = false; });
    } else {
      await _fallback(api);
    }
  }

  void _applyAdmin(Map res) {
    final sp  = (res['spots']        as Map?) ?? {};
    final rv  = (res['reservations'] as Map?) ?? {};
    final rev = (res['revenue']      as Map?) ?? {};
    final usr = (res['users']        as Map?) ?? {};
    final rep = (res['reports']      as Map?) ?? {};
    _totalSpots   = (sp['total']          as num?)?.toInt()    ?? 0;
    _occupied     = (sp['occupied']       as num?)?.toInt()    ?? 0;
    _totalRes     = (rv['total']          as num?)?.toInt()    ?? 0;
    _totalRevenue = (rev['total']         as num?)?.toDouble() ?? 0;
    _totalReports = (rep['total']         as num?)?.toInt()    ?? 0;
    _dailyRevenue = (rev['daily_last_7_days'] as List?) ?? [];
    _payMethods   = (rev['by_payment_method'] as Map?) ?? {};
    _topSpots     = (res['top_spots']     as List?) ?? [];
    _peakHours    = (res['peak_hours']    as List?) ?? [];
    _topUsers     = ((usr['top_by_balance']) as List?) ?? [];
    _resStatus    = {
      'Active':    rv['active']    ?? 0,
      'Completed': rv['completed'] ?? 0,
      'Cancelled': rv['cancelled'] ?? 0,
      'Expired':   rv['expired']   ?? 0,
    };
  }

  Future<void> _fallback(ApiService api) async {
    _usedFallback = true;
    try {
      final results = await Future.wait([
        api.getSpots(),
        api.getReservationHistory(),
        api.getMyReports(),
      ]);

      final spotsRes = results[0];
      final resRes   = results[1];
      final repRes   = results[2];

      if (spotsRes['success'] == true) {
        final spots = (spotsRes['spots'] as List?) ?? [];
        _totalSpots = spots.length;
        _occupied   = spots.where((s) => s['is_occupied'] == true).length;
      }

      if (resRes['success'] == true) {
        final reservations = (resRes['reservations'] as List?) ?? [];
        _totalRes     = reservations.length;
        _totalRevenue = reservations.fold(0.0,
                (s, r) => s + ((r['total_paid'] as num?)?.toDouble() ?? 0));

        final statusMap = <String, int>{};
        for (final r in reservations) {
          final st = _cap(r['status'] as String? ?? 'unknown');
          statusMap[st] = (statusMap[st] ?? 0) + 1;
        }
        _resStatus = statusMap;

        final pmMap = <String, double>{};
        for (final r in reservations) {
          final m = r['payment_method'] as String? ?? 'Unknown';
          pmMap[m] = (pmMap[m] ?? 0) + ((r['total_paid'] as num?)?.toDouble() ?? 0);
        }
        _payMethods = pmMap;

        final spotCount = <String, int>{};
        for (final r in reservations) {
          final s = r['spot_id']?.toString() ?? '?';
          spotCount[s] = (spotCount[s] ?? 0) + 1;
        }
        _topSpots = (spotCount.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value)))
            .take(5).map((e) => {'spot': e.key, 'count': e.value}).toList();

        final hours = List<int>.filled(24, 0);
        for (final r in reservations) {
          final st = r['start_time'] as String?;
          if (st != null) {
            try { hours[DateTime.parse(st).hour]++; } catch (_) {}
          }
        }
        _peakHours = List.generate(24, (h) => {'hour': h, 'count': hours[h]});

        final now = DateTime.now();
        final days = List.generate(7, (i) => now.subtract(Duration(days: 6 - i)));
        final dayMap = <String, double>{
          for (final d in days)
            '${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}': 0.0
        };
        for (final r in reservations) {
          final st = r['created_at'] as String? ?? r['start_time'] as String?;
          if (st == null) continue;
          try {
            final dt  = DateTime.parse(st);
            final key = '${dt.month.toString().padLeft(2,'0')}-${dt.day.toString().padLeft(2,'0')}';
            if (dayMap.containsKey(key)) {
              dayMap[key] = dayMap[key]! + ((r['total_paid'] as num?)?.toDouble() ?? 0);
            }
          } catch (_) {}
        }
        _dailyRevenue = dayMap.entries
            .map((e) => {'day': e.key, 'revenue': double.parse(e.value.toStringAsFixed(2))})
            .toList();
      }

      if (repRes['success'] == true) {
        _totalReports = ((repRes['reports'] as List?) ?? []).length;
      }

      setState(() { _loading = false; _error = null; });
    } catch (e) {
      setState(() { _loading = false; _error = 'Failed to load: $e'; });
    }
  }

  String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _brandDark,
        title: const Text('Admin Dashboard',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: _load),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF334E77)))
          : _error != null
          ? _ErrorView(error: _error!, onRetry: _load)
          : RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_usedFallback) _fallbackBanner(),
            _sec('📊 Overview'),       _buildOverview(),
            const SizedBox(height: 20),
            _sec('💰 Revenue — Last 7 Days'), _buildRevenueChart(),
            const SizedBox(height: 20),
            _sec('🅿️ Parking Spots'),  _buildSpotsCard(),
            const SizedBox(height: 20),
            _sec('📋 Reservation Status'), _buildStatusCard(),
            const SizedBox(height: 20),
            _sec('⏰ Peak Hours'),      _buildPeakHours(),
            const SizedBox(height: 20),
            _sec('💳 Payment Methods'), _buildPaymentMethods(),
            if (_topSpots.isNotEmpty) ...[
              const SizedBox(height: 20),
              _sec('🏆 Top Spots'),     _buildTopSpots(),
            ],
            if (_topUsers.isNotEmpty) ...[
              const SizedBox(height: 20),
              _sec('👤 Top Users'),     _buildTopUsers(),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _sec(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(t, style: const TextStyle(fontSize: 16,
        fontWeight: FontWeight.bold, color: Color(0xFF1A2A4D))),
  );

  Widget _fallbackBanner() => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: _orange.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: _orange.withValues(alpha: 0.3)),
    ),
    child: Row(children: [
      Icon(Icons.info_outline, color: _orange, size: 18),
      const SizedBox(width: 8),
      const Expanded(child: Text(
        'Showing your data only — deploy backend update for full admin analytics.',
        style: TextStyle(fontSize: 12, color: Color(0xFFE67E22)),
      )),
    ]),
  );

  Widget _buildOverview() {
    final occupancy = _totalSpots > 0 ? (_occupied / _totalSpots * 100).round() : 0;
    final tiles = [
      _KpiData('Total Revenue', 'EGP ${_fmt(_totalRevenue)}', Icons.attach_money,  _green),
      _KpiData('Reservations',  '$_totalRes',                  Icons.bookmark,      _brand),
      _KpiData('Occupied Spots','$_occupied / $_totalSpots',   Icons.local_parking, _orange),
      _KpiData('Occupancy',     '$occupancy%',                 Icons.pie_chart,     _red),
      _KpiData('Reports',       '$_totalReports',              Icons.flag,          Colors.purple),
      _KpiData('Available',     '${_totalSpots - _occupied}',  Icons.check_circle,  _blue),
    ];
    return GridView.builder(
      shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12,
          childAspectRatio: 1.65),
      itemCount: tiles.length,
      itemBuilder: (_, i) => _KpiCard(data: tiles[i]),
    );
  }

  Widget _buildRevenueChart() {
    if (_dailyRevenue.isEmpty) return _emptyCard('No revenue data.');
    final maxVal = _dailyRevenue
        .map((d) => (d['revenue'] as num).toDouble())
        .fold(0.0, max).clamp(1.0, double.infinity);

    return _Card(child: SizedBox(
      height: 180,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: _dailyRevenue.map<Widget>((d) {
          final val  = (d['revenue'] as num).toDouble();
          final frac = val / maxVal;
          return Expanded(child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
              Text(val > 0 ? _fmt(val) : '',
                  style: const TextStyle(fontSize: 9, color: Color(0xFF334E77))),
              const SizedBox(height: 4),
              Flexible(child: FractionallySizedBox(
                heightFactor: frac.clamp(0.02, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                      gradient: LinearGradient(
                          begin: Alignment.topCenter, end: Alignment.bottomCenter,
                          colors: [_brand, _brandDark]),
                      borderRadius: BorderRadius.circular(4)),
                ),
              )),
              const SizedBox(height: 6),
              Text('${d['day']}',
                  style: const TextStyle(fontSize: 9, color: Colors.grey)),
            ]),
          ));
        }).toList(),
      ),
    ));
  }

  Widget _buildSpotsCard() {
    final rate = _totalSpots > 0
        ? (_occupied / _totalSpots).clamp(0.0, 1.0) : 0.0;
    return _Card(child: Row(children: [
      Stack(alignment: Alignment.center, children: [
        SizedBox(height: 120, width: 120,
          child: CircularProgressIndicator(
            value: rate, strokeWidth: 16,
            backgroundColor: _green.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation<Color>(_red),
          ),
        ),
        Column(mainAxisSize: MainAxisSize.min, children: [
          Text('${(rate * 100).round()}%',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold,
                  color: Color(0xFF1A2A4D))),
          const Text('occupied', style: TextStyle(color: Colors.grey, fontSize: 11)),
        ]),
      ]),
      const SizedBox(width: 24),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _dot(_red,   'Occupied',  _occupied),
        const SizedBox(height: 12),
        _dot(_green, 'Available', _totalSpots - _occupied),
        const SizedBox(height: 12),
        _dot(_brand, 'Total',     _totalSpots),
      ]),
    ]));
  }

  Widget _dot(Color c, String label, int n) => Row(children: [
    Container(width: 12, height: 12,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
    const SizedBox(width: 8),
    Text('$label: ', style: const TextStyle(color: Colors.grey, fontSize: 13)),
    Text('$n', style: TextStyle(fontWeight: FontWeight.bold, color: c, fontSize: 13)),
  ]);

  Widget _buildStatusCard() {
    if (_resStatus.isEmpty) return _emptyCard('No reservation data.');
    final total = _resStatus.values.fold(0, (s, v) => s + (v as int));
    final colors = {'Active': _orange, 'Completed': _green,
      'Cancelled': _red, 'Expired': Colors.grey};
    return _Card(child: Column(
      children: _resStatus.entries.map((e) {
        final color = colors[e.key] ?? _brand;
        final pct   = total > 0 ? (e.value as int) / total : 0.0;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(children: [
            SizedBox(width: 82,
                child: Text(e.key, style: const TextStyle(fontSize: 13))),
            Expanded(child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: pct, minHeight: 12,
                backgroundColor: color.withValues(alpha: 0.12),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            )),
            const SizedBox(width: 8),
            Text('${e.value}', style: TextStyle(fontWeight: FontWeight.bold,
                color: color, fontSize: 13)),
          ]),
        );
      }).toList(),
    ));
  }

  Widget _buildPeakHours() {
    if (_peakHours.isEmpty) return _emptyCard('No data.');
    final maxC = _peakHours
        .map((h) => (h['count'] as num).toDouble())
        .fold(0.0, max).clamp(1.0, double.infinity);

    return _Card(child: SizedBox(
      height: 130,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _peakHours.length,
        itemBuilder: (_, i) {
          final h     = _peakHours[i];
          final cnt   = (h['count'] as num).toDouble();
          final frac  = cnt / maxC;
          final hour  = h['hour'] as int;
          final color = frac > 0.7 ? _red : frac > 0.4 ? _orange : _brand.withValues(alpha: 0.6);
          return SizedBox(width: 26, child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (cnt > 0) Text('${cnt.toInt()}',
                  style: TextStyle(fontSize: 7, color: _brand)),
              const SizedBox(height: 2),
              Flexible(child: FractionallySizedBox(
                heightFactor: frac.clamp(0.02, 1.0),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                      color: color, borderRadius: BorderRadius.circular(3)),
                ),
              )),
              const SizedBox(height: 4),
              Text('${hour.toString().padLeft(2, '0')}',
                  style: const TextStyle(fontSize: 7, color: Colors.grey)),
            ],
          ));
        },
      ),
    ));
  }

  Widget _buildPaymentMethods() {
    if (_payMethods.isEmpty) return _emptyCard('No payment data.');
    final total = _payMethods.values.fold(0.0, (s, v) => s + (v as num).toDouble());
    final colors = [_brand, _orange, _green, _blue, _red, Colors.purple];
    int ci = 0;
    return _Card(child: Column(
      children: _payMethods.entries.map((e) {
        final val   = (e.value as num).toDouble();
        final pct   = total > 0 ? val / total : 0.0;
        final color = colors[ci++ % colors.length];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Expanded(child: Text(e.key,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis)),
              Text('EGP ${_fmt(val)}  (${(pct * 100).toStringAsFixed(0)}%)',
                  style: TextStyle(fontSize: 12, color: color,
                      fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: pct, minHeight: 10,
                backgroundColor: color.withValues(alpha: 0.15),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ]),
        );
      }).toList(),
    ));
  }

  Widget _buildTopSpots() => _Card(child: Column(
    children: _topSpots.asMap().entries.map((entry) {
      final i = entry.key; final s = entry.value as Map;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Container(
            width: 28, height: 28,
            decoration: BoxDecoration(
                color: i == 0 ? Colors.amber : i == 1 ? Colors.grey[400] : const Color(0xFFCD7F32),
                shape: BoxShape.circle),
            child: Center(child: Text('${i+1}',
                style: const TextStyle(color: Colors.white,
                    fontWeight: FontWeight.bold, fontSize: 12))),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text('Spot ${s['spot']}',
              style: const TextStyle(fontWeight: FontWeight.w600))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: _brand.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12)),
            child: Text('${s['count']} res.',
                style: const TextStyle(color: Color(0xFF334E77),
                    fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ]),
      );
    }).toList(),
  ));

  Widget _buildTopUsers() => _Card(child: Column(
    children: _topUsers.map<Widget>((u) {
      final m = u as Map;
      final name = m['name'] as String? ?? '?';
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          CircleAvatar(
            radius: 18, backgroundColor: _brand,
            child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: const TextStyle(color: Colors.white,
                    fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(name,
              style: const TextStyle(fontWeight: FontWeight.w600))),
          Text('EGP ${_fmt(m['balance'])}',
              style: const TextStyle(color: Color(0xFF2ECC71),
                  fontWeight: FontWeight.bold)),
        ]),
      );
    }).toList(),
  ));

  String _fmt(dynamic v) {
    final d = (v as num?)?.toDouble() ?? 0.0;
    if (d >= 1000) return '${(d / 1000).toStringAsFixed(1)}k';
    return d.toStringAsFixed(0);
  }

  Widget _emptyCard(String msg) => _Card(child: Center(child: Padding(
    padding: const EdgeInsets.all(16),
    child: Text(msg, style: const TextStyle(color: Colors.grey, fontSize: 13)),
  )));
}

class _KpiData {
  final String label, value;
  final IconData icon;
  final Color color;
  const _KpiData(this.label, this.value, this.icon, this.color);
}

class _KpiCard extends StatelessWidget {
  final _KpiData data;
  const _KpiCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 8, offset: const Offset(0, 2))],
    ),
    padding: const EdgeInsets.all(14),
    child: Row(children: [
      Container(
        width: 42, height: 42,
        decoration: BoxDecoration(
            color: data.color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12)),
        child: Icon(data.icon, color: data.color, size: 20),
      ),
      const SizedBox(width: 10),
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(data.value,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold,
                  color: data.color),
              maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(data.label,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
              maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      )),
    ]),
  );
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 8, offset: const Offset(0, 2))],
    ),
    padding: const EdgeInsets.all(16),
    child: child,
  );
}

class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(32),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.error_outline, color: Colors.red, size: 60),
      const SizedBox(height: 16),
      Text(error, textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.grey, fontSize: 13)),
      const SizedBox(height: 24),
      ElevatedButton(
        onPressed: onRetry,
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF334E77)),
        child: const Text('Retry', style: TextStyle(color: Colors.white)),
      ),
    ]),
  ));
}