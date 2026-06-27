import 'package:flutter/material.dart';
import 'package:smart_parking/core/utils/user_data.dart';
import 'dart:ui';
import 'package:smart_parking/core/widgets/common_widgets.dart';
import 'package:smart_parking/features/profile/profile_screen.dart';
import 'package:smart_parking/features/parking/selection_map_screen.dart';
import 'package:smart_parking/features/wallet/payspot_screen.dart.bak';
import 'package:smart_parking/features/session/parking_session_screen.dart';
import 'package:smart_parking/features/session/live_stream_screen.dart';
import 'package:smart_parking/features/group_booking/group_booking_screen.dart';
import 'package:smart_parking/features/offers/select_option_screen.dart';
import 'package:smart_parking/features/session/map_screen.dart';
import 'package:smart_parking/features/admin/admin_dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                _buildTopHeader(),
                _buildServicesSection(),
                const SizedBox(height: 150),
              ],
            ),
          ),
          Positioned(bottom: 120, right: 25, child: _buildMapButton(context)),
          if (UserData().isAdmin)
            Positioned(bottom: 185, right: 25, child: _buildAdminButton(context)),
          Positioned(bottom: 0, left: 0, right: 0, child: buildCommonBottomNav(context, 0)),
        ],
      ),
    );
  }

  Widget _buildTopHeader() {
    return SizedBox(
      height: 420,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Image.asset('assets/7.jpg', width: double.infinity, height: 290, fit: BoxFit.cover),
          Positioned(
            top: 40, left: 20, right: 20,
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 45,
                    decoration: BoxDecoration(
                        color: const Color(0xFF1A2A4D).withOpacity(0.6),
                        borderRadius: BorderRadius.circular(30)),
                    child: const TextField(
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Search for your parking spot.",
                        hintStyle: TextStyle(color: Colors.white70, fontSize: 14),
                        prefixIcon: Icon(Icons.search, color: Colors.white70),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen())),
                  child: Container(
                    width: 45, height: 45,
                    decoration: BoxDecoration(color: const Color(0xFF1A2A4D).withOpacity(0.6), shape: BoxShape.circle),
                    child: const Icon(Icons.menu, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 195, left: 25,
            child: Builder(builder: (ctx) {
              final firstName = UserData().name.isEmpty
                  ? 'there'
                  : UserData().name.split(' ').first;
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Hi, $firstName!',
                    style: const TextStyle(color: Colors.white, fontSize: 18)),
                const Text('Reserve your spot now!',
                    style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              ]);
            }),
          ),
          Positioned(bottom: 90, left: 20, right: 20, child: _buildGlassCard()),
        ],
      ),
    );
  }

  Widget _buildGlassCard() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.7),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: Colors.white.withOpacity(0.4)),
            ),
            child: Row(
              children: [
                const Icon(Icons.account_balance_wallet_outlined, size: 28, color: Color(0xFF334E77)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text("PaySpot", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Text("${UserData().balance.toStringAsFixed(0)} EGP", style: const TextStyle(color: Colors.black54, fontSize: 12)),
                  ]),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SelectionMapScreen())),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: const Color(0xFF334E77), borderRadius: BorderRadius.circular(12)),
                    child: const Text("Reservation", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 8),
                _walletActionBtn(Icons.more_horiz, () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const PayspotScreen()));
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _walletActionBtn(IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.3), shape: BoxShape.circle),
            child: Icon(icon, size: 18, color: Colors.black87),
          ),
        ),
      ),
    );
  }

  Widget _buildServicesSection() {
    double cardWidth = (MediaQuery.of(context).size.width - 60) / 3;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Featured Services", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10, runSpacing: 20,
            children: [
              _serviceCard("PARKING\nTIMER", Icons.timer_outlined, "Set Parking Time", cardWidth, onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const ParkingSessionScreen()));
              }),
              _serviceCard("LIVE\nSTREAM", Icons.videocam_outlined, "Watch Lot", cardWidth, onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const LiveStreamScreen()));
              }),
              _serviceCard("GROUP\nBOOKING", Icons.people_outline, "Shared Booking", cardWidth, onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const GroupBookingScreen()));
              }),
              _serviceCard("SUBLET\nSPOT", Icons.label_outline, "Sublet Now", cardWidth, onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const SelectOptionScreen()));
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _serviceCard(String title, IconData icon, String buttonText, double width, {VoidCallback? onTap}) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(color: const Color(0xFFA1C1E0), borderRadius: BorderRadius.circular(15)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 28, color: const Color(0xFF2D3E50)),
          const SizedBox(height: 8),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF2D3E50))),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity, height: 28,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white, foregroundColor: Colors.black,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: EdgeInsets.zero,
              ),
              child: Text(buttonText, style: const TextStyle(fontSize: 8)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapButton(BuildContext context) => FloatingActionButton(
    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => MapScreen())),
    backgroundColor: const Color(0xFFB8D1E8),
    child: const Icon(Icons.map, color: Color(0xFF1A2A4D)),
  );

  Widget _buildAdminButton(BuildContext context) => FloatingActionButton(
    heroTag: 'adminBtn',
    onPressed: () => Navigator.push(context,
        MaterialPageRoute(builder: (_) => const AdminDashboardScreen())),
    backgroundColor: const Color(0xFF334E77),
    child: const Icon(Icons.bar_chart, color: Colors.white),
  );
}
