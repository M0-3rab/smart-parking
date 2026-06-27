import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:smart_parking/core/widgets/common_widgets.dart';
import 'package:smart_parking/features/home/home_screen.dart';

class ScanToParkScreen extends StatefulWidget {
  const ScanToParkScreen({super.key});

  @override
  State<ScanToParkScreen> createState() => _ScanToParkScreenState();
}

class _ScanToParkScreenState extends State<ScanToParkScreen> {
  final Color mainThemeColor = const Color(0xFF435E91);
  bool isScanning = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            onDetect: (capture) {
              if (isScanning) {
                final List<Barcode> barcodes = capture.barcodes;
                if (barcodes.isNotEmpty) {
                  setState(() => isScanning = false);
                  _onCodeScanned(barcodes.first.rawValue);
                }
              }
            },
          ),
          _buildScannerOverlay(),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: buildCommonBottomNav(
                context, 1),
          ),
        ],
      ),
    );
  }

  Widget _buildScannerOverlay() {
    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24),
            ),
            child: const Text(
              "ALIGN QR CODE",
              style: TextStyle(
                  color: Colors.white, fontSize: 12, letterSpacing: 1),
            ),
          ),

          const Spacer(flex: 2),
          Center(
            child: SizedBox(
              width: 220, 
              height: 220,
              child: CustomPaint(painter: ScannerCornersPainter()),
            ),
          ),

          const Spacer(flex: 2),
          const Text(
            "Scan to Park",
            style: TextStyle(
                color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              "Point your camera at the PaySpot QR code located on the terminal or bay marker.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),

          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildRoundButton(Icons.flashlight_on_rounded),
              const SizedBox(width: 20),
              _buildRoundButton(Icons.image_outlined),
            ],
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildRoundButton(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 28),
    );
  }

  void _onCodeScanned(String? code) {
    if (code != null) {
      Navigator.pushReplacementNamed(context, '/timer');
    }
  }
}

class ScannerCornersPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF63A4FF)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    const cornerLength = 40.0;

    canvas.drawPath(
        Path()
          ..moveTo(0, cornerLength)
          ..lineTo(0, 0)
          ..lineTo(cornerLength, 0),
        paint);
    canvas.drawPath(
        Path()
          ..moveTo(size.width - cornerLength, 0)
          ..lineTo(size.width, 0)
          ..lineTo(size.width, cornerLength),
        paint);
    canvas.drawPath(
        Path()
          ..moveTo(0, size.height - cornerLength)
          ..lineTo(0, size.height)
          ..lineTo(cornerLength, size.height),
        paint);
    canvas.drawPath(
        Path()
          ..moveTo(size.width - cornerLength, size.height)
          ..lineTo(size.width, size.height)
          ..lineTo(size.width, size.height - cornerLength),
        paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

