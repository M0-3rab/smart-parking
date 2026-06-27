import 'package:flutter/material.dart';
import 'package:smart_parking/core/services/api_service.dart';
import 'package:smart_parking/core/utils/user_data.dart';
import 'package:smart_parking/features/auth/login_screen.dart';
import 'package:smart_parking/features/profile/setting_profile_screen.dart';
import 'package:smart_parking/features/notifications/notifications_screen.dart';

// ═══════════════════════════════════════════════════════════
// PROFILE SCREEN
// ═══════════════════════════════════════════════════════════
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  static const Color brandColor = Color(0xFF334E77);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          GestureDetector(
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (context) => const SettingProfileScreen())),
            child: Container(
              height: 220,
              decoration: const BoxDecoration(
                color: brandColor,
                borderRadius: BorderRadius.only(bottomRight: Radius.circular(80)),
              ),
              padding: const EdgeInsets.only(top: 60, left: 20, right: 20),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(UserData().name,
                            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                        Text(UserData().phone,
                            style: const TextStyle(color: Colors.white70, fontSize: 16)),
                      ],
                    ),
                  ),
                  const CircleAvatar(
                    radius: 40, backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 50, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Accounts', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const Divider(),
                  _listTile(Icons.group, 'Manage accounts', onTap: () {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (context) => const ManageAccountScreen()));
                  }),
                  _listTile(Icons.notifications, 'Notification', onTap: () {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (context) => const NotificationsScreen()));
                  }),
                  const SizedBox(height: 30),
                  const Text('General', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const Divider(),
                  _listTile(Icons.key, 'Privacy Policy', onTap: () {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (context) => const PrivacyPolicyScreen()));
                  }),
                  _listTile(Icons.description, 'Terms of Service', onTap: () {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (context) => const TermsOfServiceScreen()));
                  }),
                  const Spacer(),
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.pushAndRemoveUntil(context,
                          MaterialPageRoute(builder: (context) => const LoginScreen()), (route) => false),
                      child: const Text('Logout',
                          style: TextStyle(color: Colors.red, fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _listTile(IconData icon, String title, {VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(icon, color: brandColor),
      title: Text(title, style: const TextStyle(fontSize: 16)),
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
    );
  }
}

// ═══════════════════════════════════════════════════════════
// MANAGE ACCOUNT SCREEN
// ═══════════════════════════════════════════════════════════
class ManageAccountScreen extends StatelessWidget {
  const ManageAccountScreen({super.key});
  static const Color brandColor = Color(0xFF334E77);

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
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
          decoration: BoxDecoration(color: brandColor, borderRadius: BorderRadius.circular(30)),
          child: const Text('Manage Account', style: TextStyle(color: Colors.white, fontSize: 18)),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            _accountOption(
              icon: Icons.logout_rounded, title: 'Log Out',
              subtitle: "Are you sure? You'll have to log in again once you're back.",
              iconColor: brandColor, onTap: () {},
            ),
            const Divider(height: 40, thickness: 1),
            _accountOption(
              icon: Icons.delete_outline_rounded, title: 'Delete Account',
              subtitle: "Your account will be deleted permanently...",
              iconColor: brandColor,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const DeleteAccountPasswordScreen())),
            ),
          ],
        ),
      ),
    );
  }

  Widget _accountOption({
    required IconData icon, required String title, required String subtitle,
    required Color iconColor, required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(backgroundColor: iconColor, radius: 25,
                child: Icon(icon, color: Colors.white, size: 28)),
            const SizedBox(width: 15),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: brandColor)),
                const SizedBox(height: 5),
                Text(subtitle, style: const TextStyle(fontSize: 14, color: Colors.grey, height: 1.4)),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// PRIVACY POLICY SCREEN
