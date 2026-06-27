import 'package:flutter/material.dart';
import 'package:smart_parking/core/theme/app_theme.dart';
import 'package:smart_parking/features/home/home_screen.dart';
import 'package:smart_parking/features/session/scan_to_park_screen.dart';
import 'package:smart_parking/features/session/my_activity_screen.dart';

// ─── Main Button ───────────────────────────────────────────────────────────────
Widget buildMainBtn(
        String label, Color bgColor, Color textColor, VoidCallback onTap) =>
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: SizedBox(
        width: double.infinity,
        height: 55,
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: bgColor,
            foregroundColor: textColor,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
          child: Text(label,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
      ),
    );

// ─── Or Divider ────────────────────────────────────────────────────────────────
Widget buildOrDivider() => const Padding(
      padding: EdgeInsets.symmetric(horizontal: 50),
      child: Row(children: [
        Expanded(child: Divider(color: Colors.grey)),
        Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Text("or", style: TextStyle(color: Colors.white))),
        Expanded(child: Divider(color: Colors.grey))
      ]),
    );

// ─── Bottom Navigation Bar ─────────────────────────────────────────────────────
Widget buildCommonBottomNav(BuildContext context, int currentIndex) {
  return Container(
    width: MediaQuery.of(context).size.width,
    height: 80,
    decoration: const BoxDecoration(
        color: AppColors.brand,
        borderRadius: BorderRadius.vertical(top: Radius.circular(35))),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _navItem(context, 0, Icons.home_filled, "Home", currentIndex),
        _navItem(context, 1, Icons.qr_code_scanner, "Scan", currentIndex),
        _navItem(context, 2, Icons.history, "Activity", currentIndex),
      ],
    ),
  );
}

Widget _navItem(BuildContext context, int index, IconData icon, String label,
    int currentIndex) {
  bool isSelected = (index == currentIndex);
  return GestureDetector(
    onTap: () {
      if (index == currentIndex) return;
      if (index == 0) {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (context) => const HomeScreen()));
      } else if (index == 1) {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (context) => const ScanToParkScreen()));
      } else if (index == 2) {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (context) => const MyActivityScreen()));
      }
    },
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: isSelected ? AppColors.brand : Colors.white70,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 12),
        ),
      ],
    ),
  );
}
