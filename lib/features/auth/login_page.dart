import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:veneers_app/core/widgets/gradient_button.dart';
import 'package:veneers_app/features/auth/session_controller.dart';

enum _AuthMode { signIn, signUp }

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  _AuthMode _mode = _AuthMode.signIn;
  String? _formError;
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.w800,
      color: const Color(0xFF10213D),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;
            final minHeight =
                (constraints.maxHeight - bottomInset).clamp(0.0, double.infinity);
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(24, 32, 24, 24 + bottomInset),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 520,
                    minHeight: minHeight,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '1-800-VENEERS',
                        style: theme.textTheme.titleMedium?.copyWith(
                          letterSpacing: 4,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _mode == _AuthMode.signIn
                            ? 'Welcome back'
                            : 'Create your account',
                        style: titleStyle,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Use your email to access veneers concierge, consultations, and doctor workspace.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF4B5F80),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 28),
                      _AuthCard(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              _ModeToggle(
                                mode: _mode,
                                onChanged: (value) {
                                  setState(() {
                                    _mode = value;
                                    _formError = null;
                                  });
                                },
                              ),
                              const SizedBox(height: 20),
                              if (_mode == _AuthMode.signUp) ...[
                                _LabeledField(
                                  label: 'Full Name',
                                  child: TextFormField(
                                    controller: _nameController,
                                    autofillHints: const [AutofillHints.name],
                                    textInputAction: TextInputAction.next,
                                    validator: (value) {
                                      if (value == null || value.trim().isEmpty) {
                                        return 'Please enter your name';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],
                              _LabeledField(
                                label: 'Email Address',
                                child: TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.email],
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Email is required';
                                    }
                                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+')
                                        .hasMatch(value.trim())) {
                                      return 'Enter a valid email';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(height: 16),
                              _LabeledField(
                                label: 'Password',
                                child: TextFormField(
                                  controller: _passwordController,
                                  obscureText: _obscure,
                                  textInputAction: TextInputAction.done,
                                  autofillHints: const [AutofillHints.password],
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Password is required';
                                    }
                                    if (value.length < 6) {
                                      return 'Password must be at least 6 characters';
                                    }
                                    return null;
                                  },
                                  onFieldSubmitted: (_) => _handleSubmit(session),
                                  decoration: InputDecoration(
                                    suffixIcon: IconButton(
                                      icon: Icon(_obscure
                                          ? Icons.visibility
                                          : Icons.visibility_off),
                                      onPressed: () =>
                                          setState(() => _obscure = !_obscure),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              if (_formError != null || session.lastError != null)
                                _ErrorBanner(
                                    message: _formError ?? session.lastError!),
                              const SizedBox(height: 12),
                              AppGradientButton(
                                label: _mode == _AuthMode.signIn
                                    ? 'Sign In'
                                    : 'Create Account',
                                onPressed: session.isProcessing
                                    ? null
                                    : () => _handleSubmit(session),
                                isLoading: session.isProcessing,
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: session.isProcessing
                                    ? null
                                    : () {
                                        setState(() {
                                          _mode = _mode == _AuthMode.signIn
                                              ? _AuthMode.signUp
                                              : _AuthMode.signIn;
                                          _formError = null;
                                        });
                                      },
                                child: Text(
                                  _mode == _AuthMode.signIn
                                      ? 'Need an account? Sign up'
                                      : 'Have an account? Sign in',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _handleSubmit(SessionController session) async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    setState(() => _formError = null);

    try {
      if (_mode == _AuthMode.signIn) {
        await session.signInWithEmail(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      } else {
        await session.signUpWithEmail(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          displayName: _nameController.text.trim(),
        );
      }
      if (!mounted) return;
      final user = session.user;
      if (user == null) return;
      if (user.role == UserRole.doctor) {
        context.go('/doctor');
      } else if (user.role == UserRole.admin) {
        context.go('/admin');
      } else {
        context.go('/home');
      }
    } on AuthException catch (error) {
      setState(() => _formError = error.message);
    } catch (error) {
      setState(() => _formError = session.lastError ?? error.toString());
    }
  }
}

class _AuthCard extends StatelessWidget {
  const _AuthCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 30,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        child: child,
      ),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.mode, required this.onChanged});

  final _AuthMode mode;
  final ValueChanged<_AuthMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final isSignIn = mode == _AuthMode.signIn;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xFFF0F3FA),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          _ToggleChip(
            label: 'Sign In',
            isActive: isSignIn,
            onTap: () => onChanged(_AuthMode.signIn),
          ),
          const SizedBox(width: 6),
          _ToggleChip(
            label: 'Sign Up',
            isActive: !isSignIn,
            onTap: () => onChanged(_AuthMode.signUp),
          ),
        ],
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: isActive ? Colors.white : Colors.transparent,
            boxShadow: isActive
                ? const [
                    BoxShadow(
                      color: Color(0x15000000),
                      blurRadius: 12,
                      offset: Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: isActive ? const Color(0xFF123B70) : const Color(0xFF7A88A0),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.child,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF10213D),
          ),
        ),
        const SizedBox(height: 8),
        Theme(
          data: Theme.of(context).copyWith(
            inputDecorationTheme: Theme.of(context).inputDecorationTheme.copyWith(
                  filled: true,
                  fillColor: const Color(0xFFF8FBFF),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFFE0E6F3)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFFE0E6F3)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFF5C8EF2), width: 1.4),
                  ),
                ),
          ),
          child: child,
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE8E8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFB3B3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFCC3D3D)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFFCC3D3D),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
