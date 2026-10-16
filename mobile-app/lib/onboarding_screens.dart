import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'main.dart';

// ─── Onboarding & Authentication Screens ─────────────────────────────────────

// ══════════════════════════════════════════════════════════════════════════════
// SPLASH SCREEN
// ══════════════════════════════════════════════════════════════════════════════
class SplashOnboardingScreen extends StatefulWidget {
  const SplashOnboardingScreen({super.key});

  @override
  State<SplashOnboardingScreen> createState() => _SplashOnboardingScreenState();
}

class _SplashOnboardingScreenState extends State<SplashOnboardingScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _fadeController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200));
    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MarketProvider>(context, listen: false);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28.0),
            child: Column(
              children: [
                const Spacer(flex: 2),
                // Logo + Brand
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (_, __) => Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [
                        AppColors.gainGreen.withOpacity(0.25 + _pulseController.value * 0.15),
                        AppColors.gainGreen.withOpacity(0.04),
                      ]),
                      border: Border.all(color: AppColors.gainGreen.withOpacity(0.4 + _pulseController.value * 0.2), width: 1.5),
                    ),
                    child: const Icon(Icons.candlestick_chart_rounded, color: AppColors.gainGreen, size: 52),
                  ),
                ),
                const SizedBox(height: 28),
                Text('TradeMentor',
                  style: GoogleFonts.outfit(fontSize: 38, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.5)),
                const SizedBox(height: 10),
                Text('Your AI-Powered Indian\nStock Trading Platform',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(fontSize: 16, color: Colors.white54, height: 1.5)),
                const SizedBox(height: 40),
                // Feature pills
                const Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center,
                  children: [
                    _FeaturePill(icon: Icons.bolt, label: 'Live NSE/BSE'),
                    _FeaturePill(icon: Icons.psychology, label: 'AI Advisor'),
                    _FeaturePill(icon: Icons.show_chart, label: 'Paper Trading'),
                    _FeaturePill(icon: Icons.notifications_active, label: 'Smart Alerts'),
                  ],
                ),
                const Spacer(flex: 2),
                // Buttons
                _GradientButton(
                  label: 'Get Started — Sign In',
                  icon: Icons.arrow_forward_rounded,
                  onTap: () => provider.setScreen('LOGIN'),
                ),
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: () => provider.setScreen('REGISTER'),
                  child: RichText(text: const TextSpan(
                    text: "Don't have an account? ",
                    style: TextStyle(color: Colors.white54, fontSize: 14),
                    children: [TextSpan(text: 'Create one free', style: TextStyle(color: AppColors.gainGreen, fontWeight: FontWeight.bold))],
                  )),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _FeaturePill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white10),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: AppColors.gainGreen, size: 14),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
    ]),
  );
}

class _GradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  const _GradientButton({required this.label, required this.onTap, this.icon});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      height: 54,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [AppColors.gainGreen, AppColors.gainGreen.withGreen(180)]),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: AppColors.gainGreen.withOpacity(0.35), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(label, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
        if (icon != null) ...[const SizedBox(width: 8), Icon(icon, color: Colors.black, size: 20)],
      ]),
    ),
  );
}

