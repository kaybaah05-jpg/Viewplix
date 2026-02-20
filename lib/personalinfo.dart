// Viewplix — Netflix-style streaming app (all-in-one)
// UI patterns inspired by https://github.com/AmirBayat0/Movies-app-Flutter
import 'dart:math' as math;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:personalinfo/models/movie.dart';
import 'package:personalinfo/services/movie_service.dart';

// --- Theme & colors ---
class _AppColors {
  _AppColors._();
  // Dark mode
  static const Color background = Color(0xFF0D0D0D);
  static const Color surface = Color(0xFF141414);
  static const Color card = Color(0xFF1A1A1A);
  // Common
  static const Color accent = Color(0xFFE50914);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB3B3B3);
  static const Color textMuted = Color(0xFF808080);
}

class _AppTheme {
  _AppTheme._();
  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _AppColors.background,
        colorScheme: ColorScheme.dark(
          primary: _AppColors.accent,
          surface: _AppColors.surface,
          onSurface: _AppColors.textPrimary,
          onPrimary: Colors.white,
        ),
        textTheme: GoogleFonts.bebasNeueTextTheme(
          ThemeData.dark().textTheme.copyWith(
                bodyLarge: TextStyle(color: _AppColors.textPrimary),
                bodyMedium: TextStyle(color: _AppColors.textSecondary),
              ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          titleTextStyle: GoogleFonts.bebasNeue(
            fontSize: 28,
            color: _AppColors.textPrimary,
            letterSpacing: 2,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            textStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ),
      );
}

// --- Viewplix logo ---
class ViewplixLogo extends StatelessWidget {
  const ViewplixLogo({
    super.key,
    this.fontSize = 48,
    this.letterSpacing = 4,
    this.showPlayIcon = true,
  });
  final double fontSize;
  final double letterSpacing;
  final bool showPlayIcon;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (showPlayIcon) ...[
          Container(
            width: fontSize * 0.5,
            height: fontSize * 0.5,
            decoration: BoxDecoration(
              color: _AppColors.accent,
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: _AppColors.accent.withValues(alpha: 0.6),
                  blurRadius: 12,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: fontSize * 0.4),
          ),
          SizedBox(width: fontSize * 0.25),
        ],
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => LinearGradient(
            colors: [_AppColors.textPrimary, _AppColors.textPrimary.withValues(alpha: 0.9)],
          ).createShader(bounds),
          child: Text(
            'VIEW',
            style: GoogleFonts.bebasNeue(
              fontSize: fontSize,
              letterSpacing: letterSpacing,
              height: 1,
              color: Colors.white,
            ),
          ),
        ),
        Text(
          'PLIX',
          style: GoogleFonts.bebasNeue(
            fontSize: fontSize,
            letterSpacing: letterSpacing,
            height: 1,
            color: _AppColors.accent,
            shadows: [
              Shadow(color: _AppColors.accent.withValues(alpha: 0.5), blurRadius: 16),
            ],
          ),
        ),
      ],
    );
  }
}

// --- Floating orbs ---
class _FloatingOrb extends StatefulWidget {
  const _FloatingOrb({
    required this.size,
    required this.delay,
    required this.duration,
    this.color,
    this.left,
    this.top,
  });
  final double size;
  final Duration delay;
  final Duration duration;
  final Color? color;
  final double? left;
  final double? top;

  @override
  State<_FloatingOrb> createState() => _FloatingOrbState();
}

