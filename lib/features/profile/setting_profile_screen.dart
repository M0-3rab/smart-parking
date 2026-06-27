import 'package:flutter/material.dart';
import 'package:smart_parking/core/services/api_service.dart';
import 'package:flutter/services.dart';
import 'package:smart_parking/core/utils/user_data.dart';
import 'package:smart_parking/features/auth/find_account_screen.dart';
import 'package:smart_parking/features/auth/login_screen.dart';

// ═══════════════════════════════════════════════════════════
// SETTING PROFILE SCREEN
// ═══════════════════════════════════════════════════════════
class SettingProfileScreen extends StatefulWidget {
  const SettingProfileScreen({super.key});
  @override
  State<SettingProfileScreen> createState() => _SettingProfileScreenState();
}

class _SettingProfileScreenState extends State<SettingProfileScreen> {
  static const Color brandColor = Color(0xFF334E77);
  final _user = UserData();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _usernameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _dobCtrl;

  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl     = TextEditingController(text: _user.name);
    _usernameCtrl = TextEditingController(text: _user.username);
    _emailCtrl    = TextEditingController(text: _user.email);
    _phoneCtrl    = TextEditingController(text: _user.phone);
    _dobCtrl      = TextEditingController(text: _user.dob);

    for (final c in [_nameCtrl, _usernameCtrl, _emailCtrl, _phoneCtrl, _dobCtrl]) {
      c.addListener(() => setState(() => _hasChanges = true));
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _usernameCtrl.dispose(); _emailCtrl.dispose();
    _phoneCtrl.dispose(); _dobCtrl.dispose();
    super.dispose();
  }

  void _saveProfile() {
    // basic validation
    if (_nameCtrl.text.trim().isEmpty) {
      _snack('Name cannot be empty', Colors.red); return;
    }
    _user.saveProfile(
      name:     _nameCtrl.text.trim(),
      username: _usernameCtrl.text.trim(),
      phone:    _phoneCtrl.text.trim(),
      email:    _emailCtrl.text.trim(),
      dob:      _dobCtrl.text.trim(),
    );
    setState(() => _hasChanges = false);
    _snack('Profile saved successfully ✓', Colors.green);
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color, behavior: SnackBarBehavior.floating),
    );
  }

  void _showImagePickerDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: 150, margin: const EdgeInsets.all(12), padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          _pickerOption(Icons.camera_alt_outlined, 'Take a picture'),
          _pickerOption(Icons.insert_drive_file_outlined, 'Upload file'),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: brandColor, elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () {
            if (_hasChanges) {
              _showUnsavedDialog();
            } else {
              Navigator.pop(context);
            }
          },
        ),
        title: const Text('Setting profile', style: TextStyle(color: Colors.white, fontSize: 18)),
        centerTitle: true,
        actions: [
          if (_hasChanges)
            TextButton(
              onPressed: _saveProfile,
              child: const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header image + avatar
            Stack(alignment: Alignment.bottomCenter, clipBehavior: Clip.none, children: [
              GestureDetector(
                onTap: _showImagePickerDialog,
                child: Container(
                  height: 140, width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFF90B9EF),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(45)),
                  ),
                  child: const Center(child: Icon(Icons.camera_alt, color: Colors.white54, size: 32)),
                ),
              ),
              Positioned(
                bottom: -45,
                child: GestureDetector(
                  onTap: _showImagePickerDialog,
                  child: Container(
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 4)),
                    child: const CircleAvatar(
                      radius: 55, backgroundColor: Colors.white,
                      child: Icon(Icons.person, size: 65, color: Colors.grey),
                    ),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 60),

            // Name displayed live
            Text(_nameCtrl.text.isEmpty ? 'Your Name' : _nameCtrl.text,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text('@${_usernameCtrl.text}',
                style: const TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 5),
            Container(width: 60, height: 1.5, color: Colors.grey[400]),

            // Form fields
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(color: brandColor, borderRadius: BorderRadius.circular(40)),
                child: Column(children: [
                  _editField('Full Name', _nameCtrl,
                      formatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))]),
                  _editField('Username', _usernameCtrl,
                      formatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_]'))]),
                  _editField('Phone', _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      formatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-() ]'))]),
                  _editField('Email', _emailCtrl, keyboardType: TextInputType.emailAddress),
                  _editField('Date of Birth', _dobCtrl, readOnly: true,
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime(2001, 2, 23),
                        firstDate: DateTime(1950),
                        lastDate: DateTime.now(),
                        builder: (ctx, child) => Theme(
                          data: Theme.of(ctx).copyWith(
                            colorScheme: const ColorScheme.light(primary: brandColor),
                          ),
                          child: child!,
                        ),
                      );
                      if (picked != null) {
                        final months = ['January','February','March','April','May','June',
                          'July','August','September','October','November','December'];
                        _dobCtrl.text = '${picked.day} ${months[picked.month - 1]} ${picked.year}';
                        setState(() => _hasChanges = true);
                      }
                    },
                  ),
                ]),
              ),
            ),

            // Save button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: SizedBox(
                width: double.infinity, height: 50,
                child: ElevatedButton(
                  onPressed: _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brandColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  ),
                  child: const Text('Save Changes', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Action buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Row(children: [
                Expanded(child: _actionBtn('Change Password', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ChangePasswordVerifyScreen()));
                })),
                const SizedBox(width: 12),
                Expanded(child: _actionBtn('Delete Account', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const DeleteAccountPasswordScreen()));
                })),
              ]),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _showUnsavedDialog() {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Unsaved Changes'),
      content: const Text('You have unsaved changes. Do you want to save before leaving?'),
      actions: [
        TextButton(onPressed: () { Navigator.pop(context); Navigator.pop(context); }, child: const Text('Discard', style: TextStyle(color: Colors.red))),
        TextButton(onPressed: () { Navigator.pop(context); _saveProfile(); Navigator.pop(context); }, child: const Text('Save')),
      ],
    ));
  }

  Widget _editField(String label, TextEditingController ctrl, {
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? formatters,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 4),
        TextField(
          controller: ctrl,
          keyboardType: keyboardType,
          inputFormatters: formatters,
          readOnly: readOnly,
          onTap: onTap,
          style: const TextStyle(color: Colors.white, fontSize: 15),
          onChanged: (_) => setState(() {}), // live update name display
          decoration: const InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(vertical: 8),
            suffixIcon: Icon(Icons.edit, color: Colors.white54, size: 16),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white)),
          ),
        ),
      ]),
    );
  }

  Widget _pickerOption(IconData icon, String title) => GestureDetector(
    onTap: () => Navigator.pop(context),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 40, color: Colors.white),
      const SizedBox(height: 10),
      Text(title, style: const TextStyle(color: Colors.white, fontSize: 13)),
    ]),
  );

  Widget _actionBtn(String title, VoidCallback onTap) => ElevatedButton(
    onPressed: onTap,
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.black,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      padding: const EdgeInsets.symmetric(vertical: 12),
    ),
    child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 13), textAlign: TextAlign.center),
  );
}