// ══════════════════════════════════════════════════════════════════════════════
// LOGIN SCREEN
// ══════════════════════════════════════════════════════════════════════════════
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  final bool _googleLoading = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    final provider = Provider.of<MarketProvider>(context, listen: false);
    final err = await provider.login(_emailCtrl.text.trim(), _passwordCtrl.text.trim());
    if (!mounted) return;
    setState(() => _loading = false);
    if (err == null) {
      provider.setScreen('RISK_QUIZ');
    } else {
      setState(() => _error = err);
    }
  }

  Future<void> _handleGoogleLogin() async {
    final provider = Provider.of<MarketProvider>(context, listen: false);
    showGoogleAccountPicker(context, provider, (err) {
      if (!mounted) return;
      if (err == null) {
        provider.setScreen('RISK_QUIZ');
      } else {
        setState(() => _error = err);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MarketProvider>(context, listen: false);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back
                GestureDetector(
                  onTap: () => provider.setScreen('SPLASH'),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white10)),
                    child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                  ),
                ),
                const SizedBox(height: 32),
                // Header
                Text('Welcome Back 👋', style: GoogleFonts.outfit(fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white)),
                const SizedBox(height: 6),
                const Text('Sign in to continue trading on NSE & BSE', style: TextStyle(color: Colors.white54, fontSize: 14)),
                const SizedBox(height: 36),
                // Error Banner
                if (_error != null) _ErrorBanner(message: _error!),
                if (_error != null) const SizedBox(height: 16),
                // Email
                _AuthField(
                  controller: _emailCtrl,
                  label: 'Email Address',
                  hint: 'you@example.com',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => v == null || !v.contains('@') ? 'Please enter a valid email' : null,
                ),
                const SizedBox(height: 16),
                // Password
                _AuthField(
                  controller: _passwordCtrl,
                  label: 'Password',
                  hint: '••••••••',
                  icon: Icons.lock_outline_rounded,
                  obscure: _obscure,
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.white38, size: 20),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                  validator: (v) => v == null || v.length < 6 ? 'Password must be at least 6 characters' : null,
                ),
                const SizedBox(height: 10),
                // Forgot Password
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () => provider.setScreen('FORGOT'),
                    child: const Text('Forgot Password?', style: TextStyle(color: AppColors.gainGreen, fontSize: 13, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 28),
                // Sign In Button
                _GradientButton(
                  label: _loading ? 'Signing in...' : 'Sign In',
                  onTap: _loading ? () {} : _handleLogin,
                ),
                if (_loading) const Padding(padding: EdgeInsets.only(top: 12), child: Center(child: LinearProgressIndicator(color: AppColors.gainGreen, backgroundColor: Colors.white10))),
                const SizedBox(height: 24),
                // Divider
                const Row(children: [
                  Expanded(child: Divider(color: Colors.white12)),
                  Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('OR', style: TextStyle(color: Colors.white30, fontSize: 12))),
                  Expanded(child: Divider(color: Colors.white12)),
                ]),
                const SizedBox(height: 24),
                // Google Sign In
                _GoogleSignInButton(onTap: _googleLoading ? null : _handleGoogleLogin, loading: _googleLoading),
                const SizedBox(height: 32),
                // Register Link
                Center(
                  child: GestureDetector(
                    onTap: () => provider.setScreen('REGISTER'),
                    child: RichText(text: const TextSpan(
                      text: "Don't have an account? ",
                      style: TextStyle(color: Colors.white54, fontSize: 14),
                      children: [TextSpan(text: 'Create Account', style: TextStyle(color: AppColors.gainGreen, fontWeight: FontWeight.bold))],
                    )),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// REGISTER SCREEN
// ══════════════════════════════════════════════════════════════════════════════
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  final bool _googleLoading = false;
  bool _obscure = true;
  bool _obscureConfirm = true;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose(); _passwordCtrl.dispose(); _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    final provider = Provider.of<MarketProvider>(context, listen: false);
    final err = await provider.register(_nameCtrl.text.trim(), _emailCtrl.text.trim(), _passwordCtrl.text.trim());
    if (!mounted) return;
    setState(() => _loading = false);
    if (err == null) {
      provider.setScreen('RISK_QUIZ');
    } else {
      setState(() => _error = err);
    }
  }

  Future<void> _handleGoogleLogin() async {
    final provider = Provider.of<MarketProvider>(context, listen: false);
    showGoogleAccountPicker(context, provider, (err) {
      if (!mounted) return;
      if (err == null) {
        provider.setScreen('RISK_QUIZ');
      } else {
        setState(() => _error = err);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MarketProvider>(context, listen: false);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => provider.setScreen('LOGIN'),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white10)),
                    child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                  ),
                ),
                const SizedBox(height: 32),
                Text('Create Account 🚀', style: GoogleFonts.outfit(fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white)),
                const SizedBox(height: 6),
                const Text('Start trading NSE & BSE stocks with ₹0 in seconds', style: TextStyle(color: Colors.white54, fontSize: 14)),
                const SizedBox(height: 32),
                if (_error != null) _ErrorBanner(message: _error!),
                if (_error != null) const SizedBox(height: 16),
                _AuthField(controller: _nameCtrl, label: 'Full Name', hint: 'Arjun Sharma', icon: Icons.person_outline_rounded,
                  validator: (v) => v == null || v.trim().isEmpty ? 'Please enter your full name' : null),
                const SizedBox(height: 14),
                _AuthField(controller: _emailCtrl, label: 'Email Address', hint: 'you@example.com', icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress,
                  validator: (v) => v == null || !v.contains('@') ? 'Please enter a valid email' : null),
                const SizedBox(height: 14),
                _AuthField(controller: _passwordCtrl, label: 'Password', hint: 'Min. 6 characters', icon: Icons.lock_outline_rounded, obscure: _obscure,
                  suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.white38, size: 20), onPressed: () => setState(() => _obscure = !_obscure)),
                  validator: (v) => v == null || v.length < 6 ? 'Password must be at least 6 characters' : null),
                const SizedBox(height: 14),
                _AuthField(controller: _confirmCtrl, label: 'Confirm Password', hint: '••••••••', icon: Icons.lock_outline_rounded, obscure: _obscureConfirm,
                  suffixIcon: IconButton(icon: Icon(_obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.white38, size: 20), onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm)),
                  validator: (v) => v != _passwordCtrl.text ? 'Passwords do not match' : null),
                const SizedBox(height: 8),
                // Wallet notice
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: AppColors.gainGreen.withOpacity(0.08), borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.gainGreen.withOpacity(0.2))),
                  child: const Row(children: [
                    Icon(Icons.info_outline, color: AppColors.gainGreen, size: 16),
                    SizedBox(width: 8),
                    Expanded(child: Text('New accounts start with ₹0 balance. Deposit funds from the Portfolio tab to begin trading.', style: TextStyle(color: Colors.white70, fontSize: 12))),
                  ]),
                ),
                const SizedBox(height: 26),
                _GradientButton(label: _loading ? 'Creating Account...' : 'Create Account', onTap: _loading ? () {} : _handleRegister),
                if (_loading) const Padding(padding: EdgeInsets.only(top: 12), child: Center(child: LinearProgressIndicator(color: AppColors.gainGreen, backgroundColor: Colors.white10))),
                const SizedBox(height: 24),
                const Row(children: [
                  Expanded(child: Divider(color: Colors.white12)),
                  Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('OR', style: TextStyle(color: Colors.white30, fontSize: 12))),
                  Expanded(child: Divider(color: Colors.white12)),
                ]),
                const SizedBox(height: 24),
                _GoogleSignInButton(onTap: _googleLoading ? null : _handleGoogleLogin, loading: _googleLoading),
                const SizedBox(height: 32),
                Center(
                  child: GestureDetector(
                    onTap: () => provider.setScreen('LOGIN'),
                    child: RichText(text: const TextSpan(
                      text: 'Already have an account? ',
                      style: TextStyle(color: Colors.white54, fontSize: 14),
                      children: [TextSpan(text: 'Sign In', style: TextStyle(color: AppColors.gainGreen, fontWeight: FontWeight.bold))],
                    )),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// GOOGLE SIGN-IN BUTTON (Perfect UI)
// ══════════════════════════════════════════════════════════════════════════════
class _GoogleSignInButton extends StatelessWidget {
  final VoidCallback? onTap;
  final bool loading;
  const _GoogleSignInButton({required this.onTap, this.loading = false});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      height: 54,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: loading
        ? const Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Color(0xFF4285F4), strokeWidth: 2.5)))
        : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            // Google G logo built with custom painter
            SizedBox(width: 22, height: 22, child: CustomPaint(painter: _GoogleGPainter())),
            const SizedBox(width: 12),
            const Text('Continue with Google', style: TextStyle(color: Color(0xFF1F1F1F), fontWeight: FontWeight.w600, fontSize: 16, letterSpacing: 0.1)),
          ]),
    ),
  );
}

