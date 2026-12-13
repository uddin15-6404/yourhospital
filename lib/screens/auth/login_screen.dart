import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api/api_client.dart';
import '../../routes/routes.dart';
import '../../services/auth_service.dart';
import '../dashboard_screen.dart';
import '../../services/auth_utils.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  final _emailNode = FocusNode();
  final _passNode = FocusNode();
  final _loginNode = FocusNode();
  String _hospitalName = 'Your Hospital Demo';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadHospitalInfo();
  }

  Future<void> _loadHospitalInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('hospital_name');
    if (mounted) {
      setState(() {
        if (name != null && name.isNotEmpty) {
          _hospitalName = name;
        }
      });
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _emailNode.dispose();
    _passNode.dispose();
    _loginNode.dispose();
    super.dispose();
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
                      fontWeight: FontWeight.w700,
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final prefs = await SharedPreferences.getInstance();
    final hospitalUid = prefs.getString('hospital_uid');

    if (hospitalUid == null || hospitalUid.isEmpty) {
      if (!mounted) return;
      _showErrorPopup(
        'Setup Required',
        'Hospital UID not found. Please complete the hospital setup first before logging in.',
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final username = _emailCtrl.text.trim();
      final password = _passCtrl.text;
      await AuthService().login(username, password);

      final roles = await AuthUtils.getRoles();
      if (!mounted) return;
      if (roles.contains('admin')) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const DashboardScreen()),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const DashboardScreen()),
        );
      }
    } on ApiClientException catch (e) {
      if (!mounted) return;
      _showErrorPopup('Login Failed', e.message);
    } catch (e) {
      if (!mounted) return;
      _showErrorPopup('Error', e.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

@override
  Widget build(BuildContext context) {
    const bgTop = Color(0xFF0F9F90);
    const bgBottom = Color(0xFF0A7C74);
    const primary = Color(0xFF0B6FA4);
    const accent = Color(0xFF12C29E);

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
            _blob(const Offset(200, 520), 320, Colors.white.withValues(alpha: 0.05)),
            _blob(const Offset(320, 80), 180, Colors.white.withValues(alpha: 0.06)),
            const Positioned.fill(
              child: IgnorePointer(child: CustomPaint(painter: _DotsPainter())),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8, right: 10),
                  child: Material(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: 'Hospital UUID Setup',
                      onPressed: () {
                        Navigator.of(context).pushNamed(AppRoutes.setupHospitalUuid);
                      },
                      icon: const Icon(Icons.settings, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Text(
                        _hospitalName,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.hindSiliguri(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.25,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: _card(primary, accent),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(Color primary, Color accent) {
    final heading = GoogleFonts.montserrat(
      fontSize: 18,
      fontWeight: FontWeight.w800,
      color: primary,
      letterSpacing: 0.2,
    );
    final body = GoogleFonts.manrope(
      fontSize: 13,
      color: primary.withValues(alpha: 0.85),
      height: 1.4,
    );

    return Card(
      elevation: 24,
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
            children: [
              const SizedBox(height: 6),
              Text('Sign in to continue', style: heading),
              const SizedBox(height: 22),
              FocusTraversalGroup(
                policy: OrderedTraversalPolicy(),
                child: Column(
                  children: [
                    TextFormField(
                      focusNode: _emailNode,
                      textInputAction: TextInputAction.next,
                      onFieldSubmitted: (_) => _passNode.requestFocus(),
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _fieldDecoration(
                        label: 'User Name / ID',
                        icon: Icons.person,
                        primary: primary,
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Enter your user ID or email';
                        }
                        final trimmed = v.trim();
                        if (trimmed.contains('@')) {
                          final emailPattern = RegExp(
                            r'^[\\w\\.\\-]+@[\\w\\-]+\\.[\\w\\.\\-]+$',
                          );
                          if (!emailPattern.hasMatch(trimmed)) {
                            return 'Enter a valid email';
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      focusNode: _passNode,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      controller: _passCtrl,
                      obscureText: _obscure,
                      decoration: _fieldDecoration(
                        label: 'Password',
                        icon: Icons.lock_outline,
                        primary: primary,
                        trailing: IconButton(
                          icon: Icon(
                            _obscure ? Icons.visibility : Icons.visibility_off,
                            color: primary.withValues(alpha: 0.7),
                          ),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Enter password';
                        if (v.length < 4) return 'Minimum 4 characters';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  focusNode: _loginNode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(32),
                    ),
                    elevation: 6,
                    shadowColor: Colors.black26,
                  ),
                  onPressed: _isLoading ? null : _submit,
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
                          'LOGIN',
                          style: heading.copyWith(color: Colors.white, fontSize: 17),
                        ),
                ),
              ),
const SizedBox(height: 14),
              Text(
                'Support: 01580454745',
                style: body.copyWith(
                  fontWeight: FontWeight.w800,
                  color: accent,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Developed by Abbas Uddin Samir',
                style: body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: primary,
                  fontSize: 15,
                ),
              ),
              Text(
                'facebook.com/hackmesamir',
                style: body.copyWith(
                  color: primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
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
    Widget? trailing,
  }) {
    final errorColor = Colors.red.shade400;
    final radius = BorderRadius.circular(30);
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: primary.withValues(alpha: 0.7)),
      suffixIcon: trailing,
      filled: true,
      fillColor: primary.withValues(alpha: 0.06),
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
      floatingLabelStyle: TextStyle(color: primary.withValues(alpha: 0.75)),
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

