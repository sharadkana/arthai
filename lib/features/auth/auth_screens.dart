import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/arthai_theme.dart';
import '../../data/firebase/firebase_sync_service.dart';
import '../../data/repositories/arthai_store.dart';
import '../../shared/widgets/depth_3d.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 550), () {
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: ArthAIColors.darkScaffoldGradient,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  gradient: ArthAIColors.goldPillGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: ArthAIColors.gold.withValues(alpha: 0.40),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.trending_up_rounded,
                  color: ArthAIColors.deepNavy,
                  size: 42,
                ),
              ),
              const SizedBox(height: 20),
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                    color: Colors.white,
                  ),
                  children: [
                    TextSpan(text: 'Arth'),
                    TextSpan(
                      text: 'AI',
                      style: TextStyle(color: ArthAIColors.goldBright),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Your Personal CFO • ₹0 Local-First',
                style: TextStyle(color: Colors.white70, fontSize: 13.5),
              ),
              const SizedBox(height: 28),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: ArthAIColors.goldBright,
                ),
              ),
            ],
          ),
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
      body: ArthAIBackdrop(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Depth3DCard(
                padding: const EdgeInsets.all(24),
                borderRadius: 22,
                elevation: 1.4,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: ArthAIColors.goldPillGradient,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.trending_up_rounded,
                              color: ArthAIColors.deepNavy, size: 24),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome to ArthAI',
                                style: TextStyle(
                                    fontSize: 22, fontWeight: FontWeight.w800),
                              ),
                              Text(
                                'Your Personal CFO & Wealth Platform',
                                style: TextStyle(fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Track all personal and business finances, prevent double-counting, and get transparent AI CFO guidance — 100% ₹0 local-first.',
                      style: TextStyle(height: 1.45),
                    ),
                    const SizedBox(height: 16),
                    const ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: ArthAIColors.goldSoft,
                        child: Icon(Icons.currency_rupee_rounded,
                            color: ArthAIColors.deepNavy, size: 18),
                      ),
                      title: Text('Currency: INR (₹)',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('Integer-paise accuracy & FY Apr–Mar support'),
                    ),
                    const ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: ArthAIColors.infoSoft,
                        child: Icon(Icons.schedule_rounded,
                            color: ArthAIColors.electricBlue, size: 18),
                      ),
                      title: Text('Timezone: Asia/Kolkata (IST)',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('Exact monthly, quarterly & annual boundaries'),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _privacyConsent,
                      onChanged: (v) =>
                          setState(() => _privacyConsent = v ?? false),
                      title: const Text(
                        'I understand bank statements stay local by default and ArthAI never executes automatic payments.',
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
                            child: const Text('Cloud Sign In'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: ArthAIColors.emeraldGrowth,
                              foregroundColor: ArthAIColors.deepNavy,
                            ),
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
      body: ArthAIBackdrop(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Depth3DCard(
                padding: const EdgeInsets.all(24),
                borderRadius: 20,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Account Login',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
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
                            color: ArthAIColors.goldBright, fontSize: 12.5),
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
                              name: 'Saurabh',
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
      body: ArthAIBackdrop(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Depth3DCard(
                padding: const EdgeInsets.all(24),
                borderRadius: 20,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Register',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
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
                            color: ArthAIColors.goldBright, fontSize: 12.5),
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