// Draws the Google "G" logo accurately using canvas
class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;
    final p = Paint()..style = PaintingStyle.fill;

    // Blue arc
    p.color = const Color(0xFF4285F4);
    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r), -math.pi / 6, math.pi * 5 / 6, true, p);
    // Red arc
    p.color = const Color(0xFFEA4335);
    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r), math.pi * 2 / 3, math.pi * 5 / 6, true, p);
    // Yellow arc
    p.color = const Color(0xFFFBBC05);
    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r), math.pi * 3 / 2, math.pi / 2, true, p);
    // Green arc
    p.color = const Color(0xFF34A853);
    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r), math.pi * 11 / 6, math.pi * 2 / 3, true, p);
    // White center
    p.color = Colors.white;
    canvas.drawCircle(Offset(cx, cy), r * 0.62, p);
    // Blue horizontal bar
    p.color = const Color(0xFF4285F4);
    canvas.drawRect(Rect.fromLTWH(cx, cy - r * 0.17, r, r * 0.34), p);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ══════════════════════════════════════════════════════════════════════════════
// REUSABLE AUTH FORM FIELD
// ══════════════════════════════════════════════════════════════════════════════
class _AuthField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool obscure;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _AuthField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.suffixIcon,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        validator: validator,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
          prefixIcon: Icon(icon, color: Colors.white38, size: 20),
          suffixIcon: suffixIcon,
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white10)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white12)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.gainGreen, width: 1.5)),
          errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.lossRed)),
          focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.lossRed, width: 1.5)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        ),
      ),
    ],
  );
}

