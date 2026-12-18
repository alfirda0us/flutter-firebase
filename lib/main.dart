import 'package:auth/core/services/session_storage_service.dart';
import 'package:auth/core/theme/app_theme.dart';
import 'package:auth/features/auth/presentation/pages/auth_gate.dart';
import 'package:auth/firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

/// Titik masuk utama aplikasi Flutter.
void main() {
  // Pastikan binding Flutter siap sebelum memanggil plugin native/asinkron.
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

/// Widget akar aplikasi dengan konfigurasi tema Material 3 dan [AuthGate].
class MyApp extends StatefulWidget {
  /// Membuat instance [MyApp].
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Future<void> _initialization;

  @override
  void initState() {
    super.initState();
    _initialization = _initializeServices();
  }

  Future<void> _initializeServices() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    final sessionStorage = SessionStorageService();
    final saveLogin = await sessionStorage.isSaveLoginEnabled();
    if (!saveLogin && FirebaseAuth.instance.currentUser != null) {
      await sessionStorage.clearSessionOnSignOut();
      await FirebaseAuth.instance.signOut();
    }
  }

  void _retryInitialization() {
    setState(() {
      _initialization = _initializeServices();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auth App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: FutureBuilder<void>(
        future: _initialization,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _StartupErrorPage(
              error: snapshot.error!,
              onRetry: _retryInitialization,
            );
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const _StartupLoadingPage();
          }
          return const AuthGate();
        },
      ),
    );
  }
}

class _StartupLoadingPage extends StatelessWidget {
  const _StartupLoadingPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 14),
            Text(
              'Menyiapkan aplikasi...',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StartupErrorPage extends StatelessWidget {
  const _StartupErrorPage({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 40,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 12),
              Text(
                'Gagal menyiapkan aplikasi',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              SelectableText(error.toString(), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
            ],
          ),
        ),
      ),
    );
  }
}
