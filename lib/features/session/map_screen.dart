import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' as map;
import 'package:latlong2/latlong.dart' as latLng;
import 'package:smart_parking/core/utils/user_data.dart';
import 'package:smart_parking/features/parking/selection_map_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const Color brand = Color(0xFF334E77);

  // Galaxy Mall coordinates (Cairo)
  static const double _mallLat = 30.0074;
  static const double _mallLng = 30.9733;

  final map.MapController _mapController = map.MapController();
  final _user = UserData();

  // Simulate nearby parking locations on the map
  final List<_ParkingLocation> _locations = [
    _ParkingLocation('Galaxy Mall', 30.0074, 30.9733, isMain: true),
    _ParkingLocation('Mall of Arabia', 30.0130, 30.9650),
    _ParkingLocation('City Stars', 30.0722, 31.3406),
    _ParkingLocation('Cairo Festival City', 30.0282, 31.4002),
  ];

  String? _selectedLocation;
  bool _showSpots = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [

          // ── Full-screen map ──────────────────────────────
          map.FlutterMap(
            mapController: _mapController,
            options: const map.MapOptions(
              initialCenter: latLng.LatLng(_mallLat, _mallLng),
              initialZoom: 12.0,
              minZoom: 8,
              maxZoom: 18,
            ),
            children: [
              // Tile layer
              map.TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.smartparking',
              ),
              // Parking markers
              map.MarkerLayer(
                markers: _locations.map((loc) => map.Marker(
                  point: latLng.LatLng(loc.lat, loc.lng),
                  width: 80, height: 90,
                  child: GestureDetector(
                    onTap: () => _onMarkerTap(loc),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: loc.isMain ? brand : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 6, offset: const Offset(0, 2))],
                          ),
                          child: Text(
                            loc.isMain ? 'EGP 15/30m' : '🅿',
                            style: TextStyle(
                              color: loc.isMain ? Colors.white : brand,
                              fontSize: loc.isMain ? 11 : 16,
                              fontWeight: FontWeight.bold),
                          ),
                        ),
                        Icon(Icons.arrow_drop_down,
                            color: loc.isMain ? brand : Colors.grey, size: 20),
                      ],
                    ),
                  ),
                )).toList(),
              ),
            ],
          ),

          // ── Top bar ──────────────────────────────────────
          Positioned(
            top: 0, left: 0, right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  // Back button
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)],
                      ),
                      child: const Icon(Icons.arrow_back_ios_new, color: brand, size: 18),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Search bar
                  Expanded(child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)],
                    ),
                    child: Row(children: [
                      const Icon(Icons.search, color: Colors.grey, size: 20),
                      const SizedBox(width: 10),
                      Text(
                        _selectedLocation ?? 'Find parking near you...',
                        style: TextStyle(
                          color: _selectedLocation != null ? brand : Colors.grey,
                          fontSize: 14,
                          fontWeight: _selectedLocation != null ? FontWeight.bold : FontWeight.normal),
                      ),
                    ]),
                  )),
                ]),
              ),
            ),
          ),

          // ── Zoom controls ────────────────────────────────
          Positioned(
            right: 16, bottom: _showSpots ? 340 : 140,
            child: Column(children: [
              _zoomBtn(Icons.add, () => _mapController.move(
                  _mapController.camera.center,
                  (_mapController.camera.zoom + 1).clamp(8, 18))),
              const SizedBox(height: 8),
              _zoomBtn(Icons.remove, () => _mapController.move(
                  _mapController.camera.center,
                  (_mapController.camera.zoom - 1).clamp(8, 18))),
              const SizedBox(height: 8),
              _zoomBtn(Icons.my_location, () => _mapController.move(
                  const latLng.LatLng(_mallLat, _mallLng), 14)),
            ]),
          ),

          // ── Bottom sheet — spots grid ─────────────────────
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              height: _showSpots ? 310 : 100,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: _showSpots ? _spotsSheet() : _collapsedBar(),
            ),
          ),
        ],
      ),
    );
  }

  // ── Collapsed bottom bar ──────────────────────────────
  Widget _collapsedBar() {
    final avail = _user.spotBookedMap.values.where((v) => !v).length;
    return GestureDetector(
      onTap: () => setState(() => _showSpots = true),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: brand, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.local_parking, color: Colors.white, size: 22)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Galaxy Mall', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text('$avail spots available · EGP 15 per 30 min',
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(color: brand, borderRadius: BorderRadius.circular(20)),
            child: const Text('View Spots',
                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ]),
      ),
    );
  }

  // ── Expanded spots sheet ──────────────────────────────
  Widget _spotsSheet() {
    final spotIds = _user.spotBookedMap.keys.toList();
    final rowA = spotIds.where((id) => id.startsWith('A')).toList();
    final rowB = spotIds.where((id) => id.startsWith('B')).toList();
    final avail = _user.spotBookedMap.values.where((v) => !v).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Handle
        Center(child: Container(
          margin: const EdgeInsets.only(top: 12, bottom: 8),
          width: 40, height: 4,
          decoration: BoxDecoration(
              color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
        )),
        GestureDetector(
          onTap: () => setState(() => _showSpots = false),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(children: [
              const Text('Galaxy Mall',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: brand.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                child: Text('$avail Available',
                    style: const TextStyle(color: brand, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
            ]),
          ),
        ),
        const SizedBox(height: 4),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text('Underground Floor · EGP 15 / 30 min',
              style: TextStyle(color: Colors.grey, fontSize: 12)),
        ),
        const SizedBox(height: 16),

        // Legend
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [
            _legendDot('Available', const Color(0xFFC4C4C4)),
            const SizedBox(width: 16),
            _legendDot('Occupied', const Color(0xFF4A6B9D)),
            const SizedBox(width: 16),
            _legendDot('Selected', Colors.green),
          ]),
        ),
        const SizedBox(height: 16),

        // Spots grid
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(children: [
            _spotRow('A', rowA),
            const SizedBox(height: 10),
            _spotRow('B', rowB),
          ]),
        ),
        const SizedBox(height: 16),

        // Reserve button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SizedBox(
            width: double.infinity, height: 48,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(
                    builder: (_) => const SelectionMapScreen()));
              },
              icon: const Icon(Icons.local_parking, color: Colors.white),
              label: const Text('Reserve a Spot',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
              style: ElevatedButton.styleFrom(
                backgroundColor: brand,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
            ),
          ),
        ),
      ],
    );
  }

  Widget _spotRow(String section, List<String> ids) {
    return Row(children: [
      SizedBox(width: 28,
          child: Text(section,
              style: const TextStyle(fontWeight: FontWeight.bold,
                  color: Colors.black45, fontSize: 12))),
      ...ids.map((id) {
        final booked = _user.isSpotBooked(id);
        return GestureDetector(
          onTap: booked ? null : () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => ReservationScreen(
                  selectedSpot: id,
                  vehicleType: 'Car',
                  floor: 'Underground Floor')));
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 68, height: 44,
            margin: const EdgeInsets.symmetric(horizontal: 5),
            decoration: BoxDecoration(
              color: booked ? const Color(0xFF4A6B9D) : const Color(0xFFC4C4C4),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [BoxShadow(
                  color: Colors.black.withOpacity(0.08), blurRadius: 4)],
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(booked ? Icons.directions_car : Icons.local_parking,
                  color: Colors.white, size: 14),
              const SizedBox(height: 2),
              Text(id, style: const TextStyle(
                  color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
            ]),
          ),
        );
      }),
    ]);
  }

  Widget _legendDot(String label, Color color) => Row(children: [
    Container(width: 18, height: 12,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
    const SizedBox(width: 5),
    Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
  ]);

  Widget _zoomBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 40, height: 40,
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6)],
      ),
      child: Icon(icon, color: brand, size: 20)),
  );

  void _onMarkerTap(_ParkingLocation loc) {
    setState(() {
      _selectedLocation = loc.name;
      _showSpots = loc.isMain;
    });
    _mapController.move(latLng.LatLng(loc.lat, loc.lng), 15);

    if (!loc.isMain) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${loc.name} — coming soon!'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: brand,
        duration: const Duration(seconds: 2),
      ));
    }
  }
}

class _ParkingLocation {
  final String name;
  final double lat, lng;
  final bool isMain;
  const _ParkingLocation(this.name, this.lat, this.lng, {this.isMain = false});
}
