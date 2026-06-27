import 'package:flutter/material.dart';
import 'package:smart_parking/features/chat/chat_screen.dart';
import 'package:smart_parking/features/notifications/reminder_alerts_screen.dart';
import 'package:smart_parking/features/session/my_activity_screen.dart';
import 'dart:async';

class TransactionSuccessScreen extends StatelessWidget {
  final double amount;
  final String userName;
  final String date;
  final String reference;
  const TransactionSuccessScreen({
    super.key,
    this.amount = 80.0, 
    this.userName = "John D.", 
    this.date = "March 24, 2026", 
    this.reference = "#REC-4402", 
  });

  @override
  Widget build(BuildContext context) {
    final Color appMainColor = const Color(0xFF334E77);
    final Color bgColor = const Color(0xFFF5F7FA);
    final Color textColor = const Color(0xFF334E77);
    final Color secondaryTextColor = Colors.grey[600]!;
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: InkWell(
          onTap: () => Navigator.pop(context),
          child: Icon(Icons.arrow_back_ios_new, color: textColor, size: 22),
        ),
        titleSpacing: 0,
        centerTitle: false,
        title: _buildNeumorphicHeader(textColor),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Center(child: _buildNeumorphicCheckmark(bgColor)),
            const SizedBox(height: 40),
            Text(
              "${amount.toStringAsFixed(0)} EGP",
              style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                  letterSpacing: -1),
            ),
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                "Successfully added to your PaySpot wallet",
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 14, color: secondaryTextColor, height: 1.5),
              ),
            ),
            const SizedBox(height: 50),
            _buildNeumorphicDetailsCard(bgColor, secondaryTextColor, textColor),
            const SizedBox(height: 50),
            _buildNeumorphicHomeButton(appMainColor, context),
          ],
        ),
      ),
    );
  }

  Widget _buildNeumorphicHeader(Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(right: 70), 
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            color: textColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                  color: textColor.withValues(alpha: 0.2),
                  blurRadius: 5,
                  offset: const Offset(0, 3)),
            ],
          ),
          child: const Text("PAYMENT SUCCESS",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5)),
        ),
      ),
    );
  }

  Widget _buildNeumorphicCheckmark(Color bgColor) {
    return Container(
      width: 140,
      height: 140,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 15,
              offset: const Offset(8, 8)),
          BoxShadow(
              color: Colors.white.withValues(alpha: 0.7),
              blurRadius: 15,
              offset: const Offset(-8, -8)),
        ],
      ),
      child: Center(
        child: Container(
          width: 50,
          height: 50,
          decoration: const BoxDecoration(
            color: Color(0xFF4A90E2),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, color: Colors.white, size: 30),
        ),
      ),
    );
  }

  Widget _buildNeumorphicDetailsCard(
      Color bgColor, Color secondaryTextColor, Color textColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 15,
              offset: const Offset(5, 5)),
          BoxShadow(
              color: Colors.white.withValues(alpha: 0.6),
              blurRadius: 15,
              offset: const Offset(-5, -5)),
        ],
      ),
      child: Column(
        children: [
          _buildDetailRow("FROM", userName, secondaryTextColor, textColor),
          _buildInwardShadowDivider(),
          _buildDetailRow("DATE", date, secondaryTextColor, textColor),
          _buildInwardShadowDivider(),
          _buildDetailRow(
              "REFERENCE", reference, secondaryTextColor, textColor),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
      String title, String value, Color secondaryTextColor, Color textColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: TextStyle(
                fontSize: 12,
                color: secondaryTextColor,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5)),
        Text(value,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.bold, color: textColor)),
      ],
    );
  }

  Widget _buildInwardShadowDivider() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 18),
      height: 1,
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFFE1E8EE),
        boxShadow: [
          BoxShadow(color: Colors.white, blurRadius: 1, offset: Offset(0, 1)),
        ],
      ),
    );
  }

  Widget _buildNeumorphicHomeButton(Color appMainColor, BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
                color: appMainColor.withValues(alpha: 0.2),
                blurRadius: 10,
                offset: const Offset(0, 5)),
          ],
        ),
        child: ElevatedButton(
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                  builder: (context) =>
                      const TenantTrackerScreen(bookedHours: 2)),
              (route) => false, 
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: appMainColor,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: const Text(
            "Tenant Tracker",
            style: TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}

class TenantTrackerScreen extends StatefulWidget {
  final int bookedHours;
  const TenantTrackerScreen({super.key, required this.bookedHours});

