import 'package:flutter/material.dart';
import 'package:smart_parking/core/services/api_service.dart';
import 'package:smart_parking/core/theme/app_theme.dart';
import 'package:smart_parking/core/utils/user_data.dart';
import 'package:smart_parking/features/auth/splash_onboarding_screen.dart';
import 'package:smart_parking/features/home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Parking',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const _StartupRouter(),
    );
  }
}

// ─── Checks saved token and routes accordingly ────────────
class _StartupRouter extends StatefulWidget {
  const _StartupRouter();
  @override
  State<_StartupRouter> createState() => _StartupRouterState();
}

class _StartupRouterState extends State<_StartupRouter> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final api = ApiService();

    // Load saved token from device storage
    await api.loadToken();

    if (!api.isLoggedIn) {
      // No token → show onboarding/login
      if (mounted) {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const SplashScreen()));
      }
      return;
    }

    // Token exists → verify it's still valid by calling /me
    final res = await api.getMe();

    if (!mounted) return;

    if (res['success'] == true) {
      // Token valid → sync user data and go to Home
      final user = res['user'] as Map<String, dynamic>;
      UserData().saveProfile(
        name:     user['name']     ?? '',
        username: user['username'] ?? '',
        phone:    user['phone']    ?? '',
        email:    user['email']    ?? '',
        dob:      user['dob']      ?? '',
      );
      if (user['balance'] != null) {
        UserData().balance = (user['balance'] as num).toDouble();
      }
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const HomeScreen()));
    } else {
      // Token expired or invalid → clear and show login
      await api.logout();
      if (mounted) {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const SplashScreen()));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Loading screen while checking auth
    return const Scaffold(
      backgroundColor: Color(0xFF334E77),
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          CircularProgressIndicator(color: Colors.white),
          SizedBox(height: 20),
          Text('Smart Parking',
              style: TextStyle(color: Colors.white, fontSize: 22,
                  fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }
}
