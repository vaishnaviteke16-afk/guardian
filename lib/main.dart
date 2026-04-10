import 'dart:async';
import 'dart:math' as math;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

import 'auth_service.dart';
import 'firebase_options.dart';
import 'scan_pay_simulation_screen.dart';
import 'voice_service.dart';
import 'ekyc/ekyc_step1_personal_screen.dart';
import 'ekyc/ekyc_step2_otp_screen.dart';
import 'ekyc/ekyc_step3_selfie_screen.dart';
import 'ekyc/ekyc_step4_completion_screen.dart';
import 'transfer_to_bank_account_screen.dart';


final AuthService _authService = AuthService();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const GuardianApp());
}

class GuardianApp extends StatelessWidget {
  const GuardianApp({super.key});

  static final Map<String, WidgetBuilder> _routes = {
    '/': (_) => const SplashScreen(),
    '/signup': (_) => const SignUpScreen(),
    '/login': (_) => const LoginScreen(),
    '/language': (_) => const LanguageSelectionScreen(),
    '/intro': (_) => const OnboardingFlowScreen(),
    '/dashboard': (_) => const DashboardScreen(),
    '/banking': (_) => const BankingSelectionScreen(),
    '/banking/phonepe': (_) => const PhonePeFeaturesScreen(),
    '/scan-pay': (_) => const ScanPaySimulationScreen(),
    '/banking/basic': (_) => const BankingFeaturesScreen(),
    '/banking/mpin-setup': (_) => const MpinSetupSimulationScreen(),
    '/banking/secure-keypad': (_) => const RandomizedSecureKeypadScreen(),
    '/banking/ekyc/personal': (_) => const EkycStep1PersonalScreen(),
    '/banking/ekyc/otp': (_) => const EkycStep2OtpScreen(),
    '/banking/ekyc/selfie': (_) => const EkycStep3SelfieScreen(),
    '/banking/ekyc/complete': (_) => const EkycStep4CompletionScreen(),
    '/banking/transfer-account': (_) => const TransferToBankAccountScreen(),

    '/scam-game': (_) => const ScamDetectionGameScreen(),
    '/scam-feed': (_) => const ScamReportingFeedScreen(),
    '/government': (_) => const GovernmentServicesScreen(),
    '/profile': (_) => const ProfileSettingsScreen(),
  };

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Guardian Path',
      theme: ThemeData(useMaterial3: true, fontFamily: 'Roboto'),
      initialRoute: '/',
      onGenerateRoute: (settings) {
        final builder = _routes[settings.name];
        if (builder == null) return null;
        return PageRouteBuilder<void>(
          settings: settings,
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final offset =
                Tween<Offset>(
                  begin: const Offset(0.06, 0),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                );
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(position: offset, child: child),
            );
          },
          transitionDuration: const Duration(milliseconds: 320),
        );
      },
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  bool _showSubtitle = false;
  Timer? _subtitleTimer;
  Timer? _navigationTimer;
  late final AnimationController _controller;

  static const _bubbleOffsets = <Offset>[
    Offset(0, 0),
    Offset(-36, -24),
    Offset(36, -24),
    Offset(-56, 8),
    Offset(56, 8),
    Offset(0, 36),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..forward();
    _subtitleTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _showSubtitle = true);
    });
    _navigationTimer = Timer(const Duration(milliseconds: 3500), () {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/signup');
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _subtitleTimer?.cancel();
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFECFDF5), Color(0xFFE0F2FE), Colors.white],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 80,
              left: 20,
              child: blurOrb(const Color(0xFF86EFAC), 180),
            ),
            Positioned(
              bottom: 80,
              right: 20,
              child: blurOrb(const Color(0xFF7DD3FC), 180),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 180,
                    height: 120,
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            ..._bubbleOffsets.asMap().entries.map((entry) {
                              final i = entry.key;
                              final target = entry.value;
                              final tRaw = Interval(
                                0.08 * i,
                                math.min(1, 0.5 + (0.08 * i)),
                                curve: Curves.easeOutBack,
                              ).transform(_controller.value.clamp(0, 1));
                              final opacity = tRaw.clamp(0.0, 1.0);
                              return Transform.translate(
                                offset: Offset(
                                  target.dx * tRaw,
                                  target.dy * tRaw,
                                ),
                                child: Opacity(
                                  opacity: opacity,
                                  child: Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0x6610B981),
                                          Color(0x660EA5E9),
                                        ],
                                      ),
                                      border: Border.all(
                                        color: const Color(0xAAFFFFFF),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                            Opacity(
                              opacity: (1 - (_controller.value * 1.2)).clamp(
                                0,
                                1,
                              ),
                              child: Transform.scale(
                                scale: 1 + (_controller.value * 0.2),
                                child: const CircleAvatar(
                                  radius: 42,
                                  backgroundColor: Color(0xFF10B981),
                                  child: Icon(
                                    Icons.shield,
                                    size: 48,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Guardian Path',
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F766E),
                    ),
                  ),
                  const SizedBox(height: 12),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 500),
                    opacity: _showSubtitle ? 1 : 0,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 30),
                      child: Text(
                        'Practice banking, government services, and scam safety in a safe sandbox',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await _authService.register(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (!mounted) return;
      _showSuccess('Signup successful.');
      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/language');
    } on AuthServiceException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError('Sign up failed: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: Colors.green, content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _AuthScaffold(
      title: 'Sign Up',
      loading: _loading,
      form: Form(
        key: _formKey,
        child: Column(
          children: [
            _AuthInput(
              controller: _nameController,
              hint: 'Name',
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Name is required' : null,
            ),
            const SizedBox(height: 10),
            _AuthInput(
              controller: _emailController,
              hint: 'Email',
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Email is required';
                if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v.trim())) {
                  return 'Enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            _AuthInput(
              controller: _passwordController,
              hint: 'Password',
              obscureText: true,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Password is required';
                if (v.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _loading ? null : _submit,
                child: const Text('Sign Up'),
              ),
            ),
          ],
        ),
      ),
      bottomText: 'Already have an account? ',
      bottomActionText: 'Log In',
      onBottomTap: () => Navigator.pushReplacementNamed(context, '/login'),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final response = await _authService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (!mounted) return;
      final token = response['token']?.toString();
      if (token != null && token.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('authToken', token);
      }
      _showSuccess('Login successful.');
      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/language');
    } on AuthServiceException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError('Login failed: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: Colors.green, content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _AuthScaffold(
      title: 'Login',
      loading: _loading,
      form: Form(
        key: _formKey,
        child: Column(
          children: [
            _AuthInput(
              controller: _emailController,
              hint: 'Email',
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Email is required';
                if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v.trim())) {
                  return 'Enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            _AuthInput(
              controller: _passwordController,
              hint: 'Password',
              obscureText: true,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Password is required';
                if (v.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _loading ? null : _submit,
                child: const Text('Login'),
              ),
            ),
          ],
        ),
      ),
      bottomText: "Don't have an account? ",
      bottomActionText: 'Sign Up',
      onBottomTap: () => Navigator.pushReplacementNamed(context, '/signup'),
    );
  }
}

class _AuthScaffold extends StatelessWidget {
  final String title;
  final Widget form;
  final bool loading;
  final String bottomText;
  final String bottomActionText;
  final VoidCallback onBottomTap;