// ══════════════════════════════════════════════════════════════════════════════
// ERROR BANNER
// ══════════════════════════════════════════════════════════════════════════════
class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.lossRed.withOpacity(0.1),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.lossRed.withOpacity(0.4)),
    ),
    child: Row(children: [
      const Icon(Icons.error_outline_rounded, color: AppColors.lossRed, size: 18),
      const SizedBox(width: 10),
      Expanded(child: Text(message, style: const TextStyle(color: AppColors.lossRed, fontSize: 13))),
    ]),
  );
}

// ══════════════════════════════════════════════════════════════════════════════
// FORGOT PASSWORD SCREEN
// ══════════════════════════════════════════════════════════════════════════════
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  bool _sent = false;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MarketProvider>(context, listen: false);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => provider.setScreen('LOGIN'),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white10)),
                  child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                ),
              ),
              const SizedBox(height: 40),
              const Icon(Icons.lock_reset_rounded, color: AppColors.gainGreen, size: 48),
              const SizedBox(height: 20),
              Text('Forgot Password?', style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 8),
              const Text('Enter your registered email to receive a password reset OTP.', style: TextStyle(color: Colors.white54, fontSize: 14, height: 1.5)),
              const SizedBox(height: 36),
              if (!_sent) ...[
                _AuthField(controller: _emailCtrl, label: 'Email Address', hint: 'you@example.com', icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 24),
                _GradientButton(label: _sent ? 'Sending...' : 'Send OTP Code', icon: Icons.send_rounded, onTap: () async {
                  if (_emailCtrl.text.contains('@') && !_sent) {
                    setState(() => _sent = true);
                    final err = await provider.forgotPassword(_emailCtrl.text.trim());
                    if (!context.mounted) return;
                    if (err == null) {
                      provider.setTempResetEmail(_emailCtrl.text.trim());
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('OTP Sent!'), backgroundColor: AppColors.gainGreen));
                      provider.setScreen('RESET');
                    } else {
                      setState(() => _sent = false);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err), backgroundColor: AppColors.lossRed));
                    }
                  }
                }),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: AppColors.gainGreen.withOpacity(0.08), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.gainGreen.withOpacity(0.3))),
                  child: Column(children: [
                    const Icon(Icons.mark_email_read_rounded, color: AppColors.gainGreen, size: 40),
                    const SizedBox(height: 12),
                    Text('OTP Sent!', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 6),
                    Text('We sent a 4-digit code to ${_emailCtrl.text}', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54, fontSize: 13)),
                    const SizedBox(height: 4),
                    const Text('(Check terminal for mock OTP)', style: TextStyle(color: AppColors.gainGreen, fontWeight: FontWeight.bold, fontSize: 13)),
                  ]),
                ),
                const SizedBox(height: 24),
                _GradientButton(label: 'Enter OTP Code', icon: Icons.key_rounded, onTap: () => provider.setScreen('RESET')),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// RESET PASSWORD SCREEN