class _FloatingOrbState extends State<_FloatingOrb> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _float;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _float = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _opacity = Tween<double>(begin: 0, end: 0.35).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    Future.delayed(widget.delay, () {
      if (mounted) _controller.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final dy = math.sin(_float.value * math.pi * 2) * 20;
        return Positioned(
          left: widget.left,
          top: widget.top != null ? widget.top! + dy : null,
          bottom: widget.top == null ? null : dy,
          child: Opacity(
            opacity: _opacity.value,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color ?? _AppColors.accent,
                boxShadow: [
                  BoxShadow(
                    color: (widget.color ?? _AppColors.accent).withValues(alpha: 0.4),
                    blurRadius: widget.size * 0.5,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// --- Film strip ---
class _FilmStripShape extends StatefulWidget {
  const _FilmStripShape({this.size = 40, this.delay = Duration.zero});
  final double size;
  final Duration delay;

  @override
  State<_FilmStripShape> createState() => _FilmStripShapeState();
}

class _FilmStripShapeState extends State<_FilmStripShape> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotate;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 2500));
    _rotate = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _opacity = Tween<double>(begin: 0, end: 0.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    Future.delayed(widget.delay, () {
      if (mounted) _controller.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.rotate(
            angle: _rotate.value * math.pi * 0.08,
            child: Icon(Icons.movie_filter_rounded, size: widget.size, color: _AppColors.textMuted),
          ),
        );
      },
    );
  }
}

// --- Splash screen ---
class _SplashScreen extends StatefulWidget {
  const _SplashScreen();

  @override
  State<_SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<_SplashScreen> {
  static const _splashDuration = Duration(milliseconds: 3200);

  @override
  void initState() {
    super.initState();
    Future.delayed(_splashDuration, _navigateToHome);
  }

  void _navigateToHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const _LoginScreen(),
        transitionDuration: const Duration(milliseconds: 800),
        reverseTransitionDuration: const Duration(milliseconds: 600),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.03),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      backgroundColor: _AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          ..._buildFloatingOrbs(size),
          Positioned(left: size.width * 0.1, top: size.height * 0.15, child: const _FilmStripShape(delay: Duration(milliseconds: 200))),
          Positioned(right: size.width * 0.12, top: size.height * 0.2, child: const _FilmStripShape(size: 32, delay: Duration(milliseconds: 400))),
          Positioned(left: size.width * 0.2, bottom: size.height * 0.25, child: const _FilmStripShape(size: 28, delay: Duration(milliseconds: 100))),
          Positioned(right: size.width * 0.15, bottom: size.height * 0.2, child: const _FilmStripShape(size: 36, delay: Duration(milliseconds: 300))),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const ViewplixLogo(fontSize: 52, letterSpacing: 6, showPlayIcon: true)
                    .animate()
                    .fadeIn(duration: 600.ms, curve: Curves.easeOut)
                    .scale(begin: const Offset(0.7, 0.7), end: const Offset(1, 1), duration: 700.ms, curve: Curves.easeOutCubic)
                    .then(delay: 200.ms)
                    .shimmer(duration: 1200.ms, color: _AppColors.textSecondary.withValues(alpha: 0.3)),
                const SizedBox(height: 24),
                Text(
                  'Stream what you love',
                  style: TextStyle(color: _AppColors.textSecondary.withValues(alpha: 0.9), fontSize: 14, letterSpacing: 3),
                )
                    .animate()
                    .fadeIn(delay: 400.ms, duration: 500.ms)
                    .slideY(begin: 0.2, end: 0, duration: 500.ms, curve: Curves.easeOut),
              ],
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 48),
                child: SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(_AppColors.accent),
                  ),
                ).animate().fadeIn(delay: 800.ms),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildFloatingOrbs(Size size) {
    return [
      _FloatingOrb(size: 120, delay: Duration.zero, duration: const Duration(milliseconds: 3000), color: _AppColors.accent.withValues(alpha: 0.15), left: size.width * 0.1, top: size.height * 0.2),
      _FloatingOrb(size: 80, delay: const Duration(milliseconds: 400), duration: const Duration(milliseconds: 3500), color: _AppColors.textMuted.withValues(alpha: 0.2), left: size.width * 0.7, top: size.height * 0.15),
      _FloatingOrb(size: 60, delay: const Duration(milliseconds: 200), duration: const Duration(milliseconds: 2800), color: _AppColors.accent.withValues(alpha: 0.12), left: size.width * 0.75, top: size.height * 0.6),
      _FloatingOrb(size: 100, delay: const Duration(milliseconds: 600), duration: const Duration(milliseconds: 3200), color: _AppColors.textMuted.withValues(alpha: 0.15), left: size.width * 0.05, top: size.height * 0.65),
      _FloatingOrb(size: 70, delay: const Duration(milliseconds: 300), duration: const Duration(milliseconds: 2900), color: _AppColors.accent.withValues(alpha: 0.1), left: size.width * 0.6, top: size.height * 0.75),
    ];
  }
}

// --- Lowercase text input formatter ---
class _LowercaseTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    return TextEditingValue(
      text: newValue.text.toLowerCase(),
      selection: newValue.selection,
    );
  }
}

// --- Login screen ---
class _LoginScreen extends StatefulWidget {
  const _LoginScreen();

  @override
  State<_LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<_LoginScreen> {
  late TextEditingController _credentialController;
  late TextEditingController _passwordController;
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _credentialController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _credentialController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    final credential = _credentialController.text;
    if (credential.isNotEmpty && _passwordController.text.isNotEmpty) {
      setState(() => _isLoading = true);
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (!mounted) return;
        // Extract username: if email, use text before @; otherwise use as-is
        final displayName = credential.contains('@') ? credential.split('@')[0] : credential;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Welcome back, $displayName!'),
            backgroundColor: _AppColors.accent,
            duration: const Duration(milliseconds: 2000),
          ),
        );
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const _HomeScreen(),
            transitionDuration: const Duration(milliseconds: 800),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
                child: child,
              );
            },
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      backgroundColor: _AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _AppColors.background,
                  _AppColors.surface.withValues(alpha: 0.3),
                ],
              ),
            ),
          ),
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _AppColors.accent.withValues(alpha: 0.1),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -80,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _AppColors.accent.withValues(alpha: 0.08),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: SizedBox(
                height: size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const ViewplixLogo(fontSize: 48, letterSpacing: 4, showPlayIcon: true)
                        .animate()
                        .fadeIn(duration: 600.ms)
                        .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1), duration: 600.ms),
                    const SizedBox(height: 48),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome Back',
                            style: GoogleFonts.bebasNeue(
                              fontSize: 32,
                              letterSpacing: 2,
                              color: _AppColors.textPrimary,
                            ),
                          )
                              .animate()
                              .fadeIn(delay: 200.ms)
                              .slideX(begin: -0.1, end: 0),
                          const SizedBox(height: 8),
                          Text(
                            'Sign in to continue streaming',
                            style: TextStyle(
                              fontSize: 14,
                              color: _AppColors.textSecondary,
                              letterSpacing: 0.5,
                            ),
                          )
                              .animate()
                              .fadeIn(delay: 300.ms)
                              .slideX(begin: -0.1, end: 0),
                          const SizedBox(height: 32),
                          Text(
                            'Username or Email',
                            style: TextStyle(
                              fontSize: 12,
                              color: _AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _credentialController,
                            style: TextStyle(color: _AppColors.textPrimary),
                            inputFormatters: <TextInputFormatter>[
                              _LowercaseTextInputFormatter(),
                            ],
                            decoration: InputDecoration(
                              hintText: 'Enter username or email',
                              hintStyle: TextStyle(color: _AppColors.textMuted.withValues(alpha: 0.5)),
                              filled: true,
                              fillColor: _AppColors.card,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              prefixIcon: Icon(Icons.person_outline, color: _AppColors.accent, size: 18),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            ),
                          )
                              .animate()
                              .fadeIn(delay: 400.ms)
                              .slideY(begin: 0.1, end: 0),
                          const SizedBox(height: 20),
                          Text(
                            'Password',
                            style: TextStyle(
                              fontSize: 12,
                              color: _AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _passwordController,
                            style: TextStyle(color: _AppColors.textPrimary),
                            obscureText: !_isPasswordVisible,
                            decoration: InputDecoration(
                              hintText: 'Enter your password',
                              hintStyle: TextStyle(color: _AppColors.textMuted.withValues(alpha: 0.5)),
                              filled: true,
                              fillColor: _AppColors.card,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              prefixIcon: Icon(Icons.lock_outline, color: _AppColors.accent, size: 18),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _isPasswordVisible ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                                  color: _AppColors.accent,
                                  size: 18,
                                ),
                                onPressed: () {
                                  setState(() => _isPasswordVisible = !_isPasswordVisible);
                                },
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            ),
                          )
                              .animate()
                              .fadeIn(delay: 500.ms)
                              .slideY(begin: 0.1, end: 0),
                          const SizedBox(height: 32),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _handleLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _AppColors.accent,
                                disabledBackgroundColor: _AppColors.accent.withValues(alpha: 0.5),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 4,
                              ),
                              child: _isLoading
                                  ? SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(_AppColors.textPrimary),
                                      ),
                                    )
                                  : Text(
                                      'Sign In',
                                      style: GoogleFonts.bebasNeue(
                                        fontSize: 16,
                                        letterSpacing: 2,
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          )
                              .animate()
                              .fadeIn(delay: 600.ms)
                              .slideY(begin: 0.1, end: 0),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Don't have an account? ",
                                style: TextStyle(color: _AppColors.textSecondary, fontSize: 12),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    PageRouteBuilder(
                                      pageBuilder: (context, animation, secondaryAnimation) => const _SignUpScreen(),
                                      transitionDuration: const Duration(milliseconds: 600),
                                      transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                        return SlideTransition(
                                          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(
                                            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
                                          ),
                                          child: child,
                                        );
                                      },
                                    ),
                                  );
                                },
                                child: Text(
                                  'Sign Up',
                                  style: TextStyle(
                                    color: _AppColors.accent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1,
                                  ),
                                ),
                              )
                            ],
                          )
                              .animate()
                              .fadeIn(delay: 700.ms),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Sign Up screen ---
