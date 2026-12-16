import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../providers/app_provider.dart';
import '../widgets/brand_logo.dart';
import 'user_shell.dart';
import 'admin_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      final p = context.read<AppProvider>();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              p.hasOnboarded ? const AuthScreen() : const OnboardingScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: AppTheme.primary,
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.work_rounded, size: 72, color: Colors.white),
          SizedBox(height: 18),
          Text(
            'ShaqoHel',
            style: TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Find work. Build your future.',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    ),
  );
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int page = 0;
  final pages = const [
    (
      'Discover opportunities',
      'Explore roles matched to your skills and ambition.',
      Icons.explore_rounded,
    ),
    (
      'Apply with confidence',
      'Create applications and track every update in one place.',
      Icons.description_rounded,
    ),
    (
      'Grow your career',
      'Connect with trusted companies and take the next step.',
      Icons.rocket_launch_rounded,
    ),
  ];
  @override
  Widget build(BuildContext context) {
    final item = pages[page];
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: const BrandLogo(size: 38),
              ),
              const Spacer(),
              Container(
                width: 230,
                height: 230,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: .08),
                  shape: BoxShape.circle,
                ),
                child: Icon(item.$3, size: 100, color: AppTheme.primary),
              ),
              const SizedBox(height: 40),
              Text(
                item.$1,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Text(
                item.$2,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, height: 1.5),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  pages.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: page == i ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: page == i
                          ? AppTheme.primary
                          : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  onPressed: () {
                    if (page < pages.length - 1)
                      setState(() => page++);
                    else {
                      context.read<AppProvider>().completeOnboarding();
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const AuthScreen()),
                      );
                    }
                  },
                  child: Text(
                    page == pages.length - 1 ? 'Get Started' : 'Continue',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool register = false, forgot = false, obscure = true, admin = false;
  final email = TextEditingController(),
      password = TextEditingController(),
      name = TextEditingController();
  String? error;
  void submit() {
    if (!email.text.contains('@')) {
      setState(() => error = 'Enter a valid email address');
      return;
    }
    if (password.text.length < 6) {
      setState(() => error = 'Password must be at least 6 characters');
      return;
    }
    context.read<AppProvider>().login(
      email: email.text,
      role: admin ? 'admin' : 'user',
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => admin ? const AdminShell() : const UserShell(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      const BrandLogo(),
      const SizedBox(height: 42),
      Text(
        forgot
            ? 'Reset password'
            : register
            ? 'Create account'
            : 'Welcome back',
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 8),
      Text(
        forgot
            ? 'We’ll send a secure reset link to your email.'
            : 'Sign in to continue your career journey.',
        style: const TextStyle(color: Colors.grey),
      ),
      const SizedBox(height: 28),
    ];
    if (register)
      children.addAll([
        _field(name, 'Full name', Icons.person_outline),
        const SizedBox(height: 14),
      ]);
    children.addAll([
      _field(email, 'Email address', Icons.mail_outline),
      const SizedBox(height: 14),
    ]);
    if (!forgot) {
      children.addAll([
        TextField(
          controller: password,
          obscureText: obscure,
          decoration: InputDecoration(
            labelText: 'Password',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              onPressed: () => setState(() => obscure = !obscure),
              icon: Icon(
                obscure
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
            ),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              error!,
              style: const TextStyle(color: AppTheme.expired),
            ),
          ),
      ]);
    }
    if (!forgot && !register)
      children.add(
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => setState(() => forgot = true),
            child: const Text('Forgot password?'),
          ),
        ),
      );
    if (!forgot)
      children.add(
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: admin,
          onChanged: (v) => setState(() => admin = v ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text('Sign in as administrator'),
          subtitle: const Text('Demo role switch'),
          dense: true,
        ),
      );
    children.addAll([
      const SizedBox(height: 10),
      SizedBox(
        width: double.infinity,
        height: 54,
        child: FilledButton(
          onPressed: forgot
              ? () {
                  setState(() {
                    forgot = false;
                    error = 'Password reset instructions sent.';
                  });
                }
              : submit,
          child: Text(
            forgot
                ? 'Send reset link'
                : register
                ? 'Create account'
                : 'Login',
          ),
        ),
      ),
      const SizedBox(height: 16),
      TextButton(
        onPressed: () {
          if (forgot)
            setState(() => forgot = false);
          else
            setState(() => register = !register);
        },
        child: Center(
          child: Text(
            forgot
                ? 'Back to login'
                : register
                ? 'Already have an account? Login'
                : 'New to ShaqoHel? Create account',
          ),
        ),
      ),
    ]);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, IconData icon) =>
      TextField(
        controller: c,
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      );
}