// ══════════════════════════════════════════════════════════════════════════════
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});
  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _otpCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MarketProvider>(context, listen: false);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => provider.setScreen('FORGOT'),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white10)),
                  child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                ),
              ),
              const SizedBox(height: 40),
              Text('Reset Password', style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 8),
              const Text('Enter the OTP and your new password.', style: TextStyle(color: Colors.white54, fontSize: 14)),
              const SizedBox(height: 36),
              _AuthField(controller: _otpCtrl, label: 'Verification OTP', hint: 'Enter 4-digit code', icon: Icons.key_rounded, keyboardType: TextInputType.number),
              const SizedBox(height: 16),
              _AuthField(controller: _passwordCtrl, label: 'New Password', hint: 'Min. 6 characters', icon: Icons.lock_outline_rounded, obscure: _obscure,
                suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.white38, size: 20), onPressed: () => setState(() => _obscure = !_obscure))),
              const SizedBox(height: 32),
              _GradientButton(label: 'Confirm Reset', icon: Icons.check_circle_outline_rounded, onTap: () async {
                if (_otpCtrl.text.isNotEmpty && _passwordCtrl.text.length >= 6) {
                  final err = await provider.resetPassword(provider.tempResetEmail, _otpCtrl.text.trim(), _passwordCtrl.text);
                  if (!context.mounted) return;
                  if (err == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password reset successful!'), backgroundColor: AppColors.gainGreen));
                    provider.setScreen('LOGIN');
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err), backgroundColor: AppColors.lossRed));
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid OTP or password too short.'), backgroundColor: AppColors.lossRed));
                }
              }),
            ],
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// RISK QUIZ SCREEN (Post-login onboarding)
// ══════════════════════════════════════════════════════════════════════════════
class RiskQuizScreen extends StatefulWidget {
  const RiskQuizScreen({super.key});
  @override
  State<RiskQuizScreen> createState() => _RiskQuizScreenState();
}

class _RiskQuizScreenState extends State<RiskQuizScreen> {
  int _q1 = -1, _q2 = -1, _q3 = -1;

