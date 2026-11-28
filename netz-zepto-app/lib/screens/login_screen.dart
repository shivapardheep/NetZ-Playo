import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme/nz_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth});
  final AuthService auth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _forgotMode = false;

  AuthService get auth => widget.auth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NZ.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: NZ.base, vertical: NZ.x2l),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: _forgotMode
                  ? _ForgotForm(
                      auth: auth,
                      onBack: () => setState(() {
                        _forgotMode = false;
                        auth.logout(); // clears error
                      }),
                    )
                  : _SignInForm(
                      auth: auth,
                      onForgot: () => setState(() {
                        _forgotMode = true;
                        auth.logout(); // clears error
                      }),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Sign-in form ──────────────────────────────────────────────────────────────

class _SignInForm extends StatefulWidget {
  const _SignInForm({required this.auth, required this.onForgot});
  final AuthService auth;
  final VoidCallback onForgot;

  @override
  State<_SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<_SignInForm> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  AuthService get auth => widget.auth;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    await auth.login(_email.text.trim(), _password.text);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Wordmark(),
        const SizedBox(height: NZ.x2l),
        const _Headline(text: 'Welcome back'),
        const SizedBox(height: NZ.xl),
        Form(
          key: _form,
          child: Column(
            children: [
              _Field(
                controller: _email,
                label: 'Email address',
                icon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                validator: (v) =>
                    v != null && RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v)
                        ? null
                        : 'Enter a valid email.',
              ),
              const SizedBox(height: NZ.md),
              _Field(
                controller: _password,
                label: 'Password',
                icon: Icons.lock_outline_rounded,
                obscureText: _obscure,
                suffixIcon: IconButton(
                  tooltip: 'Show or hide password',
                  icon: Icon(
                    _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    size: 20,
                    color: NZ.sub,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
                validator: (v) => (v?.length ?? 0) < 1 ? 'Enter your password.' : null,
                onFieldSubmitted: (_) => auth.loading ? null : _submit(),
              ),
            ],
          ),
        ),
        if (auth.error != null) ...[
          const SizedBox(height: NZ.md),
          _ErrorBanner(message: auth.error!),
        ],
        const SizedBox(height: NZ.xl),
        _PrimaryButton(
          label: 'Sign in',
          loading: auth.loading,
          onTap: auth.loading ? null : _submit,
        ),
        const SizedBox(height: NZ.base),
        GestureDetector(
          onTap: auth.loading ? null : widget.onForgot,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: NZ.sm),
            child: Text(
              'Forgot password?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: auth.loading ? NZ.sub : NZ.blue,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Forgot-password form ──────────────────────────────────────────────────────

class _ForgotForm extends StatefulWidget {
  const _ForgotForm({required this.auth, required this.onBack});
  final AuthService auth;
  final VoidCallback onBack;

  @override
  State<_ForgotForm> createState() => _ForgotFormState();
}

class _ForgotFormState extends State<_ForgotForm> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _sent = false;

  AuthService get auth => widget.auth;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final ok = await auth.forgotPassword(_email.text.trim());
    if (mounted && ok) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_sent) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Wordmark(),
          const SizedBox(height: NZ.x2l),
          Container(
            padding: const EdgeInsets.all(NZ.base),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: NZ.card,
              border: Border.all(color: const Color(0xFF86EFAC)),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle_outline_rounded,
                    color: Color(0xFF16A34A), size: 22),
                const SizedBox(width: NZ.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Check your email',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF15803D),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'If ${_email.text.trim()} is registered, a reset link is on its way.',
                        style: const TextStyle(
                            fontSize: 13, color: Color(0xFF16A34A)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: NZ.xl),
          _PrimaryButton(
            label: 'Back to sign in',
            loading: false,
            onTap: widget.onBack,
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Wordmark(),
        const SizedBox(height: NZ.x2l),
        const _Headline(text: 'Reset your password'),
        const SizedBox(height: 8),
        const Text(
          "We'll email you a link to create a new password.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: NZ.sub, height: 1.5),
        ),
        const SizedBox(height: NZ.xl),
        Form(
          key: _form,
          child: _Field(
            controller: _email,
            label: 'Email address',
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            validator: (v) =>
                v != null && RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v)
                    ? null
                    : 'Enter a valid email.',
            onFieldSubmitted: (_) => auth.loading ? null : _submit(),
          ),
        ),
        if (auth.error != null) ...[
          const SizedBox(height: NZ.md),
          _ErrorBanner(message: auth.error!),
        ],
        const SizedBox(height: NZ.xl),
        _PrimaryButton(
          label: 'Send reset link',
          loading: auth.loading,
          onTap: auth.loading ? null : _submit,
        ),
        const SizedBox(height: NZ.base),
        GestureDetector(
          onTap: auth.loading ? null : widget.onBack,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: NZ.sm),
            child: Text(
              'Back to sign in',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: auth.loading ? NZ.sub : NZ.blue,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Shared widgets ────────────────────────────────────────────────────────────

class _Wordmark extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: NZ.blue,
            borderRadius: NZ.cardSm,
          ),
          child: const Center(
            child: Text(
              'Z',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'Net Z',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: NZ.text,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: NZ.text,
        height: 1.2,
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.validator,
    this.onFieldSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final void Function(String)? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      onFieldSubmitted: onFieldSubmitted,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20, color: NZ.sub),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: NZ.surface,
        border: OutlineInputBorder(
          borderRadius: NZ.input,
          borderSide: const BorderSide(color: NZ.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: NZ.input,
          borderSide: const BorderSide(color: NZ.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: NZ.input,
          borderSide: const BorderSide(color: NZ.blue, width: 1.5),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: NZ.md, vertical: NZ.sm + 2),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: NZ.cardSm,
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, size: 18, color: NZ.danger),
          const SizedBox(width: NZ.sm),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 13, color: NZ.danger),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.loading, this.onTap});
  final String label;
  final bool loading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 52,
        decoration: BoxDecoration(
          color: onTap == null ? NZ.blue.withValues(alpha: 0.5) : NZ.blue,
          borderRadius: NZ.button,
        ),
        child: Center(
          child: loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }
}