class _SignUpScreen extends StatefulWidget {
  const _SignUpScreen();

  @override
  State<_SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<_SignUpScreen> {
  late TextEditingController _usernameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;
  bool _agreeToTerms = false;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleSignUp() {
    if (_usernameController.text.isEmpty || _emailController.text.isEmpty || 
        _passwordController.text.isEmpty || _confirmPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please fill in all fields'),
          backgroundColor: Colors.red,
          duration: const Duration(milliseconds: 1500),
        ),
      );
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Passwords do not match'),
          backgroundColor: Colors.red,
          duration: const Duration(milliseconds: 1500),
        ),
      );
      return;
    }
    if (!_agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please agree to terms and conditions'),
          backgroundColor: Colors.red,
          duration: const Duration(milliseconds: 1500),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Welcome, ${_usernameController.text}!'),
          backgroundColor: _AppColors.accent,
          duration: const Duration(milliseconds: 2000),
        ),
      );
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const _HomeScreen(),
          transitionDuration: const Duration(milliseconds: 800),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              child: child,
            );
          },
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _AppColors.background,
                  _AppColors.surface.withValues(alpha: 0.3),
                ],
              ),
            ),
          ),
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _AppColors.accent.withValues(alpha: 0.1),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -80,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _AppColors.accent.withValues(alpha: 0.08),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Icon(Icons.arrow_back_rounded, color: _AppColors.accent, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Create Account',
                          style: GoogleFonts.bebasNeue(
                            fontSize: 28,
                            letterSpacing: 2,
                            color: _AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Join Viewplix and start streaming',
                      style: TextStyle(
                        fontSize: 14,
                        color: _AppColors.textSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'Username',
                      style: TextStyle(
                        fontSize: 12,
                        color: _AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _usernameController,
                      style: TextStyle(color: _AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Choose your username',
                        hintStyle: TextStyle(color: _AppColors.textMuted.withValues(alpha: 0.5)),
                        filled: true,
                        fillColor: _AppColors.card,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: Icon(Icons.person_outline, color: _AppColors.accent, size: 18),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Email',
                      style: TextStyle(
                        fontSize: 12,
                        color: _AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _emailController,
                      style: TextStyle(color: _AppColors.textPrimary),
                      inputFormatters: <TextInputFormatter>[
                        _LowercaseTextInputFormatter(),
                      ],
                      decoration: InputDecoration(
                        hintText: 'Enter your email',
                        hintStyle: TextStyle(color: _AppColors.textMuted.withValues(alpha: 0.5)),
                        filled: true,
                        fillColor: _AppColors.card,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: Icon(Icons.email_outlined, color: _AppColors.accent, size: 18),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Password',
                      style: TextStyle(
                        fontSize: 12,
                        color: _AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _passwordController,
                      style: TextStyle(color: _AppColors.textPrimary),
                      obscureText: !_isPasswordVisible,
                      decoration: InputDecoration(
                        hintText: 'Create a strong password',
                        hintStyle: TextStyle(color: _AppColors.textMuted.withValues(alpha: 0.5)),
                        filled: true,
                        fillColor: _AppColors.card,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: Icon(Icons.lock_outline, color: _AppColors.accent, size: 18),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordVisible ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                            color: _AppColors.accent,
                            size: 18,
                          ),
                          onPressed: () {
                            setState(() => _isPasswordVisible = !_isPasswordVisible);
                          },
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Confirm Password',
                      style: TextStyle(
                        fontSize: 12,
                        color: _AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _confirmPasswordController,
                      style: TextStyle(color: _AppColors.textPrimary),
                      obscureText: !_isConfirmPasswordVisible,
                      decoration: InputDecoration(
                        hintText: 'Confirm your password',
                        hintStyle: TextStyle(color: _AppColors.textMuted.withValues(alpha: 0.5)),
                        filled: true,
                        fillColor: _AppColors.card,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: Icon(Icons.lock_outline, color: _AppColors.accent, size: 18),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isConfirmPasswordVisible ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                            color: _AppColors.accent,
                            size: 18,
                          ),
                          onPressed: () {
                            setState(() => _isConfirmPasswordVisible = !_isConfirmPasswordVisible);
                          },
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Checkbox(
                          value: _agreeToTerms,
                          onChanged: (val) => setState(() => _agreeToTerms = val ?? false),
                          fillColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
                            return _AppColors.accent;
                          }),
                          checkColor: Colors.white,
                          side: BorderSide(color: _AppColors.accent, width: 2),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _agreeToTerms = !_agreeToTerms),
                            child: Text(
                              'I agree to Terms & Conditions',
                              style: TextStyle(
                                fontSize: 12,
                                color: _AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleSignUp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _AppColors.accent,
                          disabledBackgroundColor: _AppColors.accent.withValues(alpha: 0.5),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 4,
                        ),
                        child: _isLoading
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(_AppColors.textPrimary),
                                ),
                              )
                            : Text(
                                'Create Account',
                                style: GoogleFonts.bebasNeue(
                                  fontSize: 16,
                                  letterSpacing: 2,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already have an account? ',
                            style: TextStyle(color: _AppColors.textSecondary, fontSize: 12),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: Text(
                              'Sign In',
                              style: TextStyle(
                                color: _AppColors.accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Profile screen ---
class _ProfileScreen extends StatefulWidget {
  const _ProfileScreen();

  @override
  State<_ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<_ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Icon(Icons.arrow_back_rounded, color: _AppColors.accent, size: 24),
        ),
        title: Text(
          'My Profile',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: _AppColors.textPrimary,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _AppColors.background,
                  _AppColors.surface.withValues(alpha: 0.2),
                  _AppColors.background,
                ],
              ),
            ),
          ),
          // Decorative blur circles
          Positioned(
            top: -80,
            right: -80,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _AppColors.accent.withValues(alpha: 0.08),
                boxShadow: [
                  BoxShadow(
                    color: _AppColors.accent.withValues(alpha: 0.1),
                    blurRadius: 50,
                    spreadRadius: 20,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _AppColors.accent.withValues(alpha: 0.06),
                boxShadow: [
                  BoxShadow(
                    color: _AppColors.accent.withValues(alpha: 0.08),
                    blurRadius: 60,
                    spreadRadius: 30,
                  ),
                ],
              ),
            ),
          ),
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  // Premium avatar
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [_AppColors.accent, _AppColors.accent.withValues(alpha: 0.6)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _AppColors.accent.withValues(alpha: 0.5),
                          blurRadius: 20,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(Icons.person_rounded, size: 60, color: _AppColors.textPrimary),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1), duration: 500.ms, curve: Curves.easeOutCubic),
                  const SizedBox(height: 28),
                  // Welcome text
                  Text(
                    'Premium Member',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: _AppColors.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 100.ms, duration: 400.ms)
                      .slideY(begin: 0.2, end: 0, curve: Curves.easeOutCubic),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _AppColors.accent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Unlimited Access',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _AppColors.accent,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),
                  // Features section title
                  Text(
                    'Your Benefits',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _AppColors.textPrimary,
                      letterSpacing: 0.5,
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 150.ms)
                      .slideX(begin: -0.2, end: 0),
                  const SizedBox(height: 16),
                  // Features cards
                  _buildModernProfileCard(
                    'Unlimited Streaming',
                    'watch unlimited movies and shows',
                    Icons.play_circle_filled_rounded,
                  )
                      .animate()
                      .fadeIn(delay: 200.ms, duration: 400.ms)
                      .slideY(begin: 0.15, end: 0, curve: Curves.easeOutCubic),
                  const SizedBox(height: 12),
                  _buildModernProfileCard(
                    'Ad-Free Experience',
                    'enjoy entertainment without interruptions',
                    Icons.block_rounded,
                  )
                      .animate()
                      .fadeIn(delay: 250.ms, duration: 400.ms)
                      .slideY(begin: 0.15, end: 0, curve: Curves.easeOutCubic),
                  const SizedBox(height: 12),
                  _buildModernProfileCard(
                    'Download & Offline',
                    'download content to watch anywhere',
                    Icons.download_rounded,
                  )
                      .animate()
                      .fadeIn(delay: 300.ms, duration: 400.ms)
                      .slideY(begin: 0.15, end: 0, curve: Curves.easeOutCubic),
                  const SizedBox(height: 36),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) => const _LoginScreen(),
                            transitionDuration: const Duration(milliseconds: 600),
                            transitionsBuilder: (context, animation, secondaryAnimation, child) {
                              return FadeTransition(
                                opacity: CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
                                child: child,
                              );
                            },
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: _AppColors.accent, width: 2),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        'Logout',
                        style: TextStyle(
                          color: _AppColors.accent,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 400.ms)
                      .slideY(begin: 0.15, end: 0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernProfileCard(String title, String subtitle, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _AppColors.accent.withValues(alpha: 0.15), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_AppColors.accent.withValues(alpha: 0.2), _AppColors.accent.withValues(alpha: 0.08)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: _AppColors.accent, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: _AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: _AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.check_circle_rounded, color: _AppColors.accent.withValues(alpha: 0.6), size: 20),
        ],
      ),
    );
  }
}