  final List<String> _q1Options = ['Preserve Capital & Fixed Returns', 'Balance Growth with Stability', 'Maximize Long-Term Gains Aggressively'];
  final List<String> _q2Options = ['Sell everything immediately', 'Hold and wait for recovery', 'Buy more at lower prices'];
  final List<String> _q3Options = ['Short term (< 1 year)', 'Medium term (1–5 years)', 'Long term (5+ years)'];

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MarketProvider>(context);
    final allAnswered = _q1 >= 0 && _q2 >= 0 && _q3 >= 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: AppColors.gainGreen.withOpacity(0.15), shape: BoxShape.circle),
                  child: const Icon(Icons.psychology_rounded, color: AppColors.gainGreen, size: 24),
                ),
                const SizedBox(width: 14),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Risk Profile', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold)),
                  const Text('Help us personalize your experience', style: TextStyle(color: Colors.white54, fontSize: 12)),
                ]),
              ]),
              const SizedBox(height: 8),
              // Progress indicator
              LinearProgressIndicator(
                value: ((_q1 >= 0 ? 1 : 0) + (_q2 >= 0 ? 1 : 0) + (_q3 >= 0 ? 1 : 0)) / 3.0,
                color: AppColors.gainGreen,
                backgroundColor: Colors.white10,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 28),
              _buildQuestion('1. What is your primary investment goal?', _q1Options, _q1, (v) => setState(() => _q1 = v)),
              const SizedBox(height: 24),
              _buildQuestion('2. If your portfolio dropped 20%, you would...', _q2Options, _q2, (v) => setState(() => _q2 = v)),
              const SizedBox(height: 24),
              _buildQuestion('3. Your investment time horizon is...', _q3Options, _q3, (v) => setState(() => _q3 = v)),
              const SizedBox(height: 36),
              if (allAnswered) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppColors.gainGreen.withOpacity(0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.gainGreen.withOpacity(0.25))),
                  child: Row(children: [
                    const Icon(Icons.check_circle_rounded, color: AppColors.gainGreen),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Your Profile: ${_getRiskLabel()}', style: const TextStyle(color: AppColors.gainGreen, fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(_getRiskDesc(), style: const TextStyle(color: Colors.white54, fontSize: 12, height: 1.4)),
                    ])),
                  ]),
                ),
                const SizedBox(height: 20),
              ],
              _GradientButton(
                label: allAnswered ? 'Enter TradeMentor →' : 'Answer all questions to continue',
                onTap: allAnswered ? () {
                  provider.setRiskProfile(_getRiskProfile());
                  provider.setScreen('DASHBOARD');
                } : () {},
              ),
              if (!allAnswered) const SizedBox(height: 8),
              if (!allAnswered) const Center(child: Text('Answer all 3 questions to unlock the dashboard', style: TextStyle(color: Colors.white30, fontSize: 12))),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  String _getRiskProfile() {
    final score = _q1 + _q2 + _q3;
    if (score <= 2) return 'conservative';
    if (score <= 4) return 'moderate';
    return 'aggressive';
  }

  String _getRiskLabel() {
    switch (_getRiskProfile()) {
      case 'conservative': return 'Conservative Investor';
      case 'moderate': return 'Moderate Investor';
      default: return 'Aggressive Investor';
    }
  }

  String _getRiskDesc() {
    switch (_getRiskProfile()) {
      case 'conservative': return 'Focus on capital preservation with stable, low-risk instruments.';
      case 'moderate': return 'Balanced mix of growth and stability with diversified holdings.';
      default: return 'High-growth focus with comfort managing significant market volatility.';
    }
  }

  Widget _buildQuestion(String question, List<String> options, int selected, Function(int) onSelect) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(question, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600, height: 1.4)),
      const SizedBox(height: 12),
      ...List.generate(options.length, (i) => GestureDetector(
        onTap: () => onSelect(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: selected == i ? AppColors.gainGreen.withOpacity(0.12) : AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected == i ? AppColors.gainGreen : Colors.white12, width: selected == i ? 1.5 : 1),
          ),
          child: Row(children: [
            Icon(selected == i ? Icons.radio_button_checked : Icons.radio_button_off, color: selected == i ? AppColors.gainGreen : Colors.white38, size: 18),
            const SizedBox(width: 12),
            Expanded(child: Text(options[i], style: TextStyle(color: selected == i ? AppColors.gainGreen : Colors.white70, fontSize: 13, fontWeight: selected == i ? FontWeight.w600 : FontWeight.normal))),
          ]),
        ),
      )),
    ],
  );
}

// ══════════════════════════════════════════════════════════════════════════════
// showServerConfigDialog  (settings button on login screen)
// ══════════════════════════════════════════════════════════════════════════════
void showServerConfigDialog(BuildContext context, MarketProvider provider) {
  final ctrl = TextEditingController(text: provider.baseUrl);
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Server Configuration', style: TextStyle(fontWeight: FontWeight.bold)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Enter your backend URL (default: http://10.0.2.2:5000 for Android emulator)', style: TextStyle(color: Colors.white54, fontSize: 13)),
        const SizedBox(height: 14),
        TextField(controller: ctrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Backend URL', border: OutlineInputBorder(), prefixIcon: Icon(Icons.link))),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: Colors.white54))),
        ElevatedButton(
          onPressed: () { provider.updateBaseUrl(ctrl.text.trim()); Navigator.pop(ctx); },
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.gainGreen, foregroundColor: Colors.black),
          child: const Text('Save & Reconnect', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    ),
  );
}