  @override
  State<TenantTrackerScreen> createState() => _TenantTrackerScreenState();
}

class _TenantTrackerScreenState extends State<TenantTrackerScreen> {
  late int _totalSecondsRemaining;
  late int _initialTotalSeconds;
  Timer? _timer;
  final Color mainThemeColor = const Color(0xFF334E77);

  @override
  void initState() {
    super.initState();
    _totalSecondsRemaining = widget.bookedHours * 3600;
    _initialTotalSeconds = _totalSecondsRemaining;
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_totalSecondsRemaining > 0) {
        setState(() => _totalSecondsRemaining--);
      } else {
        _timer?.cancel();
        _navigateToSummary();
      }
    });
  }

  String _formatFullTime(int totalSeconds) {
    int hours = totalSeconds ~/ 3600;
    int minutes = (totalSeconds % 3600) ~/ 60;
    int seconds = totalSeconds % 60;
    return "${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
  }

  void _navigateToSummary() {
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => CheckOutSummaryScreen(
            totalTimeSpent: _formatFullTime(_initialTotalSeconds),
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: mainThemeColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
              color: mainThemeColor, borderRadius: BorderRadius.circular(20)),
          child: const Text("TENANT TRACKER",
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
            _buildNeumorphicCard(
              child: ListTile(
                leading: _buildProfileAvatar("JS"),
                title: const Text("John Smith",
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                subtitle: const Text("Mall of Arabia - Zone A-402",
                    style: TextStyle(fontSize: 12)),
              ),
            ),
            const SizedBox(height: 40),
            _buildCircularTimer(),
            const SizedBox(height: 40),
            Row(
              children: [
                Expanded(
                    child: _buildSmallStatCard(
                        "TIME ELAPSED",
                        _formatFullTime(
                            _initialTotalSeconds - _totalSecondsRemaining),
                        mainThemeColor)),
                const SizedBox(width: 15),
                Expanded(
                    child: _buildSmallStatCard(
                        "REMAINING",
                        _formatFullTime(_totalSecondsRemaining),
                        const Color(0xFFB94545))),
              ],
            ),
            const SizedBox(height: 30),
            _buildActionCard(
              Icons.notifications_none,
              "Send Reminder Alert",
              mainThemeColor,
              isFullWidth: true,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const ReminderAlertsScreen()),
                );
              },
            ),

            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildActionCard(
                    Icons.chat_bubble_outline,
                    "Quick Chat",
                    mainThemeColor,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const ChatScreen()),
                      );
                    },
                  ),
                ),

                const SizedBox(width: 20),
                Expanded(
                  child: _buildActionCard(
                    Icons.history,
                    "Log Details",
                    mainThemeColor,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const SessionLogScreen()),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircularTimer() {
    return Container(
      width: 240,
      height: 240,
      decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)]),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 210,
            height: 210,
            child: CircularProgressIndicator(
              value: _initialTotalSeconds > 0
                  ? _totalSecondsRemaining / _initialTotalSeconds
                  : 0,
              strokeWidth: 12,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: AlwaysStoppedAnimation<Color>(mainThemeColor),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("REMAINING",
                  style: TextStyle(
                      color: Colors.grey, letterSpacing: 1.5, fontSize: 10)),
              const SizedBox(height: 5),
              Text(_formatFullTime(_totalSecondsRemaining),
                  style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: mainThemeColor)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(IconData icon, String label, Color color,
      {bool isFullWidth = false, VoidCallback? onTap}) {
    return Container(
      width: isFullWidth ? double.infinity : null,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 15,
              offset: const Offset(6, 6)),
          const BoxShadow(
              color: Colors.white, blurRadius: 15, offset: Offset(-6, -6)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(25),
          child: Padding(
            padding: EdgeInsets.symmetric(
                vertical: isFullWidth ? 18 : 22, horizontal: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(height: 10),
                Text(label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSmallStatCard(String label, String value, Color valueColor) {
    return _buildNeumorphicCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 9,
                  color: Colors.grey,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(value,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: valueColor)),
        ],
      ),
    );
  }

  Widget _buildNeumorphicCard(
      {required Widget child, EdgeInsets padding = const EdgeInsets.all(10)}) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 5))
        ],
      ),
      child: child,
    );
  }

  Widget _buildProfileAvatar(String initials) {
    return Container(
      width: 50,
      height: 50,
      decoration:
          const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFC0D6FF)),
      child: Center(
          child: Text(initials,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: Color(0xFF334E77)))),
    );
  }
}