// --- Home screen ---
class _HomeScreen extends StatefulWidget {
  const _HomeScreen();

  @override
  State<_HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<_HomeScreen> {
  List<Movie> _trending = [];
  List<Movie> _popular = [];
  List<Movie> _action = [];
  List<Movie> _comedy = [];
  List<Movie> _drama = [];
  bool _loading = true;
  final Set<int> _favorites = {};
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final svc = MovieService.instance;
    final results = await Future.wait([
      svc.getTrending(),
      svc.getPopular(),
      svc.getAction(),
      svc.getComedy(),
      svc.getDrama(),
    ]);
    if (!mounted) return;
    setState(() {
      _trending = results[0];
      _popular = results[1];
      _action = results[2];
      _comedy = results[3];
      _drama = results[4];
      _loading = false;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showSearchDialog() {
    _searchController.clear();
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: _AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Search Movies',
                style: GoogleFonts.bebasNeue(fontSize: 24, letterSpacing: 2, color: _AppColors.textPrimary),
              ),
              const SizedBox(height: 16),
              StatefulBuilder(
                builder: (ctx, setDialogState) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _searchController,
                      style: TextStyle(color: _AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Enter movie title',
                        hintStyle: TextStyle(color: _AppColors.textMuted.withValues(alpha: 0.5)),
                        filled: true,
                        fillColor: _AppColors.surface,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                        prefixIcon: Icon(Icons.search, color: _AppColors.accent),
                      ),
                      onChanged: (val) => setDialogState(() {}),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 300,
                      child: Builder(
                        builder: (context) {
                          final query = _searchController.text.toLowerCase();
                          final allMovies = [..._trending, ..._popular, ..._action, ..._comedy, ..._drama];
                          final filtered = query.isEmpty
                              ? []
                              : allMovies.where((m) => m.title.toLowerCase().contains(query)).toList();
                          
                          if (query.isEmpty) {
                            return Center(
                              child: Text(
                                'Start typing to search...',
                                style: TextStyle(color: _AppColors.textSecondary, fontSize: 13),
                              ),
                            );
                          }
                          
                          if (filtered.isEmpty) {
                            return Center(
                              child: Text(
                                'No results found',
                                style: TextStyle(color: _AppColors.textSecondary, fontSize: 13),
                              ),
                            );
                          }
                          
                          return ListView.builder(
                            shrinkWrap: true,
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final movie = filtered[index];
                              return ListTile(
                                title: Text(movie.title, style: TextStyle(color: _AppColors.textPrimary, fontSize: 13)),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  _showMovieDetail(context, movie);
                                },
                              );
                            },
                          );
                        },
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

  void _toggleFavorite(int movieId) {
    setState(() {
      if (_favorites.contains(movieId)) {
        _favorites.remove(movieId);
      } else {
        _favorites.add(movieId);
      }
    });
  }

  void _showFavorites() {
    if (_favorites.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('No favorites yet. Add some movies!'),
          backgroundColor: _AppColors.accent,
          duration: const Duration(milliseconds: 1500),
        ),
      );
      return;
    }

    final allMovies = [..._trending, ..._popular, ..._action, ..._comedy, ..._drama];
    final favoriteMovies = allMovies.where((m) => _favorites.contains(m.id)).toList();

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: _AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Your Favorites',
                style: GoogleFonts.bebasNeue(fontSize: 24, letterSpacing: 2, color: _AppColors.textPrimary),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 400,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: favoriteMovies.length,
                  itemBuilder: (context, index) {
                    final movie = favoriteMovies[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.pop(ctx);
                        _showMovieDetail(context, movie);
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _AppColors.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: _AppColors.accent.withValues(alpha: 0.2)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.favorite, color: _AppColors.accent, size: 16),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                movie.title,
                                style: TextStyle(color: _AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            backgroundColor: _AppColors.background,
            title: const ViewplixLogo(fontSize: 26, letterSpacing: 2, showPlayIcon: false),
            centerTitle: false,
            actions: [
              Tooltip(
                message: 'Search movies & shows',
                child: IconButton(
                  icon: const Icon(Icons.search_rounded),
                  onPressed: _showSearchDialog,
                ),
              ),
              Tooltip(
                message: 'Your favorites',
                child: IconButton(
                  icon: Icon(Icons.favorite, color: _favorites.isEmpty ? Colors.grey : _AppColors.accent),
                  onPressed: _showFavorites,
                ),
              ),
              Tooltip(
                message: 'Settings',
                child: IconButton(
                  icon: const Icon(Icons.settings_rounded),
                  onPressed: () {
                    Navigator.of(context).push(
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) => const _SettingsScreen(),
                        transitionDuration: const Duration(milliseconds: 600),
                        transitionsBuilder: (context, animation, secondaryAnimation, child) {
                          return FadeTransition(
                            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
                            child: child,
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
              Tooltip(
                message: 'View profile',
                child: IconButton(
                  icon: const Icon(Icons.person_outline_rounded),
                  onPressed: () {
                    Navigator.of(context).push(
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) => const _ProfileScreen(),
                        transitionDuration: const Duration(milliseconds: 600),
                        transitionsBuilder: (context, animation, secondaryAnimation, child) {
                          return FadeTransition(
                            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
                            child: child,
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          if (_loading)
            const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(_AppColors.accent),
                ),
              ),
            )
          else
            ...[
              SliverToBoxAdapter(
                child: _HeroCard(
                  featured: _trending.isNotEmpty ? _trending.first : null,
                ),
              ),
              _SectionRow(title: 'Trending Now', movies: _trending, favorites: _favorites, onFavoriteToggle: _toggleFavorite),
              _SectionRow(title: 'Popular on Viewplix', movies: _popular, favorites: _favorites, onFavoriteToggle: _toggleFavorite),
              _SectionRow(title: 'Action & Adventure', movies: _action, favorites: _favorites, onFavoriteToggle: _toggleFavorite),
              _SectionRow(title: 'Comedies', movies: _comedy, favorites: _favorites, onFavoriteToggle: _toggleFavorite),
              _SectionRow(title: 'Drama', movies: _drama, favorites: _favorites, onFavoriteToggle: _toggleFavorite),
            ],
        ],
      ),
    );
  }
}

class _HeroCard extends StatefulWidget {
  const _HeroCard({this.featured});
  final Movie? featured;

  @override
  State<_HeroCard> createState() => _HeroCardState();
}

class _HeroCardState extends State<_HeroCard> with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _hoverAnimation;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _hoverAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  void _setHovered(bool hovered) {
    if (hovered) {
      _hoverController.forward();
    } else {
      _hoverController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasBackdrop = widget.featured != null && widget.featured!.hasImage;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: MouseRegion(
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (hasBackdrop)
                  CachedNetworkImage(
                    imageUrl: widget.featured!.backdropUrl('w780'),
                    fit: BoxFit.cover,
                    placeholder: (context, url) => _heroPlaceholder(),
                    errorWidget: (context, url, error) => _heroPlaceholder(),
                  )
                else
                  _heroPlaceholder(),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.7),
                      ],
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: _hoverAnimation,
                  builder: (context, child) {
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.2 * _hoverAnimation.value),
                        border: Border.all(
                          color: _AppColors.accent.withValues(alpha: 0.4 * _hoverAnimation.value),
                          width: 1.5 * _hoverAnimation.value,
                        ),
                      ),
                    );
                  },
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: widget.featured != null ? () => _showMovieDetail(context, widget.featured!) : null,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (widget.featured != null)
                                    Text(
                                      widget.featured!.title,
                                      style: GoogleFonts.bebasNeue(
                                        fontSize: 22,
                                        letterSpacing: 2,
                                        color: _AppColors.textPrimary,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  if (widget.featured != null && widget.featured!.voteAverage != null) ...[
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Icon(Icons.star_rounded, size: 16, color: Colors.amber.shade400),
                                        const SizedBox(width: 6),
                                        Text(
                                          widget.featured!.voteAverage!.toStringAsFixed(1),
                                          style: TextStyle(fontSize: 14, color: _AppColors.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ],
                                  const SizedBox(height: 4),
                                  Text(
                                    widget.featured != null ? 'Tap for details' : 'Your next binge starts here',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: _AppColors.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: ScaleTransition(
                                scale: Tween<double>(begin: 0.8, end: 1.0).animate(
                                  CurvedAnimation(parent: _hoverController, curve: Curves.easeOut),
                                ),
                                child: Icon(
                                  Icons.play_circle_filled_rounded,
                                  size: 32,
                                  color: _AppColors.accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic);
  }

  Widget _heroPlaceholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _AppColors.accent.withValues(alpha: 0.4),
            _AppColors.surface,
            _AppColors.card,
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.play_circle_fill_rounded, size: 64, color: _AppColors.accent),
            const SizedBox(height: 8),
            Text(
              'Continue Watching',
              style: GoogleFonts.bebasNeue(fontSize: 22, letterSpacing: 2, color: _AppColors.textPrimary),
            ),
            Text(
              'Your next binge starts here',
              style: TextStyle(fontSize: 12, color: _AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionRow extends StatefulWidget {
  const _SectionRow({
    required this.title,
    required this.movies,
    required this.favorites,
    required this.onFavoriteToggle,
  });
  final String title;
  final List<Movie> movies;
  final Set<int> favorites;
  final Function(int) onFavoriteToggle;

  @override
  State<_SectionRow> createState() => _SectionRowState();
}

class _SectionRowState extends State<_SectionRow> {
  final ScrollController _scrollController = ScrollController();
  bool _showRightArrow = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateArrowVisibility);
  }

  void _updateArrowVisibility() {
    final canScroll = _scrollController.position.maxScrollExtent > 0;
    final isAtEnd = _scrollController.offset >= _scrollController.position.maxScrollExtent - 50;
    
    if (mounted && (isAtEnd != !_showRightArrow || !canScroll != !_showRightArrow)) {
      setState(() => _showRightArrow = canScroll && !isAtEnd);
    }
  }

  void _scrollRight() {
    _scrollController.animateTo(
      _scrollController.offset + 300,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.movies.isEmpty ? List<Movie?>.filled(10, null) : widget.movies.map<Movie?>((m) => m).toList();
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Text(
              widget.title,
              style: GoogleFonts.bebasNeue(
                fontSize: 18,
                letterSpacing: 1.5,
                color: _AppColors.textPrimary,
              ),
            ),
          ),
          Stack(
            children: [
              SizedBox(
                height: 180,
                child: ListView.builder(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: _PosterCard(
                        movie: list[index],
                        index: index,
                        isFavorite: widget.favorites.contains(list[index]?.id),
                        onFavoriteToggle: widget.onFavoriteToggle,
                      ),
                    );
                  },
                ),
              ),
              if (_showRightArrow)
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 50,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.transparent,
                          _AppColors.background.withValues(alpha: 0.7),
                        ],
                      ),
                    ),
                    child: Center(
                      child: Material(
                        color: Colors.transparent,
                        child: IconButton(
                          tooltip: 'Scroll to see more',
                          icon: const Icon(Icons.chevron_right_rounded),
                          color: _AppColors.accent,
                          onPressed: _scrollRight,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _PosterCard extends StatefulWidget {
  const _PosterCard({
    required this.movie,
    required this.index,
    required this.isFavorite,
    required this.onFavoriteToggle,
  });
  final Movie? movie;
  final int index;
  final bool isFavorite;
  final Function(int) onFavoriteToggle;

  @override
  State<_PosterCard> createState() => _PosterCardState();
}

class _PosterCardState extends State<_PosterCard> with SingleTickerProviderStateMixin {
  static const _placeholderColors = [
    _AppColors.accent,
    Color(0xFF2D2D6E),
    Color(0xFF1B4D3E),
    Color(0xFF4A1B1B),
    Color(0xFF3D2D5C),
  ];

  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  void _onHoverDown() => _scaleController.forward();
  void _onHoverUp() => _scaleController.reverse();

  void _showFavoriteMenu() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          widget.movie!.title,
          style: TextStyle(color: _AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 16),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        content: Text(
          widget.isFavorite ? 'Remove from favorites?' : 'Add to favorites?',
          style: TextStyle(color: _AppColors.textSecondary, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: TextStyle(color: _AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              widget.onFavoriteToggle(widget.movie!.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    widget.isFavorite ? '${widget.movie!.title} removed from favorites' : '${widget.movie!.title} added to favorites',
                  ),
                  backgroundColor: _AppColors.accent,
                  duration: const Duration(milliseconds: 1200),
                ),
              );
            },
            child: Text(
              widget.isFavorite ? 'Remove' : 'Add',
              style: TextStyle(color: _AppColors.accent, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final posterUrl = widget.movie?.posterUrl() ?? '';
    final hasImage = posterUrl.isNotEmpty;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: GestureDetector(
        onTapDown: (_) => _onHoverDown(),
        onTapUp: (_) {
          _onHoverUp();
          if (widget.movie != null) _showMovieDetail(context, widget.movie!);
        },
        onTapCancel: _onHoverUp,
        onLongPress: widget.movie != null ? _showFavoriteMenu : null,
        child: MouseRegion(
          onEnter: (_) => _onHoverDown(),
          onExit: (_) => _onHoverUp(),
          child: SizedBox(
            width: 120,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: _placeholderColors[widget.index % _placeholderColors.length].withValues(alpha: 0.8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.4),
                            blurRadius: 10,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          hasImage
                              ? CachedNetworkImage(
                                  imageUrl: posterUrl,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => _posterPlaceholder(),
                                  errorWidget: (context, url, error) => _posterPlaceholder(),
                                )
                              : _posterPlaceholder(),
                          if (widget.movie != null && widget.movie!.voteAverage != null)
                            Positioned(
                              top: 8,
                              left: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.6),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.star_rounded, size: 12, color: Colors.amber.shade400),
                                    const SizedBox(width: 4),
                                    Text(
                                      widget.movie!.voteAverage!.toStringAsFixed(1),
                                      style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (widget.movie != null)
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.5),
                                  ],
                                ),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.play_circle_filled_rounded,
                                  size: 40,
                                  color: _AppColors.accent,
                                ).animate().fadeIn(duration: 300.ms).scale(begin: const Offset(0.5, 0.5), end: const Offset(1, 1)),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (widget.movie != null && widget.movie!.title.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Tooltip(
                    message: widget.movie!.title,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Expanded(
                          child: Text(
                            widget.movie!.title,
                            style: TextStyle(
                              fontSize: 11,
                              color: _AppColors.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          widget.isFavorite ? Icons.favorite : Icons.favorite_outline,
                          size: 14,
                          color: widget.isFavorite ? _AppColors.accent : Colors.black54,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: (80 * widget.index).ms).slideX(begin: 0.1, end: 0, curve: Curves.easeOutCubic);
  }

  Widget _posterPlaceholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _placeholderColors[widget.index % _placeholderColors.length].withValues(alpha: 0.9),
            _placeholderColors[(widget.index + 1) % _placeholderColors.length].withValues(alpha: 0.7),
          ],
        ),
      ),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.image, size: 44, color: Colors.white.withValues(alpha: 0.08)),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), shape: BoxShape.circle),
              child: const Icon(Icons.play_arrow_rounded, size: 28, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

void _showMovieDetail(BuildContext context, Movie movie) {
  showModalBottomSheet(
    context: context,
    backgroundColor: _AppColors.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollController) => SingleChildScrollView(
        controller: scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: _AppColors.textMuted,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            if (movie.hasImage)
              Padding(
                padding: const EdgeInsets.all(16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: CachedNetworkImage(
                      imageUrl: movie.backdropUrl('w780'),
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(color: _AppColors.surface),
                      errorWidget: (context, url, error) => Container(color: _AppColors.surface),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                movie.title,
                style: GoogleFonts.bebasNeue(
                  fontSize: 24,
                  letterSpacing: 2,
                  color: _AppColors.textPrimary,
                ),
              ),
            ),
            if (movie.voteAverage != null || movie.releaseDate != null) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    if (movie.voteAverage != null) ...[
                      Icon(Icons.star_rounded, size: 18, color: Colors.amber.shade400),
                      const SizedBox(width: 6),
                      Text(
                        movie.voteAverage!.toStringAsFixed(1),
                        style: TextStyle(fontSize: 14, color: _AppColors.textSecondary),
                      ),
                      const SizedBox(width: 16),
                    ],
                    if (movie.releaseDate != null && movie.releaseDate!.isNotEmpty) ...[
                      Icon(Icons.calendar_today_rounded, size: 16, color: _AppColors.textMuted),
                      const SizedBox(width: 6),
                      Text(
                        movie.releaseDate!,
                        style: TextStyle(fontSize: 13, color: _AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (movie.overview != null && movie.overview!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Overview',
                      style: GoogleFonts.bebasNeue(
                        fontSize: 14,
                        letterSpacing: 1,
                        color: _AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      movie.overview!,
                      style: TextStyle(fontSize: 13, color: _AppColors.textSecondary, height: 1.5),
                    ),
                  ],
                ),
              ),
            ],
            if (movie.cast != null && movie.cast!.isNotEmpty) ...[
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Cast',
                  style: GoogleFonts.bebasNeue(
                    fontSize: 14,
                    letterSpacing: 1,
                    color: _AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 110,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: movie.cast!.length,
                  itemBuilder: (context, index) {
                    final actor = movie.cast![index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: _CastMember(
                        actorName: actor['name'] ?? 'Unknown',
                        character: actor['character'] ?? 'Unknown Role',
                      ),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    ),
  );
}

class _CastMember extends StatelessWidget {
  const _CastMember({
    required this.actorName,
    required this.character,
  });
  final String actorName;
  final String character;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _AppColors.surface,
            border: Border.all(
              color: _AppColors.accent.withValues(alpha: 0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: _AppColors.accent.withValues(alpha: 0.2),
                blurRadius: 8,
              ),
            ],
          ),
          child: Center(
            child: Icon(
              Icons.person_rounded,
              size: 32,
              color: _AppColors.accent.withValues(alpha: 0.7),
            ),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: 80,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                actorName,
                style: TextStyle(
                  fontSize: 11,
                  color: _AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
              Text(
                character,
                style: TextStyle(
                  fontSize: 9,
                  color: _AppColors.textMuted,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn().scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1));
  }
}

// --- Settings screen ---
class _SettingsScreen extends StatefulWidget {
  const _SettingsScreen();

  @override
  State<_SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<_SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: _AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Icon(Icons.arrow_back_rounded, color: _AppColors.accent, size: 24),
          ),
          title: Text(
            'Settings',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: _AppColors.textPrimary,
              letterSpacing: 0.5,
            ),
          ),
          centerTitle: true,
        ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    _AppColors.background,
                    _AppColors.surface.withValues(alpha: 0.2),
                    _AppColors.background,
                  ],
                ),
              ),
            ),
            // Decorative blur circles
            Positioned(
              top: -80,
              right: -80,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _AppColors.accent.withValues(alpha: 0.08),
                  boxShadow: [
                    BoxShadow(
                      color: _AppColors.accent.withValues(alpha: 0.1),
                      blurRadius: 50,
                      spreadRadius: 20,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: -100,
              left: -50,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _AppColors.accent.withValues(alpha: 0.06),
                  boxShadow: [
                    BoxShadow(
                      color: _AppColors.accent.withValues(alpha: 0.08),
                      blurRadius: 60,
                      spreadRadius: 30,
                    ),
                  ],
                ),
              ),
            ),
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Display section
                    Text(
                      'Display',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _AppColors.accent,
                        letterSpacing: 1,
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 100.ms)
                        .slideX(begin: -0.2, end: 0),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Coming Soon'),
                            backgroundColor: _AppColors.accent,
                            duration: const Duration(milliseconds: 1200),
                          ),
                        );
                      },
                      child: _buildSettingsCard(
                        title: 'Dark Mode',
                        subtitle: 'Use dark theme for less eye strain',
                        icon: Icons.dark_mode_rounded,
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 150.ms)
                        .slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 32),
                  // About section
                  Text(
                    'About',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _AppColors.accent,
                      letterSpacing: 1,
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 200.ms)
                      .slideX(begin: -0.2, end: 0),
                  const SizedBox(height: 16),
                  _buildInfoCard('App Version', '1.0.0')
                      .animate()
                      .fadeIn(delay: 250.ms)
                      .slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 12),
                  _buildInfoCard('Developed by', 'Viewplix Team')
                      .animate()
                      .fadeIn(delay: 300.ms)
                      .slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 12),
                  _buildInfoCard('Build Number', '2026.219')
                      .animate()
                      .fadeIn(delay: 350.ms)
                      .slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 32),
                  // Help section
                  Text(
                    'Help & Feedback',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _AppColors.accent,
                      letterSpacing: 1,
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 400.ms)
                      .slideX(begin: -0.2, end: 0),
                  const SizedBox(height: 16),
                  _buildSettingsCard(
                    title: 'Rate this app',
                    subtitle: 'Share your feedback on app stores',
                    icon: Icons.star_rounded,
                  )
                      .animate()
                      .fadeIn(delay: 450.ms)
                      .slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 12),
                  _buildSettingsCard(
                    title: 'Report a bug',
                    subtitle: 'Help us improve by reporting issues',
                    icon: Icons.bug_report_rounded,
                  )
                      .animate()
                      .fadeIn(delay: 500.ms)
                      .slideY(begin: 0.1, end: 0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard({
    required String title,
    required String subtitle,
    required IconData icon,
    Widget? trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _AppColors.accent.withValues(alpha: 0.15), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_AppColors.accent.withValues(alpha: 0.2), _AppColors.accent.withValues(alpha: 0.08)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: _AppColors.accent, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: _AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: _AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _AppColors.accent.withValues(alpha: 0.1), width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: _AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: _AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

// --- App entry (exported for main.dart) ---
class ViewplixApp extends StatelessWidget {
  const ViewplixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Viewplix',
      theme: _AppTheme.dark,
      home: const _SplashScreen(),
    );
  }
}
