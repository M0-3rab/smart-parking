import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_map/flutter_map.dart' as map;
import 'package:latlong2/latlong.dart' as latLng;
import 'package:smart_parking/core/widgets/common_widgets.dart';
import 'package:smart_parking/features/home/home_screen.dart';

class SessionLogScreen extends StatelessWidget {
  const SessionLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Color mainBlue = const Color(0xFF334E77);
    final Color bgColor = const Color(0xFFF8FAFC);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: mainBlue, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 8),
          decoration: BoxDecoration(
            color: mainBlue,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text("SESSION LOG",
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildTimerHeader(mainBlue),
            const SizedBox(height: 30),
            _buildTimelineList(mainBlue),
          ],
        ),
      ),
    );
  }

  Widget _buildTimerHeader(Color mainColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9).withOpacity(0.5),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Column(
        children: [
          const Text("CURRENT SESSION DURATION",
              style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1)),
          const SizedBox(height: 15),
          Text("01:45:00", 
              style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: mainColor,
                  letterSpacing: 2)),
        ],
      ),
    );
  }

  Widget _buildTimelineList(Color mainColor) {
    final List<Map<String, String>> logs = [
      {"title": "Session Started", "time": "12:30 PM", "desc": "System initialized parking timer for vehicle plate ABC-1234."  },
      { "title": "Vehicle Entered Zone A-402", "time": "12:35 PM", "desc": "Proximity sensors detected vehicle entry into assigned premium bay."},
      { "title": "Payment Confirmed", "time": "12:40 PM", "desc": "Auto-billing successful via primary credit card ending in 8821."  },
      { "title": "Motion Detected", "time": "01:15 PM",  "desc": "Minor activity detected around the perimeter of the vehicle."},
    ];
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: logs.length,
      itemBuilder: (context, index) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                      color: Colors.white, shape: BoxShape.circle),
                  child:
                      Icon(Icons.play_circle_fill, color: mainColor, size: 24),
                ),
                if (index != logs.length - 1)
                  Container(width: 2, height: 80, color: Colors.grey[300]),
              ],
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.02), blurRadius: 10)
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                            child: Text(logs[index]['title']!,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14))),
                        Text(logs[index]['time']!,
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 11)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(logs[index]['desc']!,
                        style: const TextStyle(
                            color: Colors.black54, fontSize: 12, height: 1.4)),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class CheckOutSummaryScreen extends StatefulWidget {
  final String totalTimeSpent;
  const CheckOutSummaryScreen({super.key, this.totalTimeSpent = "00:01:00"});

  @override
  State<CheckOutSummaryScreen> createState() => _CheckOutSummaryScreenState();
}

class _CheckOutSummaryScreenState extends State<CheckOutSummaryScreen> {
  int _rating = 4;

