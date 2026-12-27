import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../state/auth_provider.dart';

const String _authImage = 'https://images.unsplash.com/photo-1514933651103-005eec06c04b?auto=format&fit=crop&w=1600&q=80';

/// Split-screen layout used by login, registration and password reset.
class _AuthLayout extends StatelessWidget {
  final String overline;
  final String title;
  final String subtitle;
  final Widget child;

  const _AuthLayout({
    required this.overline,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final width = MediaQuery.of(context).size.width;
    final wide = width >= 900;

    final panel = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(overline.toUpperCase(), style: AppType.overline(color: p.gold)),
        const SizedBox(height: 14),
        Text(title, style: AppType.serif(size: 38, color: p.textPrimary)),
        const SizedBox(height: 10),
        Text(subtitle, style: AppType.sans(size: 13.5, color: p.textMuted, height: 1.7)),
      ],
    );

    if (!wide) {
      return Scaffold(
        backgroundColor: p.background,
        body: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: 250,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppImage(_authImage),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x99000000), Color(0xE60B0B0C)],
                        ),
                      ),
                    ),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 40, 24, 10),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const BrandLogo(onDark: true, fontSize: 20),
                            const SizedBox(height: 14),
                            Text(
                              context.tr('Where Every Bite Tells a Story.'),
                              textAlign: TextAlign.center,
                              style: AppType.serif(size: 17, color: p.gold).copyWith(fontStyle: FontStyle.italic),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 32, 22, 48),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [panel, const SizedBox(height: 24), child],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: p.background,
      body: Row(
        children: [
          Expanded(
            flex: 5,
            child: SizedBox(
              height: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppImage(_authImage),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x99000000), Color(0xCC0B0B0C), Color(0xF20B0B0C)],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(48),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const BrandLogo(onDark: true, fontSize: 22),
                        const SizedBox(height: 28),
                        Text(
                          '“${context.tr('Every dish begins with a story: a farmer, a vineyard, a memory.')}”',
                          style: AppType.serif(size: 26, weight: FontWeight.w400, color: BrandColors.cream, height: 1.55),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Laurent Moreau · ${context.tr('Executive Chef')}',
                          style: AppType.sans(size: 12, color: p.gold, letterSpacing: 0.8),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 64, vertical: 56),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [panel, const SizedBox(height: 26), child],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Login
// ---------------------------------------------------------------------------

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _error;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final error = await context.read<AuthProvider>().signIn(_email.text, _password.text);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = error == null ? null : context.trRead(error);
    });
    if (error == null) {
      final auth = context.read<AuthProvider>();
      final next = GoRouterState.of(context).uri.queryParameters['next'];
      if (next != null && next.isNotEmpty) {
        context.go(next);
      } else {
        context.go(auth.isAdmin ? '/admin' : '/account');
      }
    }
  }

  void _fillDemo(String email, String password) {
    setState(() {
      _email.text = email;
      _password.text = password;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return _AuthLayout(
      overline: context.tr('Sign In'),
      title: context.tr('Welcome Back'),
      subtitle: context.tr('Sign in to manage your reservations, orders and favourite dishes.'),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_error != null) ...[ErrorBanner(_error!), const SizedBox(height: 16)],
            AppTextField(
              label: context.tr('Email'),
              controller: _email,
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                final value = (v ?? '').trim();
                if (value.isEmpty || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
                  return context.trRead('Please enter a valid email');
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: context.tr('Password'),
              controller: _password,
              icon: Icons.lock_outline_rounded,
              obscure: true,
              onFieldSubmitted: (_) => _submit(),
              validator: (v) => (v == null || v.isEmpty) ? context.trRead('Required field') : null,
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.go('/forgot-password'),
                child: Text(context.tr('Forgot Password?'), style: AppType.sans(size: 12, color: p.gold)),
              ),
            ),
            const SizedBox(height: 10),
            AppButton(
              label: context.tr('Sign In'),
              icon: Icons.login_rounded,
              expand: true,
              height: 54,
              loading: _loading,
              onPressed: _loading ? null : _submit,
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(context.tr("Don't have an account?"), style: AppType.sans(size: 12.5, color: p.textMuted)),
                TextButton(
                  onPressed: () => context.go('/register'),
                  child: Text(context.tr('Create Account'), style: AppType.sans(size: 12.5, weight: FontWeight.w600, color: p.gold)),
                ),
              ],
            ),
            const SizedBox(height: 18),
            // Demo accounts so the site can be explored immediately.
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: p.goldSoft.withValues(alpha: p.isDark ? 0.3 : 0.5),
                border: Border.all(color: p.gold.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.key_rounded, size: 14, color: p.gold),
                      const SizedBox(width: 8),
                      Text(context.tr('Demo accounts').toUpperCase(), style: AppType.overline(size: 9.5, color: p.gold)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _DemoRow(
                    label: context.tr('Customer'),
                    email: 'camille@example.com',
                    password: 'Camille123',
                    onFill: _fillDemo,
                  ),
                  const SizedBox(height: 8),
                  _DemoRow(
                    label: context.tr('Administrator'),
                    email: 'admin@maisondugout.fr',
                    password: 'Admin123',
                    onFill: _fillDemo,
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

class _DemoRow extends StatelessWidget {
  final String label;
  final String email;
  final String password;
  final void Function(String email, String password) onFill;

  const _DemoRow({required this.label, required this.email, required this.password, required this.onFill});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppType.sans(size: 11.5, weight: FontWeight.w600, color: p.textPrimary)),
              Text('$email · $password', style: AppType.sans(size: 11, color: p.textMuted)),
            ],
          ),
        ),
        TextButton(
          onPressed: () => onFill(email, password),
          child: Text(context.tr('Use'), style: AppType.sans(size: 11.5, weight: FontWeight.w600, color: p.gold)),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Register
// ---------------------------------------------------------------------------

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final error = await context.read<AuthProvider>().signUp(
          name: _name.text,
          email: _email.text,
          phone: _phone.text,
          password: _password.text,
        );
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = error == null ? null : context.trRead(error);
    });
    if (error == null) {
      showSnack(context, context.trRead('Account created. Welcome to Maison du Goût!'));
      context.go('/account');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return _AuthLayout(
      overline: context.tr('Sign Up'),
      title: context.tr('Create Account'),
      subtitle: context.tr('Join our table to book faster, track orders and save your favourite dishes.'),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_error != null) ...[ErrorBanner(_error!), const SizedBox(height: 16)],
            AppTextField(
              label: context.tr('Full Name'),
              controller: _name,
              icon: Icons.person_outline,
              validator: (v) {
                if ((v ?? '').trim().length < 2) return context.trRead('Name must be at least 2 characters');
                return null;
              },
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: context.tr('Email'),
              controller: _email,
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                final value = (v ?? '').trim();
                if (value.isEmpty || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
                  return context.trRead('Please enter a valid email');
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: context.tr('Phone Number'),
              controller: _phone,
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: (v) {
                final digits = (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                if (digits.length < 8) return context.trRead('Please enter a valid phone number');
                return null;
              },
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: context.tr('Password'),
              controller: _password,
              icon: Icons.lock_outline_rounded,
              obscure: true,
              validator: (v) {
                if ((v ?? '').length < 6) return context.trRead('Password must be at least 6 characters');
                return null;
              },
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: context.tr('Confirm Password'),
              controller: _confirm,
              icon: Icons.lock_outline_rounded,
              obscure: true,
              onFieldSubmitted: (_) => _submit(),
              validator: (v) {
                if (v != _password.text) return context.trRead('Passwords do not match');
                return null;
              },
            ),
            const SizedBox(height: 22),
            AppButton(
              label: context.tr('Create Account'),
              icon: Icons.person_add_alt_rounded,
              expand: true,
              height: 54,
              loading: _loading,
              onPressed: _loading ? null : _submit,
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(context.tr('Already have an account?'), style: AppType.sans(size: 12.5, color: p.textMuted)),
                TextButton(
                  onPressed: () => context.go('/login'),
                  child: Text(context.tr('Sign In'), style: AppType.sans(size: 12.5, weight: FontWeight.w600, color: p.gold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Forgot password
// ---------------------------------------------------------------------------

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  int _step = 0; // 0 email, 1 new password, 2 done
  String? _error;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _sendLink() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final error = await context.read<AuthProvider>().requestReset(_email.text);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = error == null ? null : context.trRead(error);
      if (error == null) _step = 1;
    });
  }

  Future<void> _reset() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final error = await context.read<AuthProvider>().resetPassword(_email.text, _password.text);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = error == null ? null : context.trRead(error);
      if (error == null) _step = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return _AuthLayout(
      overline: context.tr('Forgot Password?'),
      title: context.tr('Reset Password'),
      subtitle: context.tr(
        _step == 0
            ? 'Enter the email linked to your account and we will help you set a new password.'
            : (_step == 1 ? 'Choose a new password for your account.' : 'Your password has been updated.'),
      ),
      child: _step == 2
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.goldSoft.withValues(alpha: 0.7),
                    border: Border.all(color: p.gold),
                  ),
                  child: Icon(Icons.check_rounded, color: p.gold, size: 30),
                ),
                const SizedBox(height: 18),
                Text(context.tr('Password updated successfully.'), style: AppType.sans(size: 14, color: p.textPrimary)),
                const SizedBox(height: 22),
                AppButton(
                  label: context.tr('Sign In'),
                  icon: Icons.login_rounded,
                  expand: true,
                  height: 54,
                  onPressed: () => context.go('/login'),
                ),
              ],
            )
          : Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_error != null) ...[ErrorBanner(_error!), const SizedBox(height: 16)],
                  if (_step == 0) ...[
                    AppTextField(
                      label: context.tr('Email'),
                      controller: _email,
                      icon: Icons.mail_outline,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        final value = (v ?? '').trim();
                        if (value.isEmpty || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
                          return context.trRead('Please enter a valid email');
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 22),
                    AppButton(
                      label: context.tr('Send Reset Link'),
                      icon: Icons.send_rounded,
                      expand: true,
                      height: 54,
                      loading: _loading,
                      onPressed: _loading ? null : _sendLink,
                    ),
                  ] else ...[
                    AppTextField(
                      label: context.tr('New password'),
                      controller: _password,
                      icon: Icons.lock_outline_rounded,
                      obscure: true,
                      validator: (v) {
                        if ((v ?? '').length < 6) return context.trRead('Password must be at least 6 characters');
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      label: context.tr('Confirm Password'),
                      controller: _confirm,
                      icon: Icons.lock_outline_rounded,
                      obscure: true,
                      onFieldSubmitted: (_) => _reset(),
                      validator: (v) {
                        if (v != _password.text) return context.trRead('Passwords do not match');
                        return null;
                      },
                    ),
                    const SizedBox(height: 22),
                    AppButton(
                      label: context.tr('Set New Password'),
                      icon: Icons.check_rounded,
                      expand: true,
                      height: 54,
                      loading: _loading,
                      onPressed: _loading ? null : _reset,
                    ),
                  ],
                  const SizedBox(height: 18),
                  Center(
                    child: TextButton(
                      onPressed: () => context.go('/login'),
                      child: Text(
                        context.tr('Back to Sign In'),
                        style: AppType.sans(size: 12.5, weight: FontWeight.w600, color: p.gold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
