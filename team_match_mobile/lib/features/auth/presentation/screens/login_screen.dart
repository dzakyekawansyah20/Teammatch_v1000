import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../app/router.dart';
import '../providers/auth_provider.dart';
import '../widgets/constellation_background.dart';

/// Halaman Login Mobile TeamMatch (Neomorphic / Soft Glass Style dengan Dekorasi Rasi Bintang)
/// Mengikuti gaya visual terang lembut timbul dengan rasi bintang halus di tepi layar.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _isButtonPressed = false;

  String? _emailError;
  String? _passwordError;
  String? _bannerError;

  @override
  void initState() {
    super.initState();

    _emailFocusNode.addListener(() {
      if (!_emailFocusNode.hasFocus && _emailController.text.isNotEmpty) {
        _validateEmail();
      }
      setState(() {});
    });

    _passwordFocusNode.addListener(() {
      if (!_passwordFocusNode.hasFocus && _passwordController.text.isNotEmpty) {
        _validatePassword();
      }
      setState(() {});
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && context.read<AuthProvider>().isAuthenticated) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.mainShell);
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  bool _validateEmail() {
    final text = _emailController.text.trim();
    if (text.isEmpty) {
      setState(() => _emailError = 'Email wajib diisi');
      return false;
    }
    if (!text.contains('@') || !text.contains('.')) {
      setState(() => _emailError = 'Format email tidak valid');
      return false;
    }
    setState(() => _emailError = null);
    return true;
  }

  bool _validatePassword() {
    final text = _passwordController.text.trim();
    if (text.isEmpty) {
      setState(() => _passwordError = 'Kata sandi wajib diisi');
      return false;
    }
    if (text.length < 6) {
      setState(() => _passwordError = 'Kata sandi minimal 6 karakter');
      return false;
    }
    setState(() => _passwordError = null);
    return true;
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();

    setState(() => _bannerError = null);

    final isEmailValid = _validateEmail();
    final isPasswordValid = _validatePassword();
    if (!isEmailValid || !isPasswordValid) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.login(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.mainShell);
    } else {
      final msg = authProvider.errorMessage ??
          'Email atau password tidak sesuai.';
      setState(() {
        _bannerError = msg;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            msg,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
            ),
          ),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    }
  }

  void _showForgotPasswordDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFF3F7FF),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Colors.white, width: 1.5),
        ),
        title: const Text(
          'Lupa Kata Sandi?',
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w800,
            fontSize: 18,
            color: Color(0xFF08236B),
          ),
        ),
        content: const Text(
          'Silakan hubungi koordinator PJBL atau administrator akademik kampus untuk melakukan reset kata sandi akun mahasiswa Anda.',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            height: 1.5,
            color: Color(0xFF64748B),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Mengerti',
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                color: Color(0xFF2563EB),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final mediaQuery = MediaQuery.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark, // Ikon gelap di latar terang
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFEEF3FF),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFEEF3FF), // atas
                Color(0xFFE4ECFB), // tengah
                Color(0xFFDDE8FA), // bawah
              ],
            ),
          ),
          child: Stack(
            children: [
              // ================= DEKORASI RASI BINTANG (CONSTELLATION) =================
              const Positioned.fill(
                child: ConstellationBackground(),
              ),

              // ================= KONTEN FORM UTAMA =================
              SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: SingleChildScrollView(
                      clipBehavior: Clip.none, // Mencegah pemotongan bayangan halus
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.fromLTRB(
                        24.0,
                        20.0,
                        24.0,
                        mediaQuery.padding.bottom > 0
                            ? mediaQuery.padding.bottom + 24.0
                            : 48.0,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const SizedBox(height: 12),

                            // 1. TILE LOGO NEOMORPHIC (120x120dp, radius 32dp)
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F7FF),
                                borderRadius: BorderRadius.circular(32),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.70),
                                  width: 1.5,
                                ),
                                boxShadow: const [
                                  // Bayangan gelap neomorphic
                                  BoxShadow(
                                    color: Color(0x386482BE), // rgba(100,130,190,0.22)
                                    offset: Offset(6, 6),
                                    blurRadius: 16,
                                  ),
                                  // Bayangan terang neomorphic
                                  BoxShadow(
                                    color: Color(0xF2FFFFFF), // rgba(255,255,255,0.95)
                                    offset: Offset(-6, -6),
                                    blurRadius: 16,
                                  ),
                                  // Glow biru sangat tipis di bawah
                                  BoxShadow(
                                    color: Color(0x2E2563EB), // rgba(37,99,235,0.18)
                                    offset: Offset(0, 12),
                                    blurRadius: 30,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Image.asset(
                                    'assets/images/logorv.png',
                                    width: 86,
                                    height: 86,
                                    fit: BoxFit.contain,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            const Icon(
                                      Icons.group_work_rounded,
                                      size: 52,
                                      color: Color(0xFF2563EB),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),

                            // 2. Judul "Selamat datang kembali" (28sp, weight 800, #08236b)
                            const Text(
                              'Selamat datang kembali',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF08236B),
                                letterSpacing: -0.5,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // 3. Subjudul (14sp, #64748b, letter-spacing 0.2, maks 2 baris)
                            const Text(
                              'Masuk menggunakan akun mahasiswa yang telah terdaftar.',
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF64748B),
                                letterSpacing: 0.2,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 28),

                            // 4. Banner Error (Muncul hanya saat login gagal)
                            if (_bannerError != null) ...[
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  margin: const EdgeInsets.only(bottom: 20),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF2F2),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: const Color(0xFFFECACA),
                                      width: 1.0,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x0FDC2626),
                                        offset: Offset(0, 4),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.error_outline_rounded,
                                        color: Color(0xFFDC2626),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          _bannerError!,
                                          style: const TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0xFFDC2626),
                                            height: 1.35,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],

                            // 5. Field Email Kampus Mahasiswa (56dp, radius 20dp, #f3f7ff)
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12.0),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Email Kampus Mahasiswa',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF0F172A),
                                    letterSpacing: -0.1,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            _buildNeomorphicInput(
                              controller: _emailController,
                              focusNode: _emailFocusNode,
                              hintText: 'nama@student.ac.id',
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              prefixIcon: Icons.mail_outline_rounded,
                              hasError: _emailError != null,
                              onSubmitted: (_) {
                                FocusScope.of(context)
                                    .requestFocus(_passwordFocusNode);
                              },
                            ),
                            if (_emailError != null) ...[
                              const SizedBox(height: 6),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    _emailError!,
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFFDC2626),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),

                            // 6. Field Kata Sandi (56dp, radius 20dp, #f3f7ff)
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12.0),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Kata Sandi',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF0F172A),
                                    letterSpacing: -0.1,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            _buildNeomorphicInput(
                              controller: _passwordController,
                              focusNode: _passwordFocusNode,
                              hintText: 'Minimal 6 karakter',
                              obscureText: _obscurePassword,
                              keyboardType: TextInputType.visiblePassword,
                              textInputAction: TextInputAction.done,
                              prefixIcon: Icons.lock_outline_rounded,
                              hasError: _passwordError != null,
                              suffixWidget: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                  color: const Color(0xFF94A3B8),
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                              onSubmitted: (_) => _handleLogin(),
                            ),
                            if (_passwordError != null) ...[
                              const SizedBox(height: 6),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    _passwordError!,
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFFDC2626),
                                    ),
                                  ),
                                ),
                              ),
                            ] else ...[
                              const SizedBox(height: 6),
                              // Teks bantu di bawah kata sandi
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12.0),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    'Minimal 6 karakter kombinasi huruf dan angka.',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),

                            // 7. Baris "Ingat saya" & "Lupa sandi?"
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // Checkbox Neomorphic (22dp, radius 7)
                                  Flexible(
                                    child: InkWell(
                                      onTap: () {
                                        setState(() {
                                          _rememberMe = !_rememberMe;
                                        });
                                      },
                                      borderRadius: BorderRadius.circular(10),
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          minHeight: 48,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              width: 22,
                                              height: 22,
                                              decoration: BoxDecoration(
                                                color: _rememberMe
                                                    ? const Color(0xFF2563EB)
                                                    : const Color(0xFFF3F7FF),
                                                borderRadius:
                                                    BorderRadius.circular(7),
                                                border: Border.all(
                                                  color: _rememberMe
                                                      ? const Color(0xFF2563EB)
                                                      : Colors.white,
                                                  width: 1.2,
                                                ),
                                                boxShadow: _rememberMe
                                                    ? const [
                                                        BoxShadow(
                                                          color: Color(0x4D2563EB),
                                                          offset: Offset(0, 3),
                                                          blurRadius: 8,
                                                        ),
                                                      ]
                                                    : const [
                                                        BoxShadow(
                                                          color: Color(0x336482BE),
                                                          offset: Offset(2, 2),
                                                          blurRadius: 5,
                                                        ),
                                                        BoxShadow(
                                                          color: Color(0xF2FFFFFF),
                                                          offset: Offset(-2, -2),
                                                          blurRadius: 5,
                                                        ),
                                                      ],
                                              ),
                                              child: _rememberMe
                                                  ? const Icon(
                                                      Icons.check_rounded,
                                                      size: 16,
                                                      color: Colors.white,
                                                    )
                                                  : null,
                                            ),
                                            const SizedBox(width: 10),
                                            const Flexible(
                                              child: Text(
                                                'Ingat saya',
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w400,
                                                  color: Color(0xFF334155),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),

                                  // Link Lupa Sandi (#2563eb, weight 600)
                                  InkWell(
                                    onTap: _showForgotPasswordDialog,
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      alignment: Alignment.centerRight,
                                      constraints: const BoxConstraints(
                                        minHeight: 48,
                                      ),
                                      child: const Text(
                                        'Lupa sandi?',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF2563EB),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // 8. TOMBOL "MASUK AKUN" (Tinggi 58dp, radius 29dp pil penuh)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12.0),
                              child: AnimatedScale(
                                scale: _isButtonPressed ? 0.98 : 1.0,
                                duration: const Duration(milliseconds: 120),
                                child: GestureDetector(
                                  onTapDown: (_) {
                                    if (!authProvider.isLoading) {
                                      setState(() => _isButtonPressed = true);
                                    }
                                  },
                                  onTapUp: (_) {
                                    setState(() => _isButtonPressed = false);
                                  },
                                  onTapCancel: () {
                                    setState(() => _isButtonPressed = false);
                                  },
                                  child: Container(
                                    width: double.infinity,
                                    height: 58,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(29),
                                      gradient: LinearGradient(
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                        colors: authProvider.isLoading
                                            ? [
                                                const Color(0xFF2563EB)
                                                    .withValues(alpha: 0.7),
                                                const Color(0xFF1D4ED8)
                                                    .withValues(alpha: 0.7),
                                                const Color(0xFF1E40AF)
                                                    .withValues(alpha: 0.7),
                                              ]
                                            : [
                                                const Color(0xFF2563EB),
                                                const Color(0xFF1D4ED8),
                                                const Color(0xFF1E40AF),
                                              ],
                                      ),
                                      border: const Border(
                                        top: BorderSide(
                                          color: Color(0x4DFFFFFF), // kilau kaca atas 30%
                                          width: 1.0,
                                        ),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: _isButtonPressed
                                              ? const Color(0x262563EB)
                                              : const Color(0x592563EB), // rgba(37,99,235,0.35)
                                          offset: _isButtonPressed
                                              ? const Offset(0, 6)
                                              : const Offset(0, 14),
                                          blurRadius: _isButtonPressed ? 14 : 28,
                                        ),
                                      ],
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: authProvider.isLoading
                                            ? null
                                            : _handleLogin,
                                        borderRadius: BorderRadius.circular(29),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 20.0,
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              const SizedBox(width: 40), // penyeimbang ikon
                                              const Text(
                                                'Masuk Akun',
                                                style: TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontSize: 17,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.white,
                                                  letterSpacing: -0.2,
                                                ),
                                              ),
                                              // Lingkaran 40dp putih 20% dengan ikon panah / spinner
                                              Container(
                                                width: 40,
                                                height: 40,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Colors.white
                                                      .withValues(alpha: 0.20),
                                                ),
                                                child: Center(
                                                  child: authProvider.isLoading
                                                      ? const SizedBox(
                                                          width: 18,
                                                          height: 18,
                                                          child:
                                                              CircularProgressIndicator(
                                                            strokeWidth: 2.2,
                                                            valueColor:
                                                                AlwaysStoppedAnimation<
                                                                    Color>(
                                                              Colors.white,
                                                            ),
                                                          ),
                                                        )
                                                      : const Icon(
                                                          Icons
                                                              .arrow_forward_rounded,
                                                          size: 20,
                                                          color: Colors.white,
                                                        ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),

                            // 9. Link "Belum punya akun? Daftar Baru"
                            InkWell(
                              onTap: () {
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.register);
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                constraints: const BoxConstraints(
                                  minHeight: 48,
                                ),
                                alignment: Alignment.center,
                                child: const FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Belum punya akun? ',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                      Text(
                                        'Daftar Baru',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF2563EB),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // 10. Tagline kecil di bagian bawah layar
                            const Text(
                              'satu pintu masuk cerdas untuk mahasiswa',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF8194B0),
                                letterSpacing: 1.3,
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Neomorphic Input Box (Tinggi 56dp, radius 20dp, #f3f7ff, border putih 70%, margin 12dp)
  Widget _buildNeomorphicInput({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String hintText,
    required TextInputType keyboardType,
    required TextInputAction textInputAction,
    required IconData prefixIcon,
    required bool hasError,
    bool obscureText = false,
    Widget? suffixWidget,
    void Function(String)? onSubmitted,
  }) {
    final isFocused = focusNode.hasFocus;

    Color borderColor;
    List<BoxShadow> shadows;

    if (hasError) {
      borderColor = const Color(0xFFDC2626);
      shadows = const [
        BoxShadow(
          color: Color(0x26DC2626), // red ring 15%
          spreadRadius: 3,
          blurRadius: 0,
        ),
      ];
    } else if (isFocused) {
      borderColor = const Color(0xFF2563EB);
      shadows = const [
        BoxShadow(
          color: Color(0x262563EB), // blue ring 15%
          spreadRadius: 3,
          blurRadius: 0,
        ),
        BoxShadow(
          color: Color(0x1F6482BE), // inset-like inner shade
          offset: Offset(2, 2),
          blurRadius: 6,
        ),
      ];
    } else {
      borderColor = Colors.white.withValues(alpha: 0.70);
      shadows = const [
        BoxShadow(
          color: Color(0x386482BE), // rgba(100,130,190,0.22)
          offset: Offset(6, 6),
          blurRadius: 16,
        ),
        BoxShadow(
          color: Color(0xF2FFFFFF), // rgba(255,255,255,0.95)
          offset: Offset(-6, -6),
          blurRadius: 16,
        ),
      ];
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F7FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: borderColor,
          width: isFocused || hasError ? 1.5 : 1.0,
        ),
        boxShadow: shadows,
      ),
      child: Center(
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          textCapitalization: TextCapitalization.none,
          autocorrect: false,
          enableSuggestions: false,
          onSubmitted: onSubmitted,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Color(0xFF0F172A),
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: false,
            fillColor: Colors.transparent,
            hintText: hintText,
            hintStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: Color(0xFF94A3B8),
            ),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 16, right: 12),
              child: Icon(
                prefixIcon,
                size: 22,
                color: isFocused
                    ? const Color(0xFF2563EB)
                    : const Color(0xFF8194B0),
              ),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 50,
              minHeight: 22,
            ),
            suffixIcon: suffixWidget != null
                ? Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: suffixWidget,
                  )
                : null,
            suffixIconConstraints: const BoxConstraints(
              minWidth: 44,
              minHeight: 20,
            ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedErrorBorder: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ),
    );
  }
}
