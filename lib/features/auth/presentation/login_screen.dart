import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/status_tone.dart';
import '../../../core/widgets/app_message.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/auth_repository.dart';
import 'auth_form_parts.dart';
import 'signup_screen.dart';

/// Sign in with email and password. [AuthGate] shows the app on success.
class LoginScreen extends StatefulWidget {
  /// Only passed in by tests.
  final AuthRepository? repository;

  const LoginScreen({super.key, this.repository});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final AuthRepository _repository = widget.repository ?? AuthRepository();

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_isLoading || !_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      await _repository.signInWithEmail(
        _emailController.text,
        _passwordController.text,
      );
    } on AuthException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resetPassword() async {
    final emailError = AuthValidators.email(_emailController.text);
    if (emailError != null) {
      setState(
        () => _errorMessage =
            'Enter your email above first, then tap Forgot password.',
      );
      return;
    }
    setState(() => _errorMessage = null);
    try {
      await _repository.sendPasswordReset(_emailController.text);
      if (!mounted) return;
      showAppMessage(
        context,
        'If that email has an account, a reset link is on its way.',
        tone: StatusTone.success,
      );
    } on AuthException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message);
    }
  }

  void _openSignUp() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const SignupScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
          child: AutofillGroup(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AuthHeader(
                    title: 'ColdSnap',
                    message: 'Welcome back! Sign in to your shop.',
                  ),
                  const SizedBox(height: 40),
                  if (_errorMessage != null) AuthErrorBanner(_errorMessage!),
                  EmailField(controller: _emailController),
                  const SizedBox(height: 16),
                  PasswordField(
                    controller: _passwordController,
                    validator: AuthValidators.password,
                    onSubmitted: _signIn,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _isLoading ? null : _resetPassword,
                      child: const Text('Forgot password?'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  PrimaryButton(
                    label: 'Sign In',
                    isLoading: _isLoading,
                    onPressed: _signIn,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'New here?',
                        style: AppTextStyles.body.muted(context),
                      ),
                      TextButton(
                        onPressed: _isLoading ? null : _openSignUp,
                        child: const Text('Create an account'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
