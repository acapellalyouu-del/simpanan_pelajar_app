import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/brand.dart';
import '../main_shell.dart';

/// 1b. Masuk (Maskot) — SimPel
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nisController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;
  bool _rememberMe = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nisController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final nis = _nisController.text.trim();
    final password = _passwordController.text;
    if (nis.isEmpty || password.isEmpty) {
      setState(() => _error = 'NIS atau password salah');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await ApiClient.instance.login(nis, password);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const MainShell()));
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: SimPelColors.slate600, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: SimPelColors.inputBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: SimPelColors.focusIndigo, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SimPelColors.gray100,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 480;
          final content = Container(
            width: isWide ? 390 : double.infinity,
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            color: SimPelColors.gray100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Full-Bleed Mascot Hero + Curved Arc Divider
                Container(
                  color: SimPelColors.babyblue,
                  padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 24),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 240,
                        child: Image.asset(
                          'assets/stitch/1-node_5450073482792245403_img1.jpeg',
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                        ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        height: 40,
                        child: CustomPaint(
                          painter: _CurvedArcPainter(color: SimPelColors.gray100),
                        ),
                      ),
                    ],
                  ),
                ),

                // Bottom Curved Form Area
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Masuk',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: SimPelColors.emeraldDark,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Simpanan Pelajar Digital • SimPel',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: SimPelColors.slate600),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _nisController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                        decoration: _decoration('NIS (Nomor Induk Siswa)'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscure,
                        onSubmitted: (_) => _submit(),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                        decoration: _decoration('Password').copyWith(
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                              size: 20,
                              color: SimPelColors.slate600,
                            ),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          SizedBox(
                            width: 22,
                            height: 22,
                            child: Checkbox(
                              value: _rememberMe,
                              onChanged: (v) => setState(() => _rememberMe = v ?? true),
                              activeColor: SimPelColors.focusIndigo,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Ingat saya',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 13, color: SimPelColors.slate600),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Hubungi petugas sekolah untuk reset password.')),
                              );
                            },
                            child: const Text(
                              'Lupa password?',
                              style: TextStyle(
                                fontSize: 13,
                                color: SimPelColors.slate600,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: SimPelColors.rose700),
                        ),
                      ],
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: SimPelColors.emeraldDark,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: SimPelColors.emeraldDark.withValues(alpha: 0.7),
                            elevation: 0,
                            shape: const StadiumBorder(),
                            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                          child: _loading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Text('Masuk'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            'Belum punya akun? ',
                            style: TextStyle(fontSize: 13, color: SimPelColors.slate600),
                          ),
                          GestureDetector(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Pendaftaran akun siswa dilakukan melalui Ibu Sari / admin sekolah.')),
                              );
                            },
                            child: const Text(
                              'Hubungi Ibu Sari',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: SimPelColors.emeraldDark,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );

          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: isWide ? Center(child: content) : content,
            ),
          );
        },
      ),
    );
  }
}

class _CurvedArcPainter extends CustomPainter {
  const _CurvedArcPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, size.height)
      ..quadraticBezierTo(size.width / 2, -15, size.width, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CurvedArcPainter oldDelegate) => oldDelegate.color != color;
}