// ══════════════════════════════════════════════════════════════════════════════
// GOOGLE ACCOUNT SELECTOR MODAL
// ══════════════════════════════════════════════════════════════════════════════
void showGoogleAccountPicker(
  BuildContext context,
  MarketProvider provider,
  Function(String? error) onComplete,
) {
  final emailCtrl = TextEditingController(text: '192472108.simats@saveetha.com');
  final nameCtrl = TextEditingController(text: 'Ishwa Reddy');
  String selectedEmail = '192472108.simats@saveetha.com';
  String selectedName = 'Ishwa Reddy';
  bool isCustom = false;

  showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFF141F32),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (modalCtx, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 24,
              bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(width: 24, height: 24, child: CustomPaint(painter: _GoogleGPainter())),
                    const SizedBox(width: 12),
                    Text('Choose a Google Account',
                      style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white54, size: 20),
                      onPressed: () => Navigator.pop(modalCtx),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text('Select an account or enter your Google email to sign in to TradeMentor',
                  style: TextStyle(color: Colors.white54, fontSize: 13)),
                const SizedBox(height: 20),
                
                // Account 1: Ishwa Reddy
                _GoogleAccountTile(
                  name: 'Ishwa Reddy',
                  email: '192472108.simats@saveetha.com',
                  isSelected: !isCustom && selectedEmail == '192472108.simats@saveetha.com',
                  onTap: () {
                    setModalState(() {
                      isCustom = false;
                      selectedEmail = '192472108.simats@saveetha.com';
                      selectedName = 'Ishwa Reddy';
                    });
                  },
                ),
                const SizedBox(height: 10),

                // Account 2: Demo Investor
                _GoogleAccountTile(
                  name: 'Demo Investor',
                  email: 'demo@tradementor.com',
                  isSelected: !isCustom && selectedEmail == 'demo@tradementor.com',
                  onTap: () {
                    setModalState(() {
                      isCustom = false;
                      selectedEmail = 'demo@tradementor.com';
                      selectedName = 'Demo Investor';
                    });
                  },
                ),
                const SizedBox(height: 10),

                // Account 3: Use custom email
                _GoogleAccountTile(
                  name: 'Use another Google Email',
                  email: 'Enter custom email ID...',
                  isSelected: isCustom,
                  icon: Icons.person_add_alt_1_rounded,
                  onTap: () {
                    setModalState(() {
                      isCustom = true;
                    });
                  },
                ),

                if (isCustom) ...[
                  const SizedBox(height: 14),
                  TextField(
                    controller: emailCtrl,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'Google Email Address',
                      labelStyle: const TextStyle(color: AppColors.gainGreen),
                      hintText: 'e.g. your.email@gmail.com',
                      hintStyle: const TextStyle(color: Colors.white24),
                      prefixIcon: const Icon(Icons.email_outlined, color: Colors.white54),
                      filled: true,
                      fillColor: const Color(0xFF0B121E),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white24)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.gainGreen)),
                    ),
                  ),
                ],

                const SizedBox(height: 24),
                
                GestureDetector(
                  onTap: () async {
                    Navigator.pop(modalCtx);
                    final finalEmail = isCustom ? emailCtrl.text.trim() : selectedEmail;
                    final finalName = isCustom ? (nameCtrl.text.isNotEmpty ? nameCtrl.text.trim() : emailCtrl.text.split('@').first) : selectedName;
                    if (finalEmail.isEmpty || !finalEmail.contains('@')) {
                      onComplete('Please enter a valid Google email address');
                      return;
                    }
                    final err = await provider.googleLoginWithEmail(finalEmail, finalName);
                    onComplete(err);
                  },
                  child: Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.gainGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text('Sign In with Google Account',
                        style: GoogleFonts.outfit(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

class _GoogleAccountTile extends StatelessWidget {
  final String name;
  final String email;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;

  const _GoogleAccountTile({
    required this.name,
    required this.email,
    required this.isSelected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.gainGreen.withOpacity(0.12) : const Color(0xFF0B121E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? AppColors.gainGreen : Colors.white12),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: isSelected ? AppColors.gainGreen : Colors.white12,
              child: Icon(icon ?? Icons.person, color: isSelected ? Colors.black : Colors.white70, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: TextStyle(color: Colors.white, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, fontSize: 14)),
                  Text(email, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
            if (isSelected) const Icon(Icons.check_circle, color: AppColors.gainGreen, size: 20),
          ],
        ),
      ),
    );
  }
}