  @override
  Widget build(BuildContext context) {
    final Color mainBlue = const Color(0xFF334E77);
    final Color bgColor = const Color(0xFFF8FAFC);
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: mainBlue, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            color: mainBlue,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            "CHECK-OUT-SUMMARY",
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              const CircleAvatar(
                radius: 50,
                backgroundColor: Color(0xFFC0D6FF),
                child: Text("JS",
                    style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF334E77))),
              ),
              const SizedBox(height: 20),
              const Text("John Smith",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const Text("Zone A-402",
                  style: TextStyle(color: Colors.grey, fontSize: 14)),
              const SizedBox(height: 40),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 20,
                        offset: const Offset(0, 10)),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      "TOTAL TIME SPENT",
                      style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      widget
                          .totalTimeSpent,
                      style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: mainBlue,
                          letterSpacing: 2),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),
              const Text("Rate Your Experience",
                  style: TextStyle(
                      color: Colors.black54, fontWeight: FontWeight.w600)),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _rating = index + 1; 
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black12,
                              blurRadius: 10,
                              offset: Offset(0, 5))
                        ],
                      ),
                      child: Icon(
                        index < _rating ? Icons.star : Icons.star_border,
                        color: index < _rating ? mainBlue : Colors.grey[300],
                        size: 20,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: mainBlue,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                    elevation: 0,
                  ),
                  child: const Text(
                    "Finish & Close",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FindASpotScreen extends StatefulWidget {
  const FindASpotScreen({super.key});

  @override
  State<FindASpotScreen> createState() => _FindASpotScreenState();
}

class _FindASpotScreenState extends State<FindASpotScreen> {
  String _selectedFilter = 'Nearest';
  // الكنترولر عشان لو حبيتِ تحركي الخريطة برمجياً
  final map.MapController _mapController = map.MapController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. الخريطة كخلفية كاملة مع فلتر رمادي
          Positioned.fill(
            child: ColorFiltered(
              colorFilter: const ColorFilter.matrix(<double>[
                0.2126, 0.7152, 0.0722, 0, 0,
                0.2126, 0.7152, 0.0722, 0, 0,
                0.2126, 0.7152, 0.0722, 0, 0,
                0,      0,      0,      1, 0,
              ]),
              child: map.FlutterMap(
                mapController: _mapController,
                options: map.MapOptions(
                  initialCenter: latLng.LatLng(30.0074, 30.9733), // إحداثيات 6 أكتوبر
                  initialZoom: 14.0,
                ),
                children: [
                  map.TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.app',
                  ),
                  map.MarkerLayer(
                    markers: [
                      map.Marker(
                        point: latLng.LatLng(30.0074, 30.9733),
                        width: 45,
                        height: 45,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              )
                            ],
                          ),
                          child: const Center(
                            child: Text(
                              "P",
                              style: TextStyle(
                                color: Color(0xFF334E77),
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 2. الجزء العلوي (البحث والفلاتر)
          Positioned(
            top: 60,
            left: 20,
            right: 20,
            child: Column(
              children: [
                _buildSearchField(),
                const SizedBox(height: 15),
                _buildFilterButtons(),
              ],
            ),
          ),

          // 3. الجزء السفلي (كارت تفاصيل الباركينج)
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: _buildParkingDetailCard(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: const TextField(
        decoration: InputDecoration(
          hintText: "Search in 6th of October...",
          hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
          prefixIcon: Icon(Icons.search, color: Colors.grey),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  Widget _buildFilterButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _filterButton("Nearest", Icons.near_me),
        _filterButton("Cheapest", Icons.payments_outlined),
        _filterButton("Top Rated", Icons.star_border),
      ],
    );
  }

  Widget _filterButton(String label, IconData icon) {
    bool isActive = (_selectedFilter == label);
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF334E77) : Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
          ],
        ),
        child: Row(
          children: [
            Icon(icon,
                size: 16, color: isActive ? Colors.white : Colors.black54),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : Colors.black54,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParkingDetailCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(35),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 25,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Mall P1 North",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: const [
                      Icon(Icons.location_on,
                          size: 16, color: Color(0xFF334E77)),
                      Text(
                        " Gate 4, Mall of Arabia",
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E7FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.star, size: 16, color: Color(0xFF334E77)),
                    Text(
                      " 4.8",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF334E77),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          Row(
            children: [
              _infoBox("HOURLY RATE", "EGP 25.00"),
              const SizedBox(width: 15),
              _infoBox("AVAILABILITY", "14 Spots"),
            ],
          ),
          const SizedBox(height: 25),
          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              onPressed: () {
                // ضيفي هنا التنقل للشاشة الجاية
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF334E77),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                elevation: 0,
              ),
              child: const Text(
                "BOOK RESERVATION",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoBox(String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black.withOpacity(0.03)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.grey,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF334E77),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class MyActivityScreen extends StatefulWidget {
  const MyActivityScreen({super.key});

  @override
  State<MyActivityScreen> createState() => _MyActivityScreenState();
}

class _MyActivityScreenState extends State<MyActivityScreen> {
  bool isHistorySelected = true;
  bool hasActiveBooking = false;
  final Color brandColor = const Color(0xFF334E77);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      extendBody: true,
      body: Column(
        children: [
          ClipPath(
            clipper: SmoothWaveHeaderClipper(),
            child: Container(
              height: 110,
              width: double.infinity,
              color: brandColor,
              padding: const EdgeInsets.only(top: 45, left: 30),
              child: const Text(
                "My Activity",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildTabButton("History", isHistorySelected, () {
                  setState(() => isHistorySelected = true);
                }),
                const SizedBox(width: 15),
                _buildTabButton("On Going", !isHistorySelected, () {
                  setState(() => isHistorySelected = false);
                }),
              ],
            ),
          ),
          Expanded(
            child: isHistorySelected
                ? _buildHistoryList() 
                : (hasActiveBooking
                    ? _buildOnGoingActive()
                    : _buildEmptyState()), 
          ),
        ],
      ),
      bottomNavigationBar: buildCommonBottomNav(context, 2),
    );
  }

  Widget _buildHistoryList() {
    return ListView.builder(
      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 100),
      itemCount: 3,
      itemBuilder: (context, index) =>
          _buildActivityCard("Repeat", const Color(0xFF7DFF7D)),
    );
  }

  Widget _buildOnGoingActive() {
    return ListView(
      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 100),
      children: [
        _buildActivityCard("Location", const Color(0xFF7DFF7D)),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F5F9), 
          borderRadius: BorderRadius.circular(30),
          boxShadow: const [
            BoxShadow(
                color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))
          ],
        ),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Image.asset(
                'assets/18.png',
                fit: BoxFit.contain, 
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.image_not_supported_outlined,
                  size: 50,
                  color: Colors.grey[400],
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              flex: 3,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Don’t Miss Out!",
                      style: TextStyle(
                          color: Color(0xFF4A89FF),
                          fontSize: 17,
                          fontWeight: FontWeight.bold)), 
                  const SizedBox(height: 5),
                  const Text("find your perfect parking spot and book it now!",
                      style: TextStyle(color: Colors.black54, fontSize: 12)),
                  const SizedBox(height: 15),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const HomeScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color(0xFF7DFF7D),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                      elevation: 0,
                    ),
                    child: const Text("Find your spot",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityCard(String btnText, Color btnColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.asset(
              'assets/galaxy_mall.png', 
              width: 70, height: 70, fit: BoxFit.cover,
              errorBuilder: (c, e, s) => Container(
                  width: 70,
                  height: 70,
                  color: Colors.grey[200],
                  child: Icon(Icons.image, color: brandColor)),
            ),
          ),
          const SizedBox(width: 15),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Floor LG | Car",
                    style: TextStyle(color: Colors.grey, fontSize: 11)),
                Text("VA2",
                    style: TextStyle(
                        color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                Text("Galaxy Mall",
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
                color: btnColor, borderRadius: BorderRadius.circular(15)),
            child: Text(btnText,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String title, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 106,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? brandColor : Colors.white,
          borderRadius: BorderRadius.circular(19),
          border: isSelected
              ? null
              : Border.all(color: brandColor.withOpacity(0.5)),
        ),
        child: Text(title,
            style: TextStyle(
                color: isSelected ? Colors.white : brandColor,
                fontWeight: FontWeight.bold)),
      ),
    );
  }
}


class SmoothWaveHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height * 0.70);
    path.quadraticBezierTo(0, size.height, size.width * 0.22, size.height);
    path.lineTo(size.width, size.height);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => true;
}
