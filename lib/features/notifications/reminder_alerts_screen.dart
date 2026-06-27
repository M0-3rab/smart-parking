import 'package:flutter/material.dart';
import 'package:smart_parking/features/session/parking_session_screen.dart';
import 'package:smart_parking/features/session/parking_session_screen.dart';
import 'package:smart_parking/features/offers/select_option_screen.dart';
import 'dart:async';

class ReminderAlertsScreen extends StatefulWidget {
  const ReminderAlertsScreen({super.key});

  @override
  State<ReminderAlertsScreen> createState() => _ReminderAlertsScreenState();
}

class _ReminderAlertsScreenState extends State<ReminderAlertsScreen> {
  bool _isNotificationVisible = true;

  @override
  Widget build(BuildContext context) {
    final Color mainThemeColor = const Color(0xFF334E77);
    final Color bgColor = const Color(0xFFF8FAFC);
    final Color alertRed = const Color(0xFFB94545);
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: mainThemeColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 8),
          decoration: BoxDecoration(
            color: mainThemeColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            "NOTIFICATIONS",
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.2),
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 30),
            const Text(
              "Recent Activity",
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B)),
            ),
            const SizedBox(height: 5),
            const Text(
              "Stay updated with your parking and payments",
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 30),
            _buildNotificationCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _buildIconContainer(Icons.notifications_active,
                          const Color(0xFFFFE4E4), alertRed),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("ALERT",
                                    style: TextStyle(
                                        color: alertRed,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12)),
                                const Text("2 mins ago",
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 11)),
                              ],
                            ),
                            const Text("Time is almost up!",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 17)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Your parking session at Zone B-4 expires in 5 minutes. Avoid fines by extending now.",
                    style: TextStyle(
                        color: Colors.black54, fontSize: 13, height: 1.4),
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerRight,
                    child: _buildSmallButton(
                      "Extend Time",
                      mainThemeColor,
                      isFilled: true,
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    const ParkingSessionScreen()));
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),
            if (_isNotificationVisible) 
              _buildNotificationCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 25,
                          backgroundImage:
                              NetworkImage('https://via.placeholder.com/150'),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("PAYMENT REQUEST",
                                      style: TextStyle(
                                          color: Color(0xFF64748B),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11)),
                                  Text("1 hour ago",
                                      style: TextStyle(
                                          color: Colors.grey, fontSize: 11)),
                                ],
                              ),
                              const Text("Split Request",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Sara sent a request to split the 120 EGP parking fee for Downtown Garage.",
                      style: TextStyle(
                          color: Colors.black54, fontSize: 13, height: 1.4),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _buildSmallButton(
                          "Decline",
                          Colors.grey[200]!,
                          isFilled: false,
                          textColor: Colors.black87,
                          onTap: () {
                            setState(() {
                              _isNotificationVisible =
                                  false;
                            });
                          },
                        ),
                        const SizedBox(width: 12),
                        _buildSmallButton(
                          "Accept",
                          mainThemeColor,
                          isFilled: true,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const SelectOptionScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildIconContainer(IconData icon, Color bgColor, Color iconColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
      child: Icon(icon, color: iconColor, size: 22),
    );
  }

  Widget _buildSmallButton(String label, Color color,
      {bool isFilled = false, Color? textColor, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isFilled ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
          border: isFilled ? null : Border.all(color: color.withOpacity(0.2)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: textColor ?? (isFilled ? Colors.white : color),
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