// ═══════════════════════════════════════════════════════════
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});
  static const Color brandColor = Color(0xFF334E77);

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
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
          decoration: BoxDecoration(color: brandColor, borderRadius: BorderRadius.circular(30)),
          child: const Text('Privacy Policy', style: TextStyle(color: Colors.white, fontSize: 18)),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header('PRIVACY POLICY', 'EFFECTIVE DATE : 02 JUNI 2023'),
            const SizedBox(height: 30),
            _body('At Spotly, we prioritize the privacy and security of your personal data. This Privacy Policy outlines how we collect, use, and protect your information when you use our application.'),
            const SizedBox(height: 25),
            _section('Collection of Information: ', 'When you use Spotly, we collect various types of personal information, including your account details such as name, email address, and phone number. We also collect payment information and GPS location data to help you find available parking spots nearby.'),
            _section('Use of Information: ', 'We use the information collected to provide and improve Spotly\'s services. This includes managing your account, processing reservations, and facilitating payments.'),
            _section('Sharing of Information: ', 'Spotly does not sell your personal information to third parties. However, we may share your data with trusted third-party service providers who assist us in operating the app.'),
            _section('Data Protection Measures: ', 'We take the security of your personal data seriously. We use industry-standard encryption for sensitive data like payment information during transmission.'),
            _section('Your Rights and Choices: ', 'You have the right to access the personal information we hold about you and request corrections if it is inaccurate. You can also delete your account and the personal data associated with it.'),
            const SizedBox(height: 20),
            _body('Thank you for trusting Spotly with your personal information. We are committed to providing a secure and seamless experience for all our users.'),
            const SizedBox(height: 30),
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFF334E77),
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
              padding: const EdgeInsets.all(30),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text("Spotly Privacy Support",
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text("If you have any questions, contact us at support@spotly.com",
                    style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13)),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(String title, String date) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: brandColor)),
    const SizedBox(height: 8),
    Text(date, style: TextStyle(fontSize: 12, color: Colors.grey[600], letterSpacing: 1.1)),
  ]);

  Widget _body(String text) => Text(text, style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.5));

  Widget _section(String title, String body) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: brandColor)),
      const SizedBox(height: 8),
      Text(body, style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.5)),
    ]),
  );
}

// ═══════════════════════════════════════════════════════════
// TERMS OF SERVICE SCREEN
// ═══════════════════════════════════════════════════════════
class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});
  static const Color brandColor = Color(0xFF334E77);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: brandColor, size: 20),
            onPressed: () => Navigator.pop(context)),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
          decoration: BoxDecoration(color: brandColor, borderRadius: BorderRadius.circular(30)),
          child: const Text('Terms of Service',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(25.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Column(children: [
                    const Text('SPOTLY', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: brandColor)),
                    const SizedBox(height: 5),
                    Text('TERMS OF SERVICE AND TERMS OF USE', style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                  ])),
                  const SizedBox(height: 30),
                  _normal('Welcome to Spotly!'),
                  const SizedBox(height: 20),
                  _normal('By using our application, you agree to these terms and conditions. Please read them carefully before proceeding.'),
                  const SizedBox(height: 20),
                  _normal('Spotly is a platform designed to help users find and reserve parking spaces conveniently in participating malls. By creating an account, you confirm that you are at least 18 years old.'),
                  const SizedBox(height: 30),
                  const Text('Key Terms:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: brandColor)),
                  const SizedBox(height: 20),
                  _numberedSection('1. Reservations:', ['Spotly allows flexible parking reservations without time restrictions.', 'Adhere to the parking rules set by mall operators.', 'Cancellations or modifications may incur fees based on mall policies.']),
                  _numberedSection('2. Payments:', ["Use Spotly's top-up system to pay for reservations.", 'Refunds for unused balances or canceled reservations are subject to processing fees.']),
                  _numberedSection('3. Liability:', ['Spotly is not responsible for issues within the parking facilities, including theft, damages, or operational failures.']),
                ],
              ),
            ),
            _blackFooter(),
          ],
        ),
      ),
    );
  }

  Widget _normal(String text) => Text(text, style: const TextStyle(fontSize: 14, height: 1.6, color: Colors.black87), textAlign: TextAlign.justify);

  Widget _numberedSection(String title, List<String> bullets) => Padding(
    padding: const EdgeInsets.only(bottom: 25.0),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: brandColor)),
      const SizedBox(height: 10),
      ...bullets.map((b) => Padding(
        padding: const EdgeInsets.only(left: 10.0, bottom: 8.0),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('• ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: brandColor)),
          Expanded(child: Text(b, style: const TextStyle(fontSize: 14, height: 1.5, color: Colors.black87))),
        ]),
      )),
    ]),
  );

  Widget _blackFooter() => Container(
    width: double.infinity,
    decoration: const BoxDecoration(
      color: Color(0xFF1E1E1E),
      borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
    ),
    padding: const EdgeInsets.all(30),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FooterCol('Company', ['About', 'Services', 'Blog']),
          _FooterCol('Be Part of Us', ['Partners']),
          _FooterCol('Reach Out', ['Help Center', 'Our Location']),
        ],
      ),
      const SizedBox(height: 35),
      const Icon(Icons.facebook, color: Colors.white, size: 35),
      const SizedBox(height: 35),
      _storeBtn('App Store'),
      const SizedBox(height: 12),
      _storeBtn('Play Store'),
    ]),
  );

  Widget _storeBtn(String label) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 15),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(35)),
    child: Text(label, textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF334E77))),
  );
}

class _FooterCol extends StatelessWidget {
  final String title;
  final List<String> items;
  const _FooterCol(this.title, this.items);

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
      const SizedBox(height: 15),
      ...items.map((item) => Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Text(item, style: const TextStyle(color: Colors.white70, fontSize: 13)),
      )),
    ]);
  }
}
