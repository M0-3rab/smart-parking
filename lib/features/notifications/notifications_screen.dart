import 'package:flutter/material.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const Color brandColor = Color(0xFF334E77);
  bool isNotificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: brandColor),
            onPressed: () => Navigator.pop(context)),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 45, vertical: 10),
          decoration: BoxDecoration(color: brandColor, borderRadius: BorderRadius.circular(30)),
          child: const Text('Notifications', style: TextStyle(color: Colors.white, fontSize: 18)),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            _notificationItem(
              icon: Icons.notifications_active, title: 'Priority Updates',
              subtitle: 'These are important and useful updates on your live reservation, transactions, and accounts',
              showSwitch: false, iconColor: brandColor,
            ),
            const Divider(height: 40, thickness: 1),
            _notificationItem(
              icon: Icons.notifications_none_rounded, title: 'Notifications',
              subtitle: 'These are important and useful updates on your live reservation, transactions, and accounts',
              showSwitch: true, switchValue: isNotificationsEnabled, iconColor: brandColor,
              onChanged: (value) => setState(() => isNotificationsEnabled = value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _notificationItem({
    required IconData icon, required String title, required String subtitle,
    required bool showSwitch, required Color iconColor,
    bool? switchValue, Function(bool)? onChanged,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(backgroundColor: iconColor, radius: 25,
            child: Icon(icon, color: Colors.white, size: 28)),
        const SizedBox(width: 15),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: brandColor)),
              if (showSwitch)
                Switch(value: switchValue ?? false, onChanged: onChanged, activeColor: brandColor),
            ]),
            const SizedBox(height: 5),
            Text(subtitle, style: const TextStyle(fontSize: 14, color: Colors.grey, height: 1.4)),
          ]),
        ),
      ],
    );
  }
}