// ═══════════════════════════════════════════════════════════
// DELETE ACCOUNT PASSWORD SCREEN
// ═══════════════════════════════════════════════════════════
class DeleteAccountPasswordScreen extends StatefulWidget {
  const DeleteAccountPasswordScreen({super.key});
  @override
  State<DeleteAccountPasswordScreen> createState() => _DeleteAccountPasswordScreenState();
}

class _DeleteAccountPasswordScreenState extends State<DeleteAccountPasswordScreen> {
  final _passwordController = TextEditingController();
  String? _error;
  static const Color brandColor = Color(0xFF334E77);

  @override
  void dispose() { _passwordController.dispose(); super.dispose(); }

  void _validateAndContinue() {
    final v = _passwordController.text;
    if (v.isEmpty) { setState(() => _error = 'Password is required'); return; }
    if (v.length < 6) { setState(() => _error = 'Password must be at least 6 characters'); return; }
    setState(() => _error = null);
    Navigator.push(context, MaterialPageRoute(builder: (_) => const DeleteConfirmationTermsScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0,
          leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: brandColor, size: 20),
              onPressed: () => Navigator.pop(context))),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(color: brandColor, borderRadius: BorderRadius.circular(20)),
            child: const Text('DELETE ACCOUNT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
          const SizedBox(height: 30),
          const Text('Please enter your password to confirm account deletion.',
              style: TextStyle(fontSize: 13, height: 1.5)),
          const SizedBox(height: 50),
          TextField(
            controller: _passwordController,
            obscureText: true,
            onChanged: (_) => setState(() => _error = null),
            decoration: InputDecoration(
              hintText: 'Enter your password',
              errorText: _error,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: brandColor, width: 2)),
            ),
          ),
          Align(alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LostPasswordResetScreen())),
              child: const Text('Forgot Password?', style: TextStyle(color: Colors.grey, fontSize: 12)),
            ),
          ),
          const Spacer(),
          SizedBox(width: double.infinity, height: 50,
            child: ElevatedButton(
              onPressed: _validateAndContinue,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
              child: const Text('Continue', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// DELETE CONFIRMATION TERMS
// ═══════════════════════════════════════════════════════════
class DeleteConfirmationTermsScreen extends StatelessWidget {
  const DeleteConfirmationTermsScreen({super.key});
  static const Color brandColor = Color(0xFF334E77);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0,
          leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: brandColor, size: 20),
              onPressed: () => Navigator.pop(context))),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(children: [
          Center(child: Container(
            width: 250, height: 50,
            decoration: BoxDecoration(color: brandColor, borderRadius: BorderRadius.circular(25)),
            child: const Center(child: Text('CONFIRMATION',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
          )),
          const SizedBox(height: 30),
          const Text('Are you sure you want to delete your account? This action is permanent and irreversible.',
              style: TextStyle(fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          Container(padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(20)),
            child: Column(children: [
              _term('All reservation history will be permanently deleted.'),
              _term('Saved spots and preferences will be removed.'),
              _term('Your profile and contact details will be erased.'),
              _term('This action cannot be reversed or recovered.'),
              _term('You will need to create a new account to use the app again.'),
            ]),
          ),
          const SizedBox(height: 40),
          SizedBox(width: double.infinity, height: 50,
            child: ElevatedButton(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AccountDeletedSuccessScreen())),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
              child: const Text('Delete Account', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  static Widget _term(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Icon(Icons.check_box_outline_blank, size: 20, color: brandColor),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: const TextStyle(fontSize: 12, height: 1.4))),
    ]),
  );
}

// ═══════════════════════════════════════════════════════════
// ACCOUNT DELETED SUCCESS
// ═══════════════════════════════════════════════════════════
class AccountDeletedSuccessScreen extends StatelessWidget {
  const AccountDeletedSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF334E77),
      body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(height: 140, width: 140,
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: const Icon(Icons.check, size: 80, color: Color(0xFF334E77))),
        const SizedBox(height: 40),
        const Text('YOUR ACCOUNT HAS\nBEEN DELETED',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        const SizedBox(height: 60),
        GestureDetector(
          onTap: () => Navigator.pushAndRemoveUntil(context,
              MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            decoration: BoxDecoration(border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(30)),
            child: const Text('Back to Login', style: TextStyle(color: Colors.white)),
          ),
        ),
      ])),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// CHANGE PASSWORD - VERIFY
