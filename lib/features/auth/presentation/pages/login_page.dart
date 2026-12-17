import 'package:auth/core/services/session_storage_service.dart';
import 'package:auth/core/utils/app_snackbar.dart';
import 'package:auth/core/utils/validators.dart';
import 'package:auth/features/auth/presentation/pages/register_page.dart';
import 'package:auth/features/auth/presentation/widgets/auth_shell.dart';
import 'package:auth/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:auth/features/auth/services/auth_service.dart';
import 'package:flutter/material.dart';

/// Halaman login menggunakan email, password, dan opsi "Simpan login".
class LoginPage extends StatefulWidget {
  /// Membuat [LoginPage] dengan dependensi opsional untuk testing.
  const LoginPage({
    super.key,
    this.authService,
    this.sessionStorage,
  });

  /// Service autentikasi Firebase.
  final AuthService? authService;

  /// Service penyimpanan preferensi login lokal.
  final SessionStorageService? sessionStorage;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  late final AuthService _authService;
  late final SessionStorageService _sessionStorage;
  bool _obscurePassword = true;
  bool _saveLogin = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
    _sessionStorage = widget.sessionStorage ?? SessionStorageService();
    _loadSavedLogin();
  }

  /// Memuat status "Simpan login" dan email tersimpan dari SharedPreferences.
  Future<void> _loadSavedLogin() async {
    final saveLogin = await _sessionStorage.isSaveLoginEnabled();
    final savedEmail = await _sessionStorage.getSavedEmail();
    if (!mounted) return;
    setState(() {
      _saveLogin = saveLogin;
      if (savedEmail != null && savedEmail.isNotEmpty) {
        _emailController.text = savedEmail;
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Memvalidasi form, melakukan login ke Firebase, lalu menyimpan sesi ke SharedPreferences.
  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);
    try {
      await _authService.signInWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
      await _sessionStorage.saveLoginSession(
        email: _emailController.text,
        saveLogin: _saveLogin,
      );
    } on AuthException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } catch (_) {
      if (mounted) {
        showAppSnackBar(context, 'Terjadi kesalahan tak terduga.', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Mengirim email reset password ke alamat email yang diisi di form.
  Future<void> _resetPassword() async {
    final emailError = Validators.email(_emailController.text);
    if (emailError != null) {
      showAppSnackBar(
        context,
        'Masukkan email yang valid terlebih dahulu.',
        isError: true,
      );
      return;
    }

    try {
      await _authService.sendPasswordResetEmail(email: _emailController.text);
      if (mounted) {
        showAppSnackBar(
          context,
          'Link reset password telah dikirim ke email Anda.',
        );
      }
    } on AuthException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AuthShell(
      icon: Icons.bolt_rounded,
      title: 'Selamat Datang',
      subtitle: 'Masuk untuk mengakses ruang kerja dan catatan tersinkronisasi Anda.',
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Belum punya akun?',
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
          TextButton(
            onPressed: _isLoading
                ? null
                : () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const RegisterPage(),
                      ),
                    );
                  },
            child: const Text('Daftar'),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthTextField(
              controller: _emailController,
              label: 'Email',
              hint: 'nama@email.com',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: Validators.email,
            ),
            const SizedBox(height: 16),
            AuthTextField(
              controller: _passwordController,
              label: 'Password',
              hint: 'Minimal 6 karakter',
              prefixIcon: Icons.lock_outlined,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              validator: Validators.password,
              onFieldSubmitted: (_) => _submit(),
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: _isLoading
                        ? null
                        : () => setState(() => _saveLogin = !_saveLogin),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: 24,
                            width: 24,
                            child: Checkbox(
                              value: _saveLogin,
                              onChanged: _isLoading
                                  ? null
                                  : (value) {
                                      setState(
                                        () => _saveLogin = value ?? false,
                                      );
                                    },
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Simpan login',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _isLoading ? null : _resetPassword,
                  child: const Text('Lupa password?'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _isLoading ? null : _submit,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Masuk'),
            ),
          ],
        ),
      ),
    );
  }
}
