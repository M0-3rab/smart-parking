import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smart_parking/core/services/api_service.dart';
import 'package:smart_parking/core/utils/user_data.dart';
import 'package:smart_parking/core/widgets/common_widgets.dart';
import 'package:smart_parking/features/auth/success_screen.dart';
import 'package:smart_parking/features/profile/setting_profile_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  static const Color brand = Color(0xFF334E77);
  final _api = ApiService();

  final _nameCtrl     = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _phoneCtrl    = TextEditingController();
  final _emailCtrl    = TextEditingController();
  final _passCtrl     = TextEditingController();
  final _confirmCtrl  = TextEditingController();

  bool _obsPass = true, _obsConfirm = true, _loading = false;
  bool _passStrong = false, _usernameAvail = false, _passMatch = false;
  String? _nameErr, _usernameErr, _phoneErr, _emailErr, _passErr, _confirmErr;

  @override
  void dispose() {
    _nameCtrl.dispose(); _usernameCtrl.dispose(); _phoneCtrl.dispose();
    _emailCtrl.dispose(); _passCtrl.dispose(); _confirmCtrl.dispose();
    super.dispose();
  }

  String? _valName(String v) {
    if (v.trim().isEmpty) return 'Required';
    if (v.trim().length < 3) return 'Min 3 characters';
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(v.trim())) return 'Letters only';
    return null;
  }
  String? _valUsername(String v) {
    if (v.trim().isEmpty) return 'Required';
    if (v.trim().length < 3) return 'Min 3 characters';
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(v.trim())) return 'Letters, numbers & _ only';
    return null;
  }
  String? _valPhone(String v) {
    final d = v.replaceAll(RegExp(r'\D'), '');
    if (v.trim().isEmpty) return 'Required';
    if (d.length < 10 || d.length > 15) return 'Enter valid phone (10-15 digits)';
    return null;
  }
  String? _valEmail(String v) {
    if (v.trim().isEmpty) return 'Required';
    if (!RegExp(r'^[\w.\-]+@[\w\-]+\.[a-z]{2,}$').hasMatch(v.trim())) return 'Invalid email';
    return null;
  }
  String? _valPass(String v) {
    if (v.isEmpty) return 'Required';
    if (v.length < 6) return 'Min 6 characters';
    if (!RegExp(r'[A-Z]').hasMatch(v)) return 'Add uppercase letter';
    if (!RegExp(r'[0-9]').hasMatch(v)) return 'Add a number';
    return null;
  }

  bool _validateAll() {
    setState(() {
      _nameErr    = _valName(_nameCtrl.text);
      _usernameErr= _valUsername(_usernameCtrl.text);
      _phoneErr   = _valPhone(_phoneCtrl.text);
      _emailErr   = _valEmail(_emailCtrl.text);
      _passErr    = _valPass(_passCtrl.text);
      _confirmErr = _confirmCtrl.text != _passCtrl.text ? 'Passwords do not match' : null;
    });
    return [_nameErr, _usernameErr, _phoneErr, _emailErr, _passErr, _confirmErr]
        .every((e) => e == null);
  }

  Future<void> _onSubmit() async {
    if (!_validateAll()) return;
    setState(() => _loading = true);

    final res = await _api.register(
      name:     _nameCtrl.text.trim(),
      username: _usernameCtrl.text.trim(),
      email:    _emailCtrl.text.trim(),
      phone:    _phoneCtrl.text.trim(),
      password: _passCtrl.text,
    );

    setState(() => _loading = false);

    if (!mounted) return;

    if (res['success'] == true) {
      // Save to local UserData for immediate use
      final user = res['user'] as Map<String, dynamic>;
      UserData().saveProfile(
        name:     user['name'] ?? '',
        username: user['username'] ?? '',
        phone:    user['phone'] ?? '',
        email:    user['email'] ?? '',
        dob:      user['dob'] ?? '',
      );
      if (user['balance'] != null) UserData().balance = (user['balance'] as num).toDouble();

      if (mounted) {
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const SuccessScreen(message: 'Account Created Successfully')));
        Future.delayed(const Duration(seconds: 3), () {
          if (context.mounted) {
            Navigator.pushAndRemoveUntil(context,
                MaterialPageRoute(builder: (_) => const SettingProfileScreen()),
                (_) => false);
          }
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(res['error'] ?? 'Registration failed'),
        backgroundColor: Colors.red, behavior: SnackBarBehavior.floating));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: brand,
      body: SingleChildScrollView(
        child: Column(children: [
          Container(width: double.infinity,
            padding: const EdgeInsets.only(top: 60, left: 30, bottom: 20),
            child: const Text('Sign Up',
                style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold))),
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(color: Colors.white,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(50),
                    bottomRight: Radius.circular(100))),
            padding: const EdgeInsets.all(25),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _field('Full Name', _nameCtrl, _nameErr,
                  fmt: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))],
                  onChanged: (_) => setState(() => _nameErr = _valName(_nameCtrl.text))),
              _field('Username', _usernameCtrl, _usernameErr,
                  fmt: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_]'))],
                  onChanged: (v) { final e = _valUsername(v); setState(() { _usernameErr = e; _usernameAvail = e == null && v.isNotEmpty; }); }),
              if (_usernameAvail && _usernameErr == null)
                const Text('✓ Username available', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
              _field('Phone', _phoneCtrl, _phoneErr,
                  kt: TextInputType.phone,
                  fmt: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-() ]'))],
                  onChanged: (_) => setState(() => _phoneErr = _valPhone(_phoneCtrl.text))),
              _field('Email', _emailCtrl, _emailErr,
                  kt: TextInputType.emailAddress,
                  onChanged: (_) => setState(() => _emailErr = _valEmail(_emailCtrl.text))),
              // Password
              _passField('Password', _passCtrl, _obsPass, _passErr,
                onToggle: () => setState(() => _obsPass = !_obsPass),
                onChanged: (v) { final e = _valPass(v); setState(() { _passErr = e; _passStrong = e == null; if (_confirmCtrl.text.isNotEmpty) _confirmErr = _confirmCtrl.text == v ? null : 'Passwords do not match'; }); }),
              if (_passStrong) const Text('✓ Strong password', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
              _passField('Confirm Password', _confirmCtrl, _obsConfirm, _confirmErr,
                onToggle: () => setState(() => _obsConfirm = !_obsConfirm),
                onChanged: (v) { setState(() { _confirmErr = v == _passCtrl.text ? null : 'Passwords do not match'; _passMatch = _confirmErr == null && v.isNotEmpty; }); }),
              if (_passMatch) const Text('✓ Passwords match', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
            ]),
          ),
          const SizedBox(height: 30),
          _loading
              ? const CircularProgressIndicator(color: Colors.white)
              : buildMainBtn('Create Account', Colors.white, brand, _onSubmit),
          const SizedBox(height: 40),
        ]),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, String? err, {
    TextInputType kt = TextInputType.text,
    List<TextInputFormatter>? fmt,
    void Function(String)? onChanged,
  }) =>
    Padding(padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 5),
        TextField(controller: ctrl, keyboardType: kt, inputFormatters: fmt, onChanged: onChanged,
          decoration: InputDecoration(errorText: err,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: brand, width: 2)),
            errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: Colors.red)))),
      ]));

  Widget _passField(String label, TextEditingController ctrl, bool obs, String? err,
      {required VoidCallback onToggle, required void Function(String) onChanged}) =>
    Padding(padding: const EdgeInsets.only(bottom: 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 5),
        TextField(controller: ctrl, obscureText: obs, onChanged: onChanged,
          decoration: InputDecoration(errorText: err,
            suffixIcon: IconButton(icon: Icon(obs ? Icons.visibility_off_outlined : Icons.visibility_outlined), onPressed: onToggle),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: brand, width: 2)),
            errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: Colors.red)))),
      ]));
}