// ═══════════════════════════════════════════════════════════
class ChangePasswordVerifyScreen extends StatefulWidget {
  const ChangePasswordVerifyScreen({super.key});
  @override
  State<ChangePasswordVerifyScreen> createState() => _ChangePasswordVerifyScreenState();
}

class _ChangePasswordVerifyScreenState extends State<ChangePasswordVerifyScreen> {
  final _ctrl = TextEditingController();
  String? _error;
  static const Color brandColor = Color(0xFF334E77);

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0,
          leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: brandColor),
              onPressed: () => Navigator.pop(context))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 300, height: 60,
            decoration: BoxDecoration(color: brandColor, borderRadius: BorderRadius.circular(25)),
            alignment: Alignment.center,
            child: const Text('CHANGE PASSWORD',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          )),
          const SizedBox(height: 30),
          const Text('Please enter your current password to continue.',
              style: TextStyle(color: Colors.black87, fontSize: 13, height: 1.5)),
          const SizedBox(height: 40),
          const Text('Current Password', style: TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 10),
          TextField(
            controller: _ctrl,
            obscureText: true,
            onChanged: (_) => setState(() => _error = null),
            decoration: InputDecoration(
              hintText: 'Enter current password',
              errorText: _error,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: brandColor, width: 2)),
            ),
          ),
          Align(alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordOTPScreen())),
              child: const Text('Forgot Password?', style: TextStyle(color: Colors.grey, fontSize: 12)),
            ),
          ),
          const SizedBox(height: 100),
          Center(child: SizedBox(width: 300, height: 45,
            child: ElevatedButton(
              onPressed: () {
                if (_ctrl.text.isEmpty || _ctrl.text.length < 6) {
                  setState(() => _error = 'Enter your current password (min 6 characters)');
                  return;
                }
                Navigator.push(context, MaterialPageRoute(builder: (_) => const PasswordResetScreen()));
              },
              style: ElevatedButton.styleFrom(backgroundColor: brandColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
              child: const Text('Continue', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          )),
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// PASSWORD RESET
// ═══════════════════════════════════════════════════════════
class PasswordResetScreen extends StatefulWidget {
  const PasswordResetScreen({super.key});
  @override
  State<PasswordResetScreen> createState() => _PasswordResetScreenState();
}

class _PasswordResetScreenState extends State<PasswordResetScreen> {
  final _p1 = TextEditingController();
  final _p2 = TextEditingController();
  bool _obs1 = true, _obs2 = true;
  String? _err1, _err2;
  static const Color brandColor = Color(0xFF334E77);

  @override
  void dispose() { _p1.dispose(); _p2.dispose(); super.dispose(); }

  String? _valPass(String v) {
    if (v.isEmpty) return 'Required';
    if (v.length < 6) return 'Min 6 characters';
    if (!RegExp(r'[A-Z]').hasMatch(v)) return 'Add an uppercase letter';
    if (!RegExp(r'[0-9]').hasMatch(v)) return 'Add a number';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0,
          leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: brandColor),
              onPressed: () => Navigator.pop(context))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 300, height: 60,
            decoration: BoxDecoration(color: brandColor, borderRadius: BorderRadius.circular(25)),
            alignment: Alignment.center,
            child: const Text('NEW PASSWORD',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          )),
          const SizedBox(height: 30),
          _passField('New Password', _p1, _obs1, _err1,
            onToggle: () => setState(() => _obs1 = !_obs1),
            onChanged: (v) => setState(() { _err1 = _valPass(v); if (_p2.text.isNotEmpty) _err2 = _p2.text == v ? null : 'Passwords do not match'; }),
          ),
          const SizedBox(height: 16),
          _passField('Confirm Password', _p2, _obs2, _err2,
            onToggle: () => setState(() => _obs2 = !_obs2),
            onChanged: (v) => setState(() => _err2 = v == _p1.text ? null : 'Passwords do not match'),
          ),
          const SizedBox(height: 20),
          Container(padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(15)),
            child: const Text('Tips: Use uppercase, numbers and symbols for a strong password.',
                style: TextStyle(fontSize: 12, color: Colors.black54, height: 1.4))),
          const SizedBox(height: 40),
          Center(child: SizedBox(width: 300, height: 45,
            child: ElevatedButton(
              onPressed: () {
                final e1 = _valPass(_p1.text);
                final e2 = _p2.text == _p1.text ? null : 'Passwords do not match';
                setState(() { _err1 = e1; _err2 = e2; });
                if (e1 != null || e2 != null) return;
                Navigator.push(context, MaterialPageRoute(builder: (_) => const PasswordSuccessScreen()));
              },
              style: ElevatedButton.styleFrom(backgroundColor: brandColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
              child: const Text('Confirm', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          )),
          const SizedBox(height: 30),
        ]),
      ),
    );
  }

  Widget _passField(String label, TextEditingController ctrl, bool obs, String? err,
      {required VoidCallback onToggle, required void Function(String) onChanged}) =>
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      TextField(
        controller: ctrl, obscureText: obs, onChanged: onChanged,
        decoration: InputDecoration(
          errorText: err,
          suffixIcon: IconButton(
            icon: Icon(obs ? Icons.visibility_off_outlined : Icons.visibility_outlined),
            onPressed: onToggle),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: brandColor, width: 2)),
          errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red)),
        ),
      ),
    ]);
}

// ═══════════════════════════════════════════════════════════
// PASSWORD SUCCESS
// ═══════════════════════════════════════════════════════════
class PasswordSuccessScreen extends StatelessWidget {
  const PasswordSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF334E77),
      body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const CircleAvatar(radius: 50, backgroundColor: Colors.white,
            child: Icon(Icons.check, size: 60, color: Color(0xFF334E77))),
        const SizedBox(height: 30),
        const Text('PASSWORD CHANGED\nSUCCESSFULLY',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 40),
        ElevatedButton(
          onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14)),
          child: const Text('Back to Profile', style: TextStyle(color: Color(0xFF334E77), fontWeight: FontWeight.bold)),
        ),
      ])),
    );
  }
}
