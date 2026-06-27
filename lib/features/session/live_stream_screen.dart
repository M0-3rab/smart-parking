import 'package:flutter/material.dart';
import 'package:smart_parking/features/reports/report_screen.dart';

class LiveStreamScreen extends StatelessWidget {
  const LiveStreamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color mainBlueColor = Color(0xFF334E77);
    final Color primaryBlue = const Color(0xFF334E77);
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 80,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: primaryBlue, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
          decoration: BoxDecoration(
            color: primaryBlue,
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Text(
            'LIVE STREAM',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            _buildCameraPreview(context, mainBlueColor),
            const SizedBox(height: 20),
            _buildParkingLotDetails(context, mainBlueColor),
            const SizedBox(height: 20),
            _buildBottomButtons(context, mainBlueColor),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraPreview(BuildContext context, Color mainBlueColor) {
    return Container(
      width: double.infinity,
      height: 260,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1), 
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Image.asset(
              'assets/10.jpg',
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
            ),
            Positioned(
              top: 15,
              left: 15,
              right: 15,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFC0392B),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.circle, color: Colors.white, size: 8),
                        SizedBox(width: 5),
                        Text(
                          "LIVE",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const Text(
                    "14:28:45 GMT+2",
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParkingLotDetails(BuildContext context, Color mainBlueColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05), 
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Parking Lot Details",
                style: TextStyle(
                    color: mainBlueColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 18),
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.info_outline, color: mainBlueColor, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: const [
              Icon(Icons.location_on_outlined, color: Colors.grey, size: 16),
              SizedBox(width: 5),
              Text(
                "Mall of Arabia - Zone A",
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ],
          ),
          const Divider(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text("AVAILABLE SPOTS",
                      style: TextStyle(color: Colors.grey, fontSize: 11)),
                  SizedBox(height: 5),
                  Text("15",
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black)),
                ],
              ),
              _buildAvatarStack(context, mainBlueColor),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarStack(BuildContext context, Color mainBlueColor) {
    return SizedBox(
      width: 100, 
      height: 40,
      child: Stack(
        children: [
          CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white,
              child: ClipOval(child: Image.network('assets/11.jpg'))),
          Positioned(
            left: 22, 
            child: CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white,
                child: ClipOval(child: Image.network('assets/12.jpg'))),
          ),

          Positioned(
            left: 44, 
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFC4DFFF), 
                shape: BoxShape.circle,
                border:
                    Border.all(color: Colors.white, width: 2), 
              ),
              child: const Center(
                child: Text(
                  "+42",
                  style: TextStyle(
                      color: Color(0xFF334E77),
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButtons(BuildContext context, Color mainBlueColor) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CameraLiveViewScreen(),
                ),
              );
            },
            child: _buildIconButton(
                context, mainBlueColor, Icons.fullscreen, "Full Screen"),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const ReportIssueScreen(), 
                ),
              );
            },
            child: _buildIconButton(
                context, mainBlueColor, Icons.report_outlined, "Report Issue",
                isRed: true),
          ),
        ),
      ],
    );
  }

  Widget _buildIconButton(
      BuildContext context, Color mainBlueColor, IconData icon, String text,
      {bool isRed = false}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05), 
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isRed ? const Color(0xFFFFEBEE) : const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: isRed ? Colors.red : mainBlueColor),
          ),
          const SizedBox(height: 10),
          Text(text,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }
}

class CameraLiveViewScreen extends StatelessWidget {
  const CameraLiveViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/10.jpg',
              fit: BoxFit.cover,
            ),
          ),

          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.only(
                  top: 20, left: 10, right: 20, bottom: 10),
              color: Colors.transparent, 
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon:
                        const Icon(Icons.close, color: Colors.white, size: 30),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Row(
                    children: [
                      _buildLiveBadge(),
                      const SizedBox(width: 10),
                      _buildTimestamp(),
                    ],
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(
                        alpha: 0.5) 
                  ],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildCameraInfoRow(
                      const Color(0xFF37474F).withValues(alpha: 0.8)),
                  const SizedBox(height: 40),
                  _buildBottomControlsRow(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraBackground(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      child: Image.asset(
        'assets/10.jpg', 
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildTopOverlay(BuildContext context, Color overlayColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white, size: 30),
            onPressed: () => Navigator.pop(context),
          ),
          Row(
            children: [
              _buildLiveBadge(),
              const SizedBox(width: 10),
              _buildTimestamp(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomOverlay(
      BuildContext context, Color overlayColor, Color cardColor) {
    return Container(
      color: overlayColor, 
      padding: const EdgeInsets.only(left: 30, right: 30, bottom: 30),
      child: Column(
        children: [
          _buildCameraInfoRow(cardColor),
          const SizedBox(height: 50),
          _buildBottomControlsRow(context),
        ],
      ),
    );
  }

  Widget _buildCropMarker() {
    return Container(
      width: 280,
      height: 280,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white, width: 2), 
        borderRadius: BorderRadius.circular(15),
      ),
    );
  }

  Widget _buildLiveBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
          color: const Color(0xFFC0392B),
          borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.circle, color: Colors.white, size: 8),
          SizedBox(width: 5),
          Text("LIVE",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildTimestamp() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20)),
      child: const Text("14:28:45 GMT+2",
          style: TextStyle(color: Colors.white, fontSize: 12)),
    );
  }

  Widget _buildCameraInfoRow(Color cardColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("CAMERA",
                style: TextStyle(color: Colors.grey, fontSize: 10)),
            const SizedBox(height: 5),
            const Text("NORTH_ENT_04",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 15),
            Row(
              children: [
                Container(
                    width: 4,
                    height: 16,
                    decoration: BoxDecoration(
                        color: const Color(0xFFB388FF),
                        borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text("SIGNAL",
                        style: TextStyle(color: Colors.grey, fontSize: 10)),
                    Text("STABLE 4K",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500)),
                  ],
                ),
              ],
            ),
          ],
        ),
        const Spacer(),
        Container(
          width: 130,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: cardColor, borderRadius: BorderRadius.circular(15)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text("ZONE B-4",
                  style: TextStyle(color: Colors.grey, fontSize: 10)),
              SizedBox(height: 5),
              Text("94% Саза сілу",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomControlsRow(context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildBottomIconButton(Icons.screen_rotation_outlined, "Rotate"),
        _buildBottomIconButton(Icons.camera_alt_outlined, "Screenshot"),
        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const ReportIssueScreen()),
            );
          },
          child: _buildBottomIconButton(
              Icons.report_gmailerrorred_outlined, "Report"),
        ),
      ],
    );
  }

  Widget _buildBottomIconButton(IconData icon, String text) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 28), 
        const SizedBox(height: 10),
        Text(text, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }
}

