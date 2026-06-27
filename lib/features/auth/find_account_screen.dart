import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smart_parking/core/widgets/common_widgets.dart';
import 'package:smart_parking/features/auth/success_screen.dart';

// ═══════════════════════════════════════════════════════════
// FIND ACCOUNT SCREEN (by email)
// ═══════════════════════════════════════════════════════════
class FindAccountScreen extends StatefulWidget {
  const FindAccountScreen({super.key});
  @override
  State<FindAccountScreen> createState() => _FindAccountScreenState();
}

class _FindAccountScreenState extends State<FindAccountScreen> {
  static const Color brandColor = Color(0xFF334E77);
  final _controller = TextEditingController();
  String? _error;

  String? _validate(String v) {
    if (v.trim().isEmpty) return 'This field is required';
    if (!v.contains('@') && v.trim().length < 3) return 'Enter a valid email or username';
    return null;
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, leading: const BackButton(color: brandColor)),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(children: [
          Container(
            width: 300, height: 60, alignment: Alignment.center,
            decoration: BoxDecoration(color: brandColor, borderRadius: BorderRadius.circular(30)),
            child: const Text('FIND YOUR ACCOUNT',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
          ),
          const SizedBox(height: 25),
          const Text(
            'We can help you change your password. Please enter your email or username to locate your account.',
            style: TextStyle(fontSize: 13, height: 1.5)),
          const SizedBox(height: 40),
          const Align(alignment: Alignment.centerLeft,
              child: Text('Email or Username', style: TextStyle(fontWeight: FontWeight.bold))),
          const SizedBox(height: 10),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.emailAddress,
            onChanged: (_) => setState(() => _error = _validate(_controller.text)),
            decoration: InputDecoration(
              hintText: 'Type your email or username',
              hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
              errorText: _error,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: brandColor)),
              errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.red)),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FindAccountPhoneScreen())),
              child: const Text('Reset by phone number', style: TextStyle(color: brandColor, fontSize: 12)),
            ),
          ),
          const Spacer(),
          SizedBox(width: 300, height: 45,
            child: ElevatedButton(
              onPressed: () {
                final err = _validate(_controller.text);
                setState(() => _error = err);
                if (err == null) {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordOTPScreen()));
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: brandColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              ),
              child: const Text('Continue', style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// FIND ACCOUNT BY PHONE
// ═══════════════════════════════════════════════════════════
class FindAccountPhoneScreen extends StatefulWidget {
  const FindAccountPhoneScreen({super.key});
  @override
  State<FindAccountPhoneScreen> createState() => _FindAccountPhoneScreenState();
}

class _FindAccountPhoneScreenState extends State<FindAccountPhoneScreen> {
  static const Color brandColor = Color(0xFF334E77);
  final _controller = TextEditingController();
  String? _error;

  String? _validate(String v) {
    if (v.trim().isEmpty) return 'Phone number is required';
    final digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10 || digits.length > 15) return 'Enter a valid phone number (10–15 digits)';
    if (!RegExp(r'^\+?[0-9 \-()]+$').hasMatch(v.trim())) return 'Invalid phone format';
    return null;
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, leading: const BackButton(color: brandColor)),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(
            child: Container(
              width: 300, height: 60, alignment: Alignment.center,
              decoration: BoxDecoration(color: brandColor, borderRadius: BorderRadius.circular(30)),
              child: const Text('FIND YOUR ACCOUNT',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
            ),
          ),
          const SizedBox(height: 30),
          const Text(
            'Enter your phone number to locate your account.',
            style: TextStyle(fontSize: 13, height: 1.5)),
          const SizedBox(height: 40),
          const Text('Phone Number', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-() ]'))],
            onChanged: (_) => setState(() => _error = _validate(_controller.text)),
            decoration: InputDecoration(
              hintText: '+20 1XX XXX XXXX',
              hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
              errorText: _error,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: brandColor)),
              errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.red)),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Reset by email', style: TextStyle(color: brandColor)),
            ),
          ),
          const Spacer(),
          Center(
            child: SizedBox(width: 300, height: 45,
              child: ElevatedButton(
                onPressed: () {
                  final err = _validate(_controller.text);
                  setState(() => _error = err);
                  if (err == null) {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordOTPScreen()));
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: brandColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                ),
                child: const Text('Continue', style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// OTP SCREEN
// ═══════════════════════════════════════════════════════════
class ForgotPasswordOTPScreen extends StatefulWidget {
  const ForgotPasswordOTPScreen({super.key});
  @override
  State<ForgotPasswordOTPScreen> createState() => _ForgotPasswordOTPScreenState();
}

class _ForgotPasswordOTPScreenState extends State<ForgotPasswordOTPScreen> {
  static const Color brandColor = Color(0xFF334E77);
  static const String _correctOTP = '12345'; // demo OTP

  final List<TextEditingController> _controllers =
      List.generate(5, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(5, (_) => FocusNode());

  String? _error;
  bool _resendEnabled = false;
  int _resendCountdown = 30;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  void _startResendTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      if (_resendCountdown > 0) {
        setState(() => _resendCountdown--);
        _startResendTimer();
      } else {
        setState(() => _resendEnabled = true);
      }
    });
  }

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    for (final f in _focusNodes) f.dispose();
    super.dispose();
  }

  void _onDigitChanged(int index, String val) {
    if (val.length == 1 && index < 4) {
      _focusNodes[index + 1].requestFocus();
    } else if (val.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    setState(() => _error = null);
  }

  void _verify() {
    final otp = _controllers.map((c) => c.text).join();
    if (otp.length < 5) {
      setState(() => _error = 'Please enter all 5 digits');
      return;
    }
    if (otp != _correctOTP) {
      setState(() => _error = 'Incorrect OTP. Please try again.');
      for (final c in _controllers) c.clear();
      _focusNodes[0].requestFocus();
      return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => const LostPasswordResetScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, leading: const BackButton(color: brandColor)),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(color: brandColor, borderRadius: BorderRadius.circular(20)),
            child: const Text('FORGOT PASSWORD',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 20),
          const Text('ENTER OTP CODE',
              style: TextStyle(fontWeight: FontWeight.bold, color: brandColor, fontSize: 16)),
          const SizedBox(height: 8),
          const Text('Enter the 5-digit code sent to your email/phone.',
              style: TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(5, (i) => SizedBox(
              width: 50,
              child: TextField(
                controller: _controllers[i],
                focusNode: _focusNodes[i],
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: 1,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (v) => _onDigitChanged(i, v),
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: _error != null ? Colors.red.shade50 : Colors.grey.shade100,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: brandColor, width: 2)),
                ),
              ),
            )),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 12)),
            ),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text("Didn't receive code? ", style: TextStyle(color: Colors.grey, fontSize: 13)),
            _resendEnabled
                ? TextButton(
                    onPressed: () {
                      setState(() { _resendEnabled = false; _resendCountdown = 30; _error = null; });
                      for (final c in _controllers) c.clear();
                      _focusNodes[0].requestFocus();
                      _startResendTimer();
                    },
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                    child: const Text('Resend', style: TextStyle(color: brandColor, fontWeight: FontWeight.bold, fontSize: 13)),
                  )
                : Text('Resend in ${_resendCountdown}s',
                    style: const TextStyle(color: Colors.grey, fontSize: 13)),
          ]),
          const Spacer(),
          buildMainBtn('Verify', brandColor, Colors.white, _verify),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// LOST PASSWORD RESET
