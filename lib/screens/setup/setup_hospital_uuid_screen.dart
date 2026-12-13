import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api/api_client.dart';
import '../../routes/routes.dart';

class SetupHospitalUuidScreen extends StatefulWidget {
  const SetupHospitalUuidScreen({super.key});

  @override
  State<SetupHospitalUuidScreen> createState() =>
      _SetupHospitalUuidScreenState();
}

class _SetupHospitalUuidScreenState extends State<SetupHospitalUuidScreen> {
  final _formKey = GlobalKey<FormState>();
  final _uidCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _api = ApiClient();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _uidCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (!_formKey.currentState!.validate()) return;
    final uid = _uidCtrl.text.trim();
    final password = _passCtrl.text;

    setState(() => _isLoading = true);

    try {
      final result = await _api.verifyHospital(uid, password);
      final status = result['status'] as String? ?? '';
      final error = result['error'] as String?;

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (error != null && error.isNotEmpty) {
        _showErrorPopup('Invalid Credentials', 'The UID or password is incorrect. Please check and try again.');
        return;
      }

      if (status != 'verified') {
        _showErrorPopup('Verification Failed', 'Unable to verify hospital. Please contact support.');
        return;
      }

      final name = result['name'] as String? ?? uid;
      final phone = result['phone'] as String? ?? '';
      final address = result['address'] as String? ?? '';

      _showSuccessPopup(name: name, uid: uid, phone: phone, address: address);
    } on ApiClientException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorPopup('Connection Error', e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorPopup('Error', 'Something went wrong. Please try again.');
    }
  }

  void _showErrorPopup(String title, String message) {
    const supportNumber = '01580-454745';
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        icon: const Icon(Icons.error_outline, color: Colors.red, size: 48),
        title: Text(title, style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message, style: GoogleFonts.manrope(fontSize: 14)),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.support_agent, color: Colors.orange.shade800, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Need Help?',
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: Colors.orange.shade900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Contact our support team to resolve this issue.',
                    style: GoogleFonts.manrope(fontSize: 12, color: Colors.black87),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    'Support: $supportNumber',
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Colors.orange.shade900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('OK', style: GoogleFonts.montserrat(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  void _showSuccessPopup({
    required String name,
    required String uid,
    required String phone,
    required String address,
  }) {
    void doContinue() async {
      Navigator.of(context).pop();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('hospital_uid', uid);
      await prefs.setString('hospital_name', name);
      if (address.isNotEmpty) {
        await prefs.setString('hospital_address', address);
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(AppRoutes.login);
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        icon: const Icon(Icons.verified, color: Color(0xFF12C29E), size: 48),
        title: Text('Hospital Verified', style: GoogleFonts.montserrat(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF12C29E).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF12C29E).withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.local_hospital, color: Color(0xFF12C29E)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          name,
                          style: GoogleFonts.montserrat(fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 16),
                  _infoRow(Icons.badge_outlined, 'UID', uid),
                  const SizedBox(height: 6),
                  _infoRow(Icons.phone_outlined, 'Phone', phone),
                  const SizedBox(height: 6),
                  _infoRow(Icons.location_on_outlined, 'Address', address),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Your hospital has been verified successfully. Click below to continue to login.',
              style: GoogleFonts.manrope(fontSize: 13, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel', style: GoogleFonts.montserrat(fontWeight: FontWeight.w600)),
          ),
          ElevatedButton.icon(
            autofocus: true,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF12C29E),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: doContinue,
            icon: const Icon(Icons.arrow_forward, size: 16),
            label: Text('Continue to Login', style: GoogleFonts.montserrat(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.black54),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: GoogleFonts.manrope(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.w600),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.manrope(fontSize: 12, color: Colors.black87),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildOnboarding(context);
  }

  Widget _buildOnboarding(BuildContext context) {
    const bgTop = Color(0xFF0F9F90);
    const bgBottom = Color(0xFF0A7C74);
    const primary = Color(0xFF0B6FA4);
    const accent = Color(0xFF12C29E);

    final heading = GoogleFonts.montserrat(
      fontSize: 20,
      fontWeight: FontWeight.w800,
      color: primary,
    );
    final body = GoogleFonts.manrope(
      fontSize: 14,
      color: primary.withValues(alpha: 0.85),
      height: 1.5,
    );

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [bgTop, bgBottom],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            _blob(
              const Offset(-140, -120),
              260,
              Colors.white.withValues(alpha: 0.08),
            ),
            _blob(const Offset(220, 540), 320, Colors.white.withValues(alpha: 0.05)),
            _blob(const Offset(340, 80), 180, Colors.white.withValues(alpha: 0.06)),
            const Positioned.fill(
              child: IgnorePointer(child: CustomPaint(painter: _DotsPainter())),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: _card(heading, body, primary, accent),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(TextStyle heading, TextStyle body, Color primary, Color accent) {
    return Card(
      elevation: 20,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: const Color(0xFFE7EEF7).withValues(alpha: 0.9),
          width: 1.1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: accent.withValues(alpha: 0.4),
                          width: 1.2,
                        ),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/img/logo.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Setup Hospital UUID', style: heading),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: accent.withValues(alpha: 0.35)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.verified_user, color: accent, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Use the Hospital UID and password provided by our onboarding team.',
                              style: body.copyWith(
                                fontWeight: FontWeight.w800,
                                color: primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _uidCtrl,
                textInputAction: TextInputAction.next,
                decoration: _fieldDecoration(
                  label: 'Hospital UID',
                  icon: Icons.badge_outlined,
                  primary: primary,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'UID is required';
                  if (v.trim().length < 4) {
                    return 'Must be at least 4 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _passCtrl,
                textInputAction: TextInputAction.done,
                obscureText: _obscurePassword,
                onFieldSubmitted: (_) => _continue(),
                decoration: _fieldDecoration(
                  label: 'Password',
                  icon: Icons.lock_outline,
                  primary: primary,
                ).copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: primary.withValues(alpha: 0.6),
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Password is required';
                  if (v.length < 4) return 'Must be at least 4 characters';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 6,
                    shadowColor: Colors.black26,
                  ),
                  onPressed: _isLoading ? null : _continue,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Verify & Continue',
                          style: heading.copyWith(color: Colors.white, fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String label,
    required IconData icon,
    required Color primary,
  }) {
    final errorColor = Colors.red.shade400;
    final radius = BorderRadius.circular(14);
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: primary.withValues(alpha: 0.7)),
      filled: true,
      fillColor: primary.withValues(alpha: 0.05),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: primary.withValues(alpha: 0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: primary.withValues(alpha: 0.35), width: 1.2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: errorColor.withValues(alpha: 0.8), width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: errorColor, width: 1.2),
      ),
      errorStyle: TextStyle(color: errorColor, fontSize: 12, height: 1.2),
      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
    );
  }

  Widget _blob(Offset offset, double size, Color color) {
    return Positioned(
      left: offset.dx,
      top: offset.dy,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(color: color, blurRadius: 120, spreadRadius: 40),
          ],
        ),
      ),
    );
  }
}

class _DotsPainter extends CustomPainter {
  const _DotsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..style = PaintingStyle.fill;
    const gap = 26.0;
    for (double y = 40; y < size.height; y += gap) {
      for (double x = 30; x < size.width; x += gap) {
        canvas.drawCircle(Offset(x, y), 1.6, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