  const _AuthScaffold({
    required this.title,
    required this.form,
    required this.loading,
    required this.bottomText,
    required this.bottomActionText,
    required this.onBottomTap,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF0F9FF), Color(0xFFECFDF5), Colors.white],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 420),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: const [
                    BoxShadow(
                      blurRadius: 14,
                      color: Color(0x1A000000),
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    form,
                    const SizedBox(height: 14),
                    if (loading) const CircularProgressIndicator(),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(bottomText),
                        GestureDetector(
                          onTap: onBottomTap,
                          child: Text(
                            bottomActionText,
                            style: const TextStyle(
                              color: Color(0xFF0284C7),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool obscureText;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;

  const _AuthInput({
    required this.controller,
    required this.hint,
    this.obscureText = false,
    this.validator,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen>
    with SingleTickerProviderStateMixin {
  String? _selectedLanguage;
  bool _audioEnabled = false;
  late final AnimationController _floatingController;

  @override
  void initState() {
    super.initState();
    _floatingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatingController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (_selectedLanguage == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('preferredLanguage', _selectedLanguage!);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/intro');
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      ('english', 'English', 'English'),
      ('hindi', 'Hindi', 'हिंदी'),
      ('marathi', 'Marathi', 'मराठी'),
    ];
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF3B82F6), Color(0xFF0EA5E9), Color(0xFF10B981)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              AnimatedBuilder(
                animation: _floatingController,
                builder: (context, child) {
                  final t = _floatingController.value;
                  return Stack(
                    children: [
                      Positioned(
                        top: 120 + (math.sin(t * math.pi * 2) * 12),
                        left: 22,
                        child: blurOrb(Colors.white, 170),
                      ),
                      Positioned(
                        bottom: 140 + (math.cos(t * math.pi * 2) * 16),
                        right: 16,
                        child: blurOrb(Colors.white, 130),
                      ),
                      Positioned(
                        bottom: 50 + (math.sin(t * math.pi * 2.5) * 10),
                        left: 10,
                        child: blurOrb(Colors.white, 100),
                      ),
                    ],
                  );
                },
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: _audioEnabled
                              ? Colors.white
                              : Colors.white.withValues(alpha: .2),
                        ),
                        onPressed: () =>
                            setState(() => _audioEnabled = !_audioEnabled),
                        icon: Icon(
                          Icons.volume_up,
                          color: _audioEnabled
                              ? const Color(0xFF2563EB)
                              : Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const CircleAvatar(
                      radius: 40,
                      backgroundColor: Color(0x55FFFFFF),
                      child: Icon(
                        Icons.language,
                        size: 44,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Choose Your Language',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Select the language you are most comfortable with',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xE6FFFFFF), fontSize: 18),
                    ),
                    const SizedBox(height: 22),
                    Expanded(
                      child: ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, index) =>
                            const SizedBox(height: 14),
                        itemBuilder: (context, i) {
                          final item = items[i];
                          final active = _selectedLanguage == item.$1;
                          return TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration: Duration(milliseconds: 380 + (i * 120)),
                            curve: Curves.easeOutBack,
                            builder: (context, value, child) {
                              return Opacity(
                                opacity: value.clamp(0.0, 1.0),
                                child: Transform.translate(
                                  offset: Offset(0, (1 - value) * 28),
                                  child: child,
                                ),
                              );
                            },
                            child: InkWell(
                              borderRadius: BorderRadius.circular(24),
                              onTap: () =>
                                  setState(() => _selectedLanguage = item.$1),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 260),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 28,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: active
                                        ? Colors.white
                                        : Colors.transparent,
                                    width: 4,
                                  ),
                                  boxShadow: active
                                      ? const [
                                          BoxShadow(
                                            color: Color(0x80FFFFFF),
                                            blurRadius: 14,
                                            spreadRadius: 2,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      item.$3,
                                      style: const TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                    if (item.$1 != 'english')
                                      Text(
                                        item.$2,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(double.infinity, 58),
                        backgroundColor: _selectedLanguage != null
                            ? Colors.white
                            : Colors.white.withValues(alpha: .3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _selectedLanguage != null ? _continue : null,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Continue',
                            style: TextStyle(
                              fontSize: 20,
                              color: _selectedLanguage != null
                                  ? const Color(0xFF0284C7)
                                  : Colors.white70,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (_selectedLanguage != null)
                            const SizedBox(width: 6),
                          if (_selectedLanguage != null)
                            const Icon(
                              Icons.chevron_right,
                              color: Color(0xFF0284C7),
                              size: 28,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingFlowScreen extends StatefulWidget {
  const OnboardingFlowScreen({super.key});

  @override
  State<OnboardingFlowScreen> createState() => _OnboardingFlowScreenState();
}

class _OnboardingFlowScreenState extends State<OnboardingFlowScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  void _next() {
    if (_index == 3) {
      Navigator.pushReplacementNamed(context, '/dashboard');
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = const [
      _OnboardingPage(
        icon: Icons.person,
        title: 'Digital world can be confusing...',
        subtitle:
            'Scams, fake messages, and unsafe apps are everywhere.\nBut you can learn to stay safe.',
      ),
      _OnboardingPage(
        icon: Icons.smartphone,
        title: 'Practice before doing it in real life',
        subtitle: 'Use safe simulations to learn banking, payments, and more.',
      ),
      _OnboardingPage(
        icon: Icons.warning_amber_rounded,
        title: 'Can you spot the scam?',
        subtitle: 'Train your mind to detect fake messages, calls, and links.',
      ),
      _OnboardingPage(
        icon: Icons.shield,
        title: "You're ready to go digital safely!",
        subtitle: 'Learn, practice, and protect yourself from scams.',
      ),
    ];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE0F2FE), Color(0xFFECFDF5), Colors.white],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (v) => setState(() => _index = v),
                  children: pages,
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                color: Colors.white.withValues(alpha: .7),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: () =>
                          Navigator.pushReplacementNamed(context, '/dashboard'),
                      child: const Text('Skip', style: TextStyle(fontSize: 18)),
                    ),
                    const Spacer(),
                    Row(
                      children: List.generate(
                        4,
                        (i) => GestureDetector(
                          onTap: () => _controller.animateToPage(
                            i,
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                          ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: _index == i ? 28 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _index == i
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFCBD5E1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed: _next,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF0EA5E9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(_index == 3 ? 'Get Started' : 'Next'),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  State<_OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<_OnboardingPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(22),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final t = _controller.value;
                return Transform.translate(
                  offset: Offset(0, math.sin(t * math.pi * 2) * 8),
                  child: child,
                );
              },
              child: CircleAvatar(
                radius: 68,
                backgroundColor: const Color(0xFFE2E8F0),
                child: Icon(
                  widget.icon,
                  size: 66,
                  color: const Color(0xFF0F766E),
                ),
              ),
            ),
            const SizedBox(height: 28),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 500),
              builder: (context, value, child) => Opacity(
                opacity: value.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, (1 - value) * 16),
                  child: child,
                ),
              ),
              child: Text(
                widget.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              widget.subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                color: Color(0xFF475569),
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _tab = 0;
  // Using VoiceService static

  final GlobalKey _keyGreeting = GlobalKey();
  final GlobalKey _keyProgress = GlobalKey();
  final GlobalKey _keyBanking = GlobalKey();
  final GlobalKey _keyGame = GlobalKey();
  final GlobalKey _keyFeed = GlobalKey();
  final GlobalKey _keyGov = GlobalKey();
  final GlobalKey _keyBot = GlobalKey();

  late TutorialCoachMark tutorialCoachMark;
  List<TargetFocus> targets = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showTutorial();
    });
  }

  void _showTutorial() {
    _initTutorialTargets();
    tutorialCoachMark = TutorialCoachMark(
      targets: targets,
      colorShadow: Colors.black,
      opacityShadow: 0.75,
      paddingFocus: 10,
      textSkip: "SKIP",
      onFinish: () => VoiceService.speak("Happy learning! Stay safe."),
      onSkip: () {
        VoiceService.speak("Tutorial skipped.");
        return true;
      },
    )..show(context: context);
  }

  void _initTutorialTargets() {
    targets.clear();
    targets.add(
      _createTarget(
        _keyGreeting,
        "Welcome!",
        "This is your personalized dashboard. Let's explore your features.",
      ),
    );
    targets.add(
      _createTarget(
        _keyProgress,
        "Your Progress",
        "Keep track of how many safety modules you have completed here.",
      ),
    );
    targets.add(
      _createTarget(
        _keyBanking,
        "Banking & Payments",
        "Learn how to use UPI and bank transfers safely without any risk.",
      ),
    );
    targets.add(
      _createTarget(
        _keyGame,
        "Scam Detection Game",
        "Practice spotting fake messages and links in this interactive game.",
      ),
    );
    targets.add(
      _createTarget(
        _keyFeed,
        "Community Siren",
        "See live scam alerts reported by other users in the community.",
      ),
    );
    targets.add(
      _createTarget(
        _keyGov,
        "Government Services",
        "Quickly access Aadhaar and other essential services.",
      ),
    );
    targets.add(
      _createTarget(
        _keyBot,
        "Guardian Chatbot",
        "Have a doubt? Ask our safety bot anything, anytime.",
      ),
    );
  }

  TargetFocus _createTarget(GlobalKey key, String title, String desc) {
    return TargetFocus(
      identify: title,
      keyTarget: key,
      contents: [
        TargetContent(
          align: ContentAlign.bottom,
          child: _TutorialTooltip(title: title, desc: desc),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final features = [
      (
        'Banking & Payments',
        'Learn UPI, transfers, passwords',
        Icons.credit_card,
        '/banking',
        const [Color(0xFF0EA5E9), Color(0xFF10B981)],
        _keyBanking,
      ),
      (
        'Scam Detection Game',
        'Practice spotting fake messages',
        Icons.shield,
        '/scam-game',
        const [Color(0xFFF97316), Color(0xFFEF4444)],
        _keyGame,
      ),
      (
        'Scam Alerts Feed',
        'Share & learn from community',
        Icons.warning_amber_rounded,
        '/scam-feed',
        const [Color(0xFFEF4444), Color(0xFFEC4899)],
        _keyFeed,
      ),
      (
        'Government Services',
        'Aadhar, linking, updates',
        Icons.description,
        '/government',
        const [Color(0xFF10B981), Color(0xFF14B8A6)],
        _keyGov,
      ),
    ];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF0F9FF), Color(0xFFF0FDF4), Colors.white],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
                children: [
                  Row(
                    key: _keyGreeting,
                    children: [
                      const CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.person, size: 36),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello, Divya 👋',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              "You're learning safely today!",
                              style: TextStyle(color: Color(0xFF475569)),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: () {},
                        icon: const Icon(Icons.volume_up),
                      ),
                      IconButton.filledTonal(
                        onPressed: () {},
                        icon: const Icon(Icons.settings),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _ProgressCard(key: _keyProgress),
                  const SizedBox(height: 10),
                  const Text(
                    'Start Learning',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  ...features.asMap().entries.map((entry) {
                    final i = entry.key;
                    final f = entry.value;
                    return TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: Duration(milliseconds: 360 + (i * 120)),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) => Opacity(
                        opacity: value.clamp(0.0, 1.0),
                        child: Transform.translate(
                          offset: Offset(0, (1 - value) * 20),
                          child: child,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          key: f.$6 as GlobalKey,
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => Navigator.pushNamed(context, f.$4),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: const [
                                BoxShadow(
                                  blurRadius: 12,
                                  color: Color(0x14000000),
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 58,
                                  height: 58,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(colors: f.$5),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    f.$3,
                                    color: Colors.white,
                                    size: 30,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        f.$1,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        f.$2,
                                        style: const TextStyle(
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_forward,
                                  color: Color(0xFF94A3B8),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
                  const _QuickTipsStrip(),
                ],
              ),
              _BottomNav(
                active: _tab,
                onTap: (i) {
                  setState(() => _tab = i);
                  final route = [
                    '/dashboard',
                    '/scam-game',
                    '/scam-feed',
                    '/profile',
                  ][i];
                  if (route != '/dashboard') {
                    Navigator.pushNamed(context, route);
                  }
                },
              ),
              _FloatingScamBot(key: _keyBot),
            ],
          ),
        ),
      ),
    );
  }
}

class BankingSelectionScreen extends StatefulWidget {
  const BankingSelectionScreen({super.key});

  @override
  State<BankingSelectionScreen> createState() => _BankingSelectionScreenState();
}

class _BankingSelectionScreenState extends State<BankingSelectionScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final GlobalKey _upiKey = GlobalKey();
  final GlobalKey _bankingKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _checkFirstTime();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _checkFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    bool seen = prefs.getBool('seen_main_tutorial') ?? false;
    if (!seen) {
      Future.delayed(const Duration(seconds: 1), () => showTutorial());
      await prefs.setBool('seen_main_tutorial', true);
    }
  }

  void showTutorial() {
    TutorialCoachMark(
      targets: [
        _createTutorialTarget(
          keyTarget: _upiKey,
          title: "UPI Services",
          desc: "Practice sending money using phone numbers or scanning QR codes safely.",
        ),
        _createTutorialTarget(
          keyTarget: _bankingKey,
          title: "Banking Services",
          desc: "Learn how to transfer to bank accounts, set PINs, and verify your identity.",
        ),
      ],
      colorShadow: Colors.black.withValues(alpha: 0.75),
      paddingFocus: 10,
      textSkip: "SKIP",
      onFinish: () => VoiceService.speak("You're all set! Tap any option to start practicing."),
      onSkip: () {
        VoiceService.speak("Tutorial skipped.");
        return true;
      },
    ).show(context: context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SimpleHeaderScaffold(
        title: 'Choose Your Banking App',
        trailing: IconButton(
          icon: const Icon(Icons.help_outline, color: Color(0xFF0F766E)),
          onPressed: showTutorial,
          tooltip: 'Show Help',
        ),
        body: Stack(
          children: [
            Positioned(
              left: 0,
              top: 70,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) => Transform.translate(
                  offset: Offset(
                    0,
                    math.sin(_controller.value * math.pi * 2) * 10,
                  ),
                  child: child,
                ),
                child: blurOrb(const Color(0xFFBFDBFE), 170),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 120,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) => Transform.translate(
                  offset: Offset(
                    0,
                    math.cos(_controller.value * math.pi * 2) * 14,
                  ),
                  child: child,
                ),
                child: blurOrb(const Color(0xFFA7F3D0), 150),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _bankCircle(
                  context,
                  'UPI services',
                  '📲',
                  '/banking/phonepe',
                  0,
                  _upiKey,
                ),
                const SizedBox(height: 22),
                _bankCircle(
                  context,
                  'Banking',
                  '🏦',
                  '/banking/basic',
                  math.pi,
                  _bankingKey,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Practice real banking tasks safely before using actual apps.',
                  style: TextStyle(color: Color(0xFF64748B)),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _bankCircle(
    BuildContext context,
    String label,
    String emoji,
    String route,
    double phase,
    GlobalKey key,
  ) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final dy = math.sin((_controller.value * math.pi * 2) + phase) * 8;
        return Transform.translate(offset: Offset(0, dy), child: child);
      },
      child: Column(
        children: [
          InkWell(
            key: key,
            onTap: () => Navigator.pushNamed(context, route),
            borderRadius: BorderRadius.circular(120),
            child: Container(
              width: 170,
              height: 170,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    blurRadius: 16,
                    color: Color(0x1A000000),
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Text(emoji, style: const TextStyle(fontSize: 76)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class PhonePeFeaturesScreen extends StatefulWidget {
  const PhonePeFeaturesScreen({super.key});

  @override
  State<PhonePeFeaturesScreen> createState() => _PhonePeFeaturesScreenState();
}
class _PhonePeFeaturesScreenState extends State<PhonePeFeaturesScreen> {
  final GlobalKey _contactKey = GlobalKey();
  final GlobalKey _scanKey = GlobalKey();
  final GlobalKey _micKey = GlobalKey();

  final items = [
    (
      'Pay to Contact',
      Icons.person,
      const [Color(0xFF0EA5E9), Color(0xFF2563EB)],
      null,
    ),
    (
      'Scan & Pay',
      Icons.qr_code_scanner,
      const [Color(0xFFEC4899), Color(0xFFE11D48)],
      '/scan-pay',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _checkFirstTime();
  }

  Future<void> _checkFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    bool seen = prefs.getBool('seen_upi_tutorial') ?? false;
    if (!seen) {
      Future.delayed(const Duration(seconds: 1), () => showTutorial());
      await prefs.setBool('seen_upi_tutorial', true);
    }
  }

  void showTutorial() {
    TutorialCoachMark(
      targets: [
        _createTutorialTarget(
          keyTarget: _contactKey,
          title: "Pay to Contact",
          desc: "Send money to your family and friends safely using their phone number.",
        ),
        _createTutorialTarget(
          keyTarget: _scanKey,
          title: "Scan & Pay",
          desc: "Easily pay at shops by scanning their QR code. Always verify the receiver's name.",
        ),
        _createTutorialTarget(
          keyTarget: _micKey,
          title: "Voice Assistant",
          desc: "Tap this microphone anytime to hear instructions and safety tips.",
        ),
      ],
      colorShadow: Colors.black.withValues(alpha: 0.75),
      paddingFocus: 10,
      textSkip: "SKIP",
      onFinish: () => VoiceService.speak("Tutorial complete. You're ready to explore UPI services!"),
      onSkip: () {
        VoiceService.speak("Tutorial skipped.");
        return true;
      },
    ).show(context: context);
  }

  void _speakGuide() {
    VoiceService.speak(
      "Welcome to UPI services. "
      "Use Pay to Contact to send money safely to saved contacts. "
      "Use Scan and Pay to scan QR codes. "
      "Always verify the receiver name before making any payment."
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        key: _micKey,
        onPressed: () {
          HapticFeedback.lightImpact();
          _speakGuide();
        },
        backgroundColor: const Color(0xFF6366F1),
        child: const Icon(Icons.mic, color: Colors.white),
      ),
      body: SimpleHeaderScaffold(
        title: 'Learn UPI Services',
        trailing: IconButton(
          icon: const Icon(Icons.help_outline, color: Color(0xFF1E293B)),
          onPressed: showTutorial,
          tooltip: 'Show Help',
        ),
        body: Stack(
          children: [
            Positioned(
              top: 20,
              left: -20,
              child: blurOrb(const Color(0xFFE9D5FF), 130),
            ),
            Positioned(
              bottom: 30,
              right: -24,
              child: blurOrb(const Color(0xFFDBEAFE), 120),
            ),
            GridView.builder(
              itemCount: items.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: .95,
              ),
              itemBuilder: (context, i) {
                final item = items[i];
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 320 + (i * 90)),
                  curve: Curves.easeOutBack,
                  builder: (context, value, child) => Opacity(
                    opacity: value.clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: Offset(0, (1 - value) * 20),
                      child: child,
                    ),
                  ),
                  child: InkWell(
                    key: item.$1 == 'Pay to Contact'
                        ? _contactKey
                        : item.$1 == 'Scan & Pay'
                            ? _scanKey
                            : null,
                    borderRadius: BorderRadius.circular(18),
                    onTap: item.$4 == null
                        ? null
                        : () {
                            HapticFeedback.lightImpact();
                            Navigator.pushNamed(context, item.$4!);
                          },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: const [
                          BoxShadow(
                            blurRadius: 10,
                            color: Color(0x14000000),
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: item.$3),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(item.$2, color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              item.$1,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class BankingFeaturesScreen extends StatefulWidget {
  const BankingFeaturesScreen({super.key});

  @override
  State<BankingFeaturesScreen> createState() => _BankingFeaturesScreenState();
}

class _BankingFeaturesScreenState extends State<BankingFeaturesScreen> {
  final GlobalKey _mpinKey = GlobalKey();
  final GlobalKey _ekycKey = GlobalKey();
  final GlobalKey _payBankKey = GlobalKey();
  final GlobalKey _micKey = GlobalKey();

  final items = [
    (
      'Set Your MPIN',
      Icons.lock,
      const [Color(0xFF0EA5E9), Color(0xFF2563EB)],
      '/banking/mpin-setup',
    ),
    (
      'eKYC Simulation',
      Icons.verified_user,
      const [Color(0xFF2563EB), Color(0xFF1D4ED8)],
      '/banking/ekyc/personal',
    ),
    (
      'Pay to Bank Account',
      Icons.account_balance,
      const [Color(0xFFF59E0B), Color(0xFFEA580C)],
      '/banking/transfer-account',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _checkFirstTime();
  }

  Future<void> _checkFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    bool seen = prefs.getBool('seen_banking_tutorial') ?? false;
    if (!seen) {
      Future.delayed(const Duration(seconds: 1), () => showTutorial());
      await prefs.setBool('seen_banking_tutorial', true);
    }
  }

  void showTutorial() {
    TutorialCoachMark(
      targets: [
        _createTutorialTarget(
          keyTarget: _mpinKey,
          title: "Set Your MPIN",
          desc: "Create a secret 4-digit code to keep your bank account safe. Never share this with anyone.",
        ),
        _createTutorialTarget(
          keyTarget: _ekycKey,
          title: "eKYC Simulation",
          desc: "Practice how to verify your identity using digital certificates safely.",
        ),
        _createTutorialTarget(
          keyTarget: _payBankKey,
          title: "Pay to Bank Account",
          desc: "Transfer money directly to any bank account by entering the account number and IFSC code.",
        ),
        _createTutorialTarget(
          keyTarget: _micKey,
          title: "Learning Assistant",
          desc: "This button is your friend! Tap it if you're ever confused about a banking feature.",
        ),
      ],
      colorShadow: Colors.black.withValues(alpha: 0.75),
      paddingFocus: 10,
      textSkip: "SKIP",
      onFinish: () => VoiceService.speak("Well done! You are becoming a banking expert."),
      onSkip: () {
        VoiceService.speak("Tutorial skipped.");
        return true;
      },
    ).show(context: context);
  }

  void _speakGuide() {
    VoiceService.speak(
      "Welcome! Tap the microphone button to learn how to use this page."
    );
    Future.delayed(const Duration(seconds: 4), () {
       VoiceService.speak(
        "Welcome to Banking services. "
        "Use Set MPIN to create a secure banking PIN. "
        "Use eKYC simulation to understand identity verification. "
        "Use Pay to Bank Account to transfer money securely. "
        "Never share your PIN or OTP with anyone."
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        key: _micKey,
        onPressed: () {
          HapticFeedback.lightImpact();
          _speakGuide();
        },
        backgroundColor: const Color(0xFF6366F1),
        child: const Icon(Icons.mic, color: Colors.white),
      ),
      body: SimpleHeaderScaffold(
        title: 'Learn Banking',
        trailing: IconButton(
          icon: const Icon(Icons.help_outline, color: Color(0xFF1E293B)),
          onPressed: showTutorial,
          tooltip: 'Show Help',
        ),
        body: Stack(
          children: [
            Positioned(
              top: 20,
              left: -20,
              child: blurOrb(const Color(0xFFE9D5FF), 130),
            ),
            Positioned(
              bottom: 30,
              right: -24,
              child: blurOrb(const Color(0xFFDBEAFE), 120),
            ),
            GridView.builder(
              itemCount: items.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: .95,
              ),
              itemBuilder: (context, i) {
                final item = items[i];
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 320 + (i * 90)),
                  curve: Curves.easeOutBack,
                  builder: (context, value, child) => Opacity(
                    opacity: value.clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: Offset(0, (1 - value) * 20),
                      child: child,
                    ),
                  ),
                  child: InkWell(
                    key: item.$1 == 'Set Your MPIN'
                        ? _mpinKey
                        : item.$1 == 'eKYC Simulation'
                            ? _ekycKey
                            : item.$1 == 'Pay to Bank Account'
                                ? _payBankKey
                                : null,
                    borderRadius: BorderRadius.circular(18),
                    onTap: item.$4 == null
                        ? null
                        : () {
                            HapticFeedback.lightImpact();
                            Navigator.pushNamed(context, item.$4!);
                          },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: const [
                          BoxShadow(
                            blurRadius: 10,
                            color: Color(0x14000000),
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: item.$3),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(item.$2, color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              item.$1,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class MpinSetupSimulationScreen extends StatefulWidget {
  const MpinSetupSimulationScreen({super.key});

  @override
  State<MpinSetupSimulationScreen> createState() =>
      _MpinSetupSimulationScreenState();
}

class _MpinSetupSimulationScreenState extends State<MpinSetupSimulationScreen> {
  // VoiceService static
  String _firstMpin = '';
  String _confirmMpin = '';
  bool _isConfirmStep = false;
  String? _errorText;
  bool _setupSuccess = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speak('Enter your four digit MPIN.');
    });
  }

  @override
  void dispose() {
    VoiceService.stop();
    super.dispose();
  }

  Future<void> _speak(String text) async {
    VoiceService.speak(text);
  }

  void _onNumberTap(String value) {
    if (_setupSuccess) return;
    var justFinishedFirst = false;
    setState(() {
      _errorText = null;
      if (!_isConfirmStep) {
        if (_firstMpin.length < 4) {
          _firstMpin += value;
          if (_firstMpin.length == 4) {
            _isConfirmStep = true;
            justFinishedFirst = true;
          }
        }
      } else {
        if (_confirmMpin.length < 4) {
          _confirmMpin += value;
          if (_confirmMpin.length == 4) {
            _validateMpin();
          }
        }
      }
    });
    if (justFinishedFirst) {
      _speak('Enter the same MPIN again to confirm.');
    }
  }

  void _onBackspace() {
    if (_setupSuccess) return;
    setState(() {
      _errorText = null;
      if (_isConfirmStep && _confirmMpin.isNotEmpty) {
        _confirmMpin = _confirmMpin.substring(0, _confirmMpin.length - 1);
      } else if (_isConfirmStep && _confirmMpin.isEmpty) {
        _isConfirmStep = false;
        if (_firstMpin.isNotEmpty) {
          _firstMpin = _firstMpin.substring(0, _firstMpin.length - 1);
        }
      } else if (_firstMpin.isNotEmpty) {
        _firstMpin = _firstMpin.substring(0, _firstMpin.length - 1);
      }
    });
  }

  Future<void> _validateMpin() async {
    if (_firstMpin != _confirmMpin) {
      setState(() {
        _errorText = 'MPIN does not match';
        _confirmMpin = '';
      });
      await _speak('MPIN does not match. Try again.');
      return;
    }

    setState(() => _setupSuccess = true);
    await _speak(
      'MPIN setup successful. Never share your MPIN with anyone, even bank officials.',
    );
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Security Learning'),
        content: const Text(
          'Never share your MPIN with anyone, even bank officials.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Understood'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeText = _isConfirmStep ? 'Confirm MPIN' : 'Enter MPIN';
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return SimpleHeaderScaffold(

      title: 'Set Your MPIN',
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  const Icon(Icons.lock, size: 54, color: Color(0xFF0284C7)),
                  const SizedBox(height: 10),
                  Text(
                    activeText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _pinDots(_firstMpin.length, 'Enter MPIN'),
                  const SizedBox(height: 12),
                  _pinDots(_confirmMpin.length, 'Confirm MPIN'),
                  if (_errorText != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _errorText!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFDC2626),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  if (_setupSuccess) ...[
                    const SizedBox(height: 14),
                    const Icon(
                      Icons.check_circle,
                      color: Color(0xFF16A34A),
                      size: 64,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'MPIN setup successful',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF16A34A),
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/banking/secure-keypad'),
                      child: const Text('Continue'),
                    ),
                  ],
                  if (!_setupSuccess) ...[
                    const SizedBox(height: 18),
                    _numericKeypad(
                      onNumberTap: _onNumberTap,
                      onBackspaceTap: _onBackspace,
                      enabled: !_setupSuccess,
                    ),
                  ],
                  SizedBox(height: 16 + bottomInset),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _pinDots(int length, String label) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF64748B))),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (index) {
            final filled = index < length;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled ? const Color(0xFF0284C7) : const Color(0xFFE2E8F0),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class RandomizedSecureKeypadScreen extends StatefulWidget {
  const RandomizedSecureKeypadScreen({super.key});

  @override
  State<RandomizedSecureKeypadScreen> createState() =>
      _RandomizedSecureKeypadScreenState();
}

class _RandomizedSecureKeypadScreenState
    extends State<RandomizedSecureKeypadScreen> {
  // VoiceService static
  final List<int> _keys = List<int>.generate(10, (i) => i);
  String _enteredPin = '';
  String? _securityMessage;

  static const _shuffleGuidance =
      'The numbers are shuffled to protect your PIN from theft.';
  static const _entrySecurityMessage =
      'This prevents screen recording attacks and shoulder surfing.';

  @override
  void initState() {
    super.initState();
    _keys.shuffle(math.Random());
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _speak(_shuffleGuidance);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Voice Guidance: The numbers are shuffled to protect your PIN from theft.',
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    VoiceService.stop();
    super.dispose();
  }

  Future<void> _speak(String text) async {
    VoiceService.speak(text);
  }

  Future<void> _shuffleKeys() async {
    setState(() => _keys.shuffle(math.Random()));
    await _speak(_shuffleGuidance);
  }

  void _onNumberTap(int number) {
    if (_enteredPin.length >= 4) return;
    final next = _enteredPin + number.toString();
    setState(() {
      _enteredPin = next;
      if (_enteredPin.length == 4) {
        _securityMessage = _entrySecurityMessage;
      }
    });
    if (next.length == 4) {
      _speak(_entrySecurityMessage);
    }
  }

  void _onBackspace() {
    if (_enteredPin.isEmpty) return;
    setState(() {
      _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
      if (_enteredPin.length < 4) {
        _securityMessage = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return SimpleHeaderScaffold(

      title: 'Randomized Secure Keypad',
      trailing: IconButton.filledTonal(
        onPressed: _shuffleKeys,
        icon: const Icon(Icons.refresh),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Enter 4-digit PIN',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(4, (index) {
                      final filled = index < _enteredPin.length;
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: filled
                              ? const Color(0xFF0284C7)
                              : const Color(0xFFE2E8F0),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 18),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _keys.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.4,
                    ),
                    itemBuilder: (context, index) {
                      final value = _keys[index];
                      return FilledButton(
                        onPressed: () => _onNumberTap(value),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF1D4ED8),
                          textStyle: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: Text('$value'),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _onBackspace,
                    icon: const Icon(Icons.backspace),
                    label: const Text('Backspace'),
                  ),
                  if (_securityMessage != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF22C55E)),
                      ),
                      child: Text(
                        _securityMessage!,
                        style: const TextStyle(
                          color: Color(0xFF166534),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  SizedBox(height: 16 + bottomInset),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

Widget _numericKeypad({
  required ValueChanged<String> onNumberTap,
  required VoidCallback onBackspaceTap,
  required bool enabled,
}) {
  final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', '<'];
  return GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: keys.length,
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 3,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.4,
    ),
    itemBuilder: (context, index) {
      final key = keys[index];
      if (key.isEmpty) return const SizedBox.shrink();
      return FilledButton(
        onPressed: !enabled
            ? null
            : () {
                if (key == '<') {
                  onBackspaceTap();
                } else {
                  onNumberTap(key);
                }
              },
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF0F172A),
          textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        child: key == '<' ? const Icon(Icons.backspace) : Text(key),
      );
    },
  );
}

class GovernmentServicesScreen extends StatelessWidget {
  const GovernmentServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SimpleHeaderScaffold(

      title: 'Government Services',
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('📄', style: TextStyle(fontSize: 90)),
            SizedBox(height: 10),
            Text(
              'Government Services',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 8),
            Text('Coming soon...', style: TextStyle(color: Color(0xFF64748B))),
          ],
        ),
      ),
    );
  }
}

class ScamDetectionGameScreen extends StatefulWidget {
  const ScamDetectionGameScreen({super.key});

  @override
  State<ScamDetectionGameScreen> createState() =>
      _ScamDetectionGameScreenState();
}

class _ScamDetectionGameScreenState extends State<ScamDetectionGameScreen> {
  int _stage = 0; // 0 dashboard, 1 gameplay, 2 completion
  String? _selected;
  int _correct = 0;
  int _mistakes = 0;

  @override
  Widget build(BuildContext context) {
    return SimpleHeaderScaffold(

      title: 'Scam Detection Game',
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        child: switch (_stage) {
          0 => _gameDashboard(),
          1 => _gamePlay(),
          _ => _completion(),
        },
      ),
    );
  }

  Widget _gameDashboard() {
    final categories = [
      ('Phishing Messages', Icons.mail, false),
      ('Scam Calls', Icons.phone, false),
      ('Fake Links', Icons.link, false),
      ('WhatsApp Scams', Icons.chat, true),
    ];
    return ListView(
      key: const ValueKey('dash'),
      padding: const EdgeInsets.all(14),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [Color(0xFF3B82F6), Color(0xFF0284C7)],
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Day Streak: 5',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 6),
              Text('Level 3 / 10', style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Choose a Scenario',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.05,
          ),
          itemBuilder: (context, i) {
            final c = categories[i];
            final locked = c.$3;
            return InkWell(
              onTap: locked
                  ? null
                  : () {
                      setState(() {
                        _stage = 1;
                      });
                    },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: locked
                        ? const Color(0xFFCBD5E1)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      locked ? Icons.lock : c.$2,
                      size: 34,
                      color: locked
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF0EA5E9),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      c.$1,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _gamePlay() {
    return ListView(
      key: const ValueKey('play'),
      padding: const EdgeInsets.all(14),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF59E0B),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Text(
            'Find what is wrong in this message',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFCA5A5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _tappable('SBI-ALERT', 'sender'),
              _tappable(
                'Your bank account is blocked. Click here to verify immediately:',
                'message',
              ),
              _tappable('sbi-update-secure.net', 'url'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (_selected != null)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _selected == 'url'
                  ? const Color(0xFFECFDF5)
                  : const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _selected == 'url'
                    ? const Color(0xFF22C55E)
                    : const Color(0xFFEF4444),
              ),
            ),
            child: Text(
              _selected == 'url'
                  ? "Correct! This link is suspicious. Real bank URLs don't look like this."
                  : 'Not quite! Look carefully. What seems unusual about this message?',
            ),
          ),
        if (_selected == 'url') ...[
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              setState(() {
                _stage = 2;
                _correct = 2;
              });
            },
            child: const Text('Ignore & delete'),
          ),
        ],
      ],
    );
  }

  Widget _tappable(String label, String key) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () {
          setState(() {
            _selected = key;
            if (key == 'url') {
              _correct++;
            } else {
              _mistakes++;
            }
          });
        },
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _selected == key
                ? (_selected == 'url'
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFFEE2E2))
                : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: key == 'url'
                  ? const Color(0xFF2563EB)
                  : const Color(0xFF334155),
            ),
          ),
        ),
      ),
    );
  }

  Widget _completion() {
    final score = (_correct + _mistakes) == 0
        ? 0
        : ((_correct / (_correct + _mistakes)) * 100).round();
    final passed = score >= 75;
    return Center(
      key: const ValueKey('done'),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$score%',
              style: TextStyle(
                fontSize: 56,
                fontWeight: FontWeight.w800,
                color: passed
                    ? const Color(0xFF16A34A)
                    : const Color(0xFFDC2626),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              passed ? 'Excellent Work!' : 'Keep Practicing!',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text('Correct: $_correct  |  Mistakes: $_mistakes'),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () => setState(() {
                _stage = 1;
                _selected = null;
                _correct = 0;
                _mistakes = 0;
              }),
              child: Text(passed ? 'Next Level' : 'Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}

class ScamReport {
  final String name;
  final String title;
  final String description;
  int helpfulCount;
  final String category;
  final DateTime time;

  ScamReport({
    required this.name,
    required this.title,
    required this.description,
    required this.helpfulCount,
    required this.category,
    required this.time,
  });
}

class ScamReportingFeedScreen extends StatefulWidget {
  const ScamReportingFeedScreen({super.key});

  @override
  State<ScamReportingFeedScreen> createState() =>
      _ScamReportingFeedScreenState();
}

class _ScamReportingFeedScreenState extends State<ScamReportingFeedScreen> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  final List<ScamReport> _scamReports = [
    ScamReport(
      name: 'Rajesh K.',
      title: 'Fake SBI Call Scam',
      description: 'Someone called pretending to be from bank and asked for OTP. Stay vigilant!',
      helpfulCount: 25,
      category: 'OTP Fraud',
      time: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    ScamReport(
      name: 'Anonymous',
      title: 'WhatsApp Lottery Message',
      description: 'Received a message saying I won 5 lakh rupees. It asked for processing fees. Classic scam!',
      helpfulCount: 42,
      category: 'Fake Links',
      time: DateTime.now().subtract(const Duration(hours: 5)),
    ),
  ];

  // VoiceService static

  @override
  Widget build(BuildContext context) {
    final latestReport = _scamReports.isNotEmpty ? _scamReports.first : null;

    return SimpleHeaderScaffold(
      title: 'Community Siren',
      trailing: IconButton.filled(
        style: IconButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
        onPressed: () => _openCreatePost(context),
        icon: const Icon(Icons.add_alert),
      ),
      body: Column(
        children: [
          if (latestReport != null) _buildWarningOfDay(latestReport),
          const SizedBox(height: 12),
          Expanded(
            child: _scamReports.isEmpty
                ? _buildEmptyState()
                : AnimatedList(
                    key: _listKey,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    initialItemCount: _scamReports.length,
                    itemBuilder: (context, index, animation) {
                      return _buildAnimatedCard(_scamReports[index], animation);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarningOfDay(ScamReport latest) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEF4444), Color(0xFFF97316)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFEF4444).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SIREN ALERT - TODAY',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  latest.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedCard(ScamReport report, Animation<double> animation) {
    return SlideTransition(
      position: animation.drive(
        Tween(begin: const Offset(1, 0), end: Offset.zero)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
      ),
      child: FadeTransition(
        opacity: animation,
        child: _postCard(report),
      ),
    );
  }

  Widget _postCard(ScamReport report) {
    final colors = _getCategoryColors(report.category);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.$1.withOpacity(0.08),
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.$1.withOpacity(0.2), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: colors.$1.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCategoryChip(report.category, colors.$1),
                Text(
                  _timeAgo(report.time),
                  style: const TextStyle(color: Colors.black45, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              report.title,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 20,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              report.description,
              style: const TextStyle(color: Color(0xFF475569), fontSize: 15, height: 1.4),
            ),
            const SizedBox(height: 10),
            Text(
              'Reported by: ${report.name}',
              style: TextStyle(
                color: colors.$1.withOpacity(0.8),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _HelpfulButton(
                    count: report.helpfulCount,
                    color: colors.$1,
                    onTap: () {
                      setState(() {
                        report.helpfulCount++;
                      });
                      HapticFeedback.lightImpact();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showComments(),
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: const Text('Comments'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF64748B),
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String category, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(
        category,
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }

  (Color, Color) _getCategoryColors(String category) {
    switch (category) {
      case 'Phone Scam':
        return (const Color(0xFF3B82F6), const Color(0xFF60A5FA));
      case 'OTP Fraud':
        return (const Color(0xFFF97316), const Color(0xFFFB923C));
      case 'Fake Links':
        return (const Color(0xFF8B5CF6), const Color(0xFFA78BFA));
      case 'Job Scam':
        return (const Color(0xFF10B981), const Color(0xFF34D399));
      default:
        return (const Color(0xFF64748B), const Color(0xFF94A3B8));
    }
  }

  String _timeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inHours < 1) return 'Just now';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shield_outlined, size: 80, color: Colors.grey.withOpacity(0.3)),
          const SizedBox(height: 16),
          const Text(
            'No scam alerts yet. Stay safe!',
            style: TextStyle(color: Colors.grey, fontSize: 18),
          ),
        ],
      ),
    );
  }

  void _showComments() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Comments', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            const Text('No comments yet. Be the first to discuss!'),
            const SizedBox(height: 20),
            FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ],
        ),
      ),
    );
  }

  Future<void> _openCreatePost(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String selectedCategory = 'Phone Scam';

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '📢 Report a Scam',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1E293B)),
              ),
              const SizedBox(height: 18),
              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
                items: ['Phone Scam', 'OTP Fraud', 'Fake Links', 'Job Scam']
                    .map((String c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setDialogState(() => selectedCategory = v!),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  labelText: 'Alert Title',
                  hintText: 'e.g. Fake Amazon Link',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: descCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Details',
                  hintText: 'Describe what happened...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color(0xFFEF4444),
                  ),
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty || descCtrl.text.trim().isEmpty) return;
                    _addReport(
                      ScamReport(
                        name: 'You',
                        title: titleCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        helpfulCount: 0,
                        category: selectedCategory,
                        time: DateTime.now(),
                      ),
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text('Broadcast Alert 🚨', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addReport(ScamReport report) {
    setState(() {
      _scamReports.insert(0, report);
    });
    _listKey.currentState?.insertItem(0, duration: const Duration(milliseconds: 500));
    
    // Siren Effects
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: const Row(
          children: [
            Icon(Icons.notifications_active, color: Colors.white),
            SizedBox(width: 8),
            Text('🚨 SIREN: New Scam Alert Added!', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
    VoiceService.speak('Warning. A new scam has been reported by the community.');
  }
}

class _HelpfulButton extends StatefulWidget {
  final int count;
  final Color color;
  final VoidCallback onTap;

  const _HelpfulButton({required this.count, required this.color, required this.onTap});

  @override
  State<_HelpfulButton> createState() => _HelpfulButtonState();
}

class _HelpfulButtonState extends State<_HelpfulButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 150));
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: FilledButton.icon(
        onPressed: () {
          _controller.forward().then((_) => _controller.reverse());
          widget.onTap();
        },
        icon: const Icon(Icons.thumb_up, size: 18),
        label: Text('Helpful (${widget.count})'),
        style: FilledButton.styleFrom(
          backgroundColor: widget.color,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  int _tab = 3;
  bool _darkMode = false;
  bool _notifications = true;
  bool _audio = true;
  bool _anonymous = false;
  String _language = 'English';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF8FAFC), Color(0xFFEFF6FF)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              ListView(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 110),
                children: [
                  screenHeader(context, 'Profile & Settings'),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3B82F6), Color(0xFF0284C7)],
                      ),
                    ),
                    child: const Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          child: Icon(Icons.person, size: 40),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Divya',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Learning to stay safe online',
                          style: TextStyle(color: Color(0xE6FFFFFF)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _settingSwitch(
                    Icons.dark_mode,
                    'Dark Mode',
                    _darkMode,
                    (v) => setState(() => _darkMode = v),
                  ),
                  _settingTile(
                    Icons.language,
                    'Language',
                    _language,
                    onTap: _pickLanguage,
                  ),
                  _settingSwitch(
                    Icons.notifications,
                    'Notifications',
                    _notifications,
                    (v) => setState(() => _notifications = v),
                  ),
                  _settingSwitch(
                    Icons.volume_up,
                    'Audio Assistant',
                    _audio,
                    (v) => setState(() => _audio = v),
                  ),
                  _settingSwitch(
                    Icons.lock,
                    'Post as Anonymous',
                    _anonymous,
                    (v) => setState(() => _anonymous = v),
                  ),
                ],
              ),
              _BottomNav(
                active: _tab,
                onTap: (i) {
                  setState(() => _tab = i);
                  final route = [
                    '/dashboard',
                    '/scam-game',
                    '/scam-feed',
                    '/profile',
                  ][i];
                  if (route != '/profile') Navigator.pushNamed(context, route);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _settingSwitch(
    IconData icon,
    String title,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Card(
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        secondary: Icon(icon),
      ),
    );
  }

  Widget _settingTile(
    IconData icon,
    String title,
    String value, {
    VoidCallback? onTap,
  }) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(value),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }

  Future<void> _pickLanguage() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in ['English', 'Hindi', 'Marathi'])
              ListTile(
                title: Text(item),
                onTap: () => Navigator.pop(context, item),
              ),
          ],
        ),
      ),
    );
    if (selected != null) setState(() => _language = selected);
  }
}

class SimpleHeaderScaffold extends StatelessWidget {

  final String title;
  final Widget body;
  final Widget? trailing;

  const SimpleHeaderScaffold({
    required this.title,
    required this.body,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFFF8FAFC), Colors.white]),
        ),
        child: SafeArea(
          child: Column(
            children: [
              screenHeader(context, title, trailing: trailing),

              Expanded(
                child: Padding(padding: const EdgeInsets.all(14), child: body),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget screenHeader(BuildContext context, String title, {Widget? trailing}) {

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
    ),
    child: Row(
      children: [
        IconButton.filledTonal(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
        ),
        trailing ??
            IconButton.filledTonal(
              onPressed: () {},
              icon: const Icon(Icons.volume_up),
            ),
      ],
    ),
  );
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            blurRadius: 12,
            color: Color(0x14000000),
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Progress',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 8),
          LinearProgressIndicator(value: .65, minHeight: 10),
          SizedBox(height: 8),
          Text('65% Completed', style: TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _QuickTipsStrip extends StatefulWidget {
  const _QuickTipsStrip();

  @override
  State<_QuickTipsStrip> createState() => _QuickTipsStripState();
}

class _QuickTipsStripState extends State<_QuickTipsStrip> {
  final ScrollController _controller = ScrollController();
  Timer? _timer;
  final _tips = const [
    'Never share OTP',
    'Check links before clicking',
    'Banks never ask for passwords',
    'Verify before sharing details',
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 28), (_) {
      if (!_controller.hasClients) return;
      final max = _controller.position.maxScrollExtent;
      final current = _controller.offset + .6;
      _controller.jumpTo(current > max ? 0 : current);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Safety Tips',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 76,
          child: ListView.builder(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            itemCount: _tips.length * 2,
            itemBuilder: (context, i) {
              final tip = _tips[i % _tips.length];
              return Container(
                width: 270,
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(blurRadius: 8, color: Color(0x10000000)),
                  ],
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Color(0xFF10B981),
                      child: Icon(Icons.shield, color: Colors.white),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(tip)),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int active;
  final ValueChanged<int> onTap;

  const _BottomNav({required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tabs = [
      (Icons.home, 'Home'),
      (Icons.sports_esports, 'Games'),
      (Icons.warning_amber_rounded, 'Reports'),
      (Icons.person, 'Profile'),
    ];
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        margin: const EdgeInsets.all(10),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              blurRadius: 12,
              color: Color(0x22000000),
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(tabs.length, (i) {
            final tab = tabs[i];
            final selected = i == active;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => onTap(i),
                child: Container(
                  width: 78,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: selected
                        ? const LinearGradient(
                            colors: [Color(0xFFE0F2FE), Color(0xFFDCFCE7)],
                          )
                        : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        tab.$1,
                        color: selected
                            ? const Color(0xFF0284C7)
                            : const Color(0xFF94A3B8),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tab.$2,
                        style: TextStyle(
                          color: selected
                              ? const Color(0xFF0284C7)
                              : const Color(0xFF94A3B8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _FloatingScamBot extends StatefulWidget {
  const _FloatingScamBot({super.key});

  @override
  State<_FloatingScamBot> createState() => _FloatingScamBotState();
}

class _FloatingScamBotState extends State<_FloatingScamBot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 20,
      bottom: 100,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          return Transform.translate(
            offset: Offset(0, -6 * math.sin(t * math.pi)),
            child: child,
          );
        },
        child: GestureDetector(
          onTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => const _ScamBotSheet(),
            );
          },
          child: Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFF0EA5E9), Color(0xFF10B981)],
              ),
              boxShadow: [
                BoxShadow(
                  blurRadius: 14,
                  color: Color(0x22000000),
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(Icons.smart_toy, color: Colors.white, size: 32),
          ),
        ),
      ),
    );
  }
}

TargetFocus _createTutorialTarget({
  required GlobalKey keyTarget,
  required String title,
  required String desc,
  ContentAlign align = ContentAlign.bottom,
}) {
  return TargetFocus(
    identify: title,
    keyTarget: keyTarget,
    alignSkip: Alignment.topRight,
    contents: [
      TargetContent(
        align: align,
        child: _TutorialTooltip(title: title, desc: desc),
      ),
    ],
  );
}

class _TutorialTooltip extends StatefulWidget {
  final String title;
  final String desc;

  const _TutorialTooltip({required this.title, required this.desc});

  @override
  State<_TutorialTooltip> createState() => _TutorialTooltipState();
}

class _TutorialTooltipState extends State<_TutorialTooltip> {
  // VoiceService static

  @override
  void initState() {
    super.initState();
    // Speak automatically when the step is shown
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) VoiceService.speak(widget.desc);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            blurRadius: 15,
            color: Color(0x33000000),
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    fontSize: 22,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => VoiceService.speak(widget.desc),
                icon: const Icon(Icons.volume_up, color: Color(0xFF0284C7)),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            widget.desc,
            style: const TextStyle(
              color: Color(0xFF334155),
              fontSize: 17,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScamBotSheet extends StatefulWidget {
  const _ScamBotSheet();

  @override
  State<_ScamBotSheet> createState() => _ScamBotSheetState();
}

class _ScamBotSheetState extends State<_ScamBotSheet> {
  int _scenario = 0;
  String? _feedback;
  final List<Map<String, dynamic>> _scenarios = [
    {
      'message':
          'Hello sir, your bank account will be blocked. Share your OTP immediately!',
      'correct': "I will not share OTP",
      'wrong': "Okay, I will share",
    },
    {
      'message':
          'Congratulations! You won ₹50,000! Click this link to claim: bit.ly/prize2024',
      'correct': "I won't click unknown links",
      'wrong': 'Let me click and check',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final item = _scenarios[_scenario];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFCBD5E1),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Scam Practice Chat',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFFECACA)),
            ),
            child: Text(item['message']),
          ),
          const SizedBox(height: 10),
          _botOption(item['correct'], true),
          const SizedBox(height: 8),
          _botOption(item['wrong'], false),
          if (_feedback != null) ...[
            const SizedBox(height: 10),
            Text(
              _feedback!,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _botOption(String text, bool correct) {
    return OutlinedButton(
      onPressed: () {
        setState(() {
          _feedback = correct
              ? 'Excellent! Never share OTP or click suspicious links.'
              : 'This is risky. Please choose the safe response.';
          _scenario = (_scenario + 1) % _scenarios.length;
        });
      },
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 48),
      ),
      child: Text(text),
    );
  }
}

Widget blurOrb(Color color, double size) {

  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color.withValues(alpha: .35),
      boxShadow: [
        BoxShadow(color: color.withValues(alpha: .2), blurRadius: 46),
      ],
    ),
  );
}