// ═══════════════════════════════════════════════════════════
class LostPasswordResetScreen extends StatefulWidget {
  const LostPasswordResetScreen({super.key});
  @override
  State<LostPasswordResetScreen> createState() => _LostPasswordResetScreenState();
}

class _LostPasswordResetScreenState extends State<LostPasswordResetScreen> {
  static const Color brandColor = Color(0xFF334E77);
  final _p1 = TextEditingController();
  final _p2 = TextEditingController();
  bool _obs1 = true, _obs2 = true;
  String? _err1, _err2;

  @override
  void dispose() { _p1.dispose(); _p2.dispose(); super.dispose(); }

  String? _validatePass(String v) {
    if (v.isEmpty) return 'Password is required';
    if (v.length < 6) return 'At least 6 characters';
    if (!RegExp(r'[A-Z]').hasMatch(v)) return 'Include at least one uppercase letter';
    if (!RegExp(r'[0-9]').hasMatch(v)) return 'Include at least one number';
    return null;
  }

  String? _validateConfirm(String v) {
    if (v.isEmpty) return 'Please retype your password';
    if (v != _p1.text) return 'Passwords do not match';
    return null;
  }

  void _submit() {
    final e1 = _validatePass(_p1.text);
    final e2 = _validateConfirm(_p2.text);
    setState(() { _err1 = e1; _err2 = e2; });
    if (e1 != null || e2 != null) return;

    Navigator.push(context,
        MaterialPageRoute(builder: (_) => const SuccessScreen(message: 'PASSWORD HAS BEEN CHANGED')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, leading: const BackButton(color: brandColor)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(color: brandColor, borderRadius: BorderRadius.circular(20)),
            child: const Text('RESET PASSWORD',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 20),
          const Text('Enter your new password below.',
              style: TextStyle(fontSize: 13, color: Colors.grey)),
          const SizedBox(height: 30),

          _passField('New Password', _p1, _obs1, _err1,
            onToggle: () => setState(() => _obs1 = !_obs1),
            onChanged: (v) => setState(() { _err1 = _validatePass(v); if (_p2.text.isNotEmpty) _err2 = _validateConfirm(_p2.text); }),
          ),
          const SizedBox(height: 16),
          _passField('Confirm Password', _p2, _obs2, _err2,
            onToggle: () => setState(() => _obs2 = !_obs2),
            onChanged: (v) => setState(() => _err2 = _validateConfirm(v)),
          ),
          const SizedBox(height: 20),
          _tipsBox(),
          const SizedBox(height: 30),
          buildMainBtn('Confirm', brandColor, Colors.white, _submit),
        ]),
      ),
    );
  }

  Widget _passField(String label, TextEditingController ctrl, bool obs, String? err,
      {required VoidCallback onToggle, required void Function(String) onChanged}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      TextField(
        controller: ctrl,
        obscureText: obs,
        onChanged: onChanged,
        decoration: InputDecoration(
          errorText: err,
          suffixIcon: IconButton(
            icon: Icon(obs ? Icons.visibility_off_outlined : Icons.visibility_outlined),
            onPressed: onToggle,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: brandColor, width: 2)),
          errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red)),
        ),
      ),
    ]);
  }

  Widget _tipsBox() => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(15)),
    child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Tips for a good password',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: brandColor)),
      SizedBox(height: 8),
      Text('• Use both upper and lowercase characters\n• Include at least one number\n• Include at least one symbol (# \$ ! % & etc.)',
          style: TextStyle(fontSize: 12, height: 1.5)),
    ]),
  );
}
