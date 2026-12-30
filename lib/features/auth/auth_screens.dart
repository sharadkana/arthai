import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/arthai_theme.dart';
import '../../data/firebase/firebase_sync_service.dart';
import '../../data/repositories/arthai_store.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      final state = ref.read(arthAIProvider);
      if (!state.onboardingComplete) {
        context.go('/onboarding');
      } else {
        context.go('/');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ArthAIColors.deepNavy,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: ArthAIColors.charcoal,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: ArthAIColors.tealBright, width: 1.5),
              ),
              child: const Icon(
                Icons.account_balance_wallet_rounded,
                color: ArthAIColors.tealBright,
                size: 36,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'ArthAI',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Personal CFO & Wealth Intelligence • ₹0 Local-First',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 24),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: ArthAIColors.tealBright,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  bool _privacyConsent = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.account_balance_wallet_rounded,
                            color: ArthAIColors.tealAccent, size: 28),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Welcome to ArthAI',
                            style: TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Your privacy-first Personal CFO for Android & Web. '
                      'All financial calculations run deterministically in integer paise on your device.',
                    ),
                    const SizedBox(height: 18),
                    const ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.currency_rupee_rounded),
                      title: Text('Default Currency: INR (₹)'),
                      subtitle: Text('Indian numbering format & FY Apr–Mar support'),
                    ),
                    const ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.schedule_rounded),
                      title: Text('Timezone: Asia/Kolkata (IST)'),
                      subtitle: Text('Exact period boundaries for reports & budgets'),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _privacyConsent,
                      onChanged: (v) =>
                          setState(() => _privacyConsent = v ?? false),
                      title: const Text(
                        'I understand ArthAI stores bank statements locally by default and never executes automatic financial transactions.',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              ref
                                  .read(arthAIProvider.notifier)
                                  .completeOnboarding(
                                      privacyConsent: _privacyConsent);
                              context.go('/login');
                            },
                            child: const Text('Sign In / Cloud Sync'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: () {
                              ref
                                  .read(arthAIProvider.notifier)
                                  .completeOnboarding(
                                      privacyConsent: _privacyConsent);
                              context.go('/');
                            },
                            child: const Text('Start Locally (₹0)'),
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

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String? _statusMsg;
  bool _busy = false;

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _statusMsg = null;
    });
    final err = await FirebaseSyncService.instance
        .signInWithEmail(_emailCtrl.text, _passCtrl.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (err == null) {
      ref.read(arthAIProvider.notifier).signInLocalSession(
            name: _emailCtrl.text.split('@').first,
            email: _emailCtrl.text.trim(),
          );
      context.go('/');
    } else {
      setState(() => _statusMsg = err);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign In to ArthAI')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Account Login',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Password'),
                    ),
                    if (_statusMsg != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _statusMsg!,
                        style: const TextStyle(
                            color: ArthAIColors.warning, fontSize: 12.5),
                      ),
                    ],
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Sign In with Firebase'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () {
                        ref.read(arthAIProvider.notifier).signInLocalSession(
                              name: 'Local User',
                              email: 'offline@arthai.local',
                            );
                        context.go('/');
                      },
                      child: const Text('Continue Offline (Local Ledger)'),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () => context.go('/register'),
                      child: const Text('Create a new account'),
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

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String? _statusMsg;
  bool _busy = false;

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _statusMsg = null;
    });
    final err = await FirebaseSyncService.instance.registerWithEmail(
      displayName: _nameCtrl.text,
      email: _emailCtrl.text,
      password: _passCtrl.text,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (err == null) {
      ref.read(arthAIProvider.notifier).signInLocalSession(
            name: _nameCtrl.text.trim(),
            email: _emailCtrl.text.trim(),
          );
      context.go('/');
    } else {
      setState(() => _statusMsg = err);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create ArthAI Account')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Register',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(labelText: 'Full Name'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Password'),
                    ),
                    if (_statusMsg != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _statusMsg!,
                        style: const TextStyle(
                            color: ArthAIColors.warning, fontSize: 12.5),
                      ),
                    ],
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Create Account'),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () => context.go('/login'),
                      child: const Text('Already have an account? Sign In'),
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
