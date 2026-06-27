import 'package:flutter/material.dart';
import 'package:smart_parking/core/services/api_service.dart';
import 'package:smart_parking/core/utils/user_data.dart';
import 'package:smart_parking/core/widgets/common_widgets.dart';
import 'package:smart_parking/features/auth/find_account_screen.dart';
import 'package:smart_parking/features/auth/signup_screen.dart';
import 'package:smart_parking/features/home/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const Color brand = Color(0xFF334E77);
  final _api    = ApiService();
  final _emailC = TextEditingController();
  final _passC  = TextEditingController();
  bool _obsPass = true, _loading = false;
  String? _emailErr, _passErr;

  @override
  void dispose() { _emailC.dispose(); _passC.dispose(); super.dispose(); }

  Future<void> _onLogin() async {
    final eErr = _emailC.text.trim().isEmpty ? 'Required' : null;
    final pErr = _passC.text.isEmpty ? 'Required' : (_passC.text.length < 6 ? 'Min 6 characters' : null);
    setState(() { _emailErr = eErr; _passErr = pErr; });
    if (eErr != null || pErr != null) return;

    setState(() => _loading = true);

    final res = await _api.login(
      emailOrUsername: _emailC.text.trim(),
      password: _passC.text,
    );

    setState(() => _loading = false);
    if (!mounted) return;

    if (res['success'] == true) {
      // Sync UserData from server response
      final user = res['user'] as Map<String, dynamic>;
      UserData().saveProfile(
        name:     user['name']     ?? '',
        username: user['username'] ?? '',
        phone:    user['phone']    ?? '',
        email:    user['email']    ?? '',
        dob:      user['dob']      ?? '',
      );
      if (user['balance'] != null) UserData().balance = (user['balance'] as num).toDouble();

      Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(res['error'] ?? 'Login failed'),
        backgroundColor: Colors.red, behavior: SnackBarBehavior.floating));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: brand,
      body: SingleChildScrollView(child: Column(children: [
        Container(width: double.infinity,
          padding: const EdgeInsets.only(top: 60, left: 30, bottom: 20),
          child: const Text('Log In', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold))),
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(color: Colors.white,
              borderRadius: BorderRadius.only(topLeft: Radius.circular(50), bottomRight: Radius.circular(100))),
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: double.infinity, padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: brand, borderRadius: BorderRadius.circular(30)),
              child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Welcome!', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('Access your account to find and reserve parking spots.',
                    style: TextStyle(color: Colors.white70, fontSize: 13)),
              ])),
            const SizedBox(height: 24),
            const Text('Email or Username', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _emailC,
              keyboardType: TextInputType.emailAddress,
              onChanged: (_) => setState(() => _emailErr = null),
              decoration: InputDecoration(errorText: _emailErr, hintText: 'Your email or username',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: brand, width: 2)))),
            const SizedBox(height: 16),
            const Text('Password', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _passC, obscureText: _obsPass,
              onChanged: (_) => setState(() => _passErr = null),
              decoration: InputDecoration(errorText: _passErr, hintText: 'Your password',
                suffixIcon: IconButton(
                  icon: Icon(_obsPass ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                  onPressed: () => setState(() => _obsPass = !_obsPass)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: brand, width: 2)))),
            Align(alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FindAccountScreen())),
                child: const Text('Forgot Password?', style: TextStyle(color: Colors.grey)))),
          ])),
        const SizedBox(height: 30),
        _loading
            ? const CircularProgressIndicator(color: Colors.white)
            : buildMainBtn('Log In', Colors.white, brand, _onLogin),
        const SizedBox(height: 15),
        buildMainBtn('Sign Up', Colors.white, brand, () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => const SignUpScreen()))),
        const SizedBox(height: 20),
        buildOrDivider(),
        const SizedBox(height: 20),
      ])),
    );
  }
}
