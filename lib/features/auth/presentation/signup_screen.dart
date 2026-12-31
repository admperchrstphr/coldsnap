import 'package:flutter/material.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/auth_repository.dart';
import 'auth_form_parts.dart';

/// Create an account with email and password. Firebase signs the new user in,
/// so this screen closes and [AuthGate] shows the app.
class SignupScreen extends StatefulWidget {
  /// Only passed in by tests.
  final AuthRepository? repository;

  const SignupScreen({super.key, this.repository});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  late final AuthRepository _repository = widget.repository ?? AuthRepository();

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (_isLoading || !_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      await _repository.signUpWithEmail(
        _emailController.text,
        _passwordController.text,
      );
      if (mounted) Navigator.pop(context);
    } on AuthException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String? _validateConfirmation(String? value) {
    if (value == null || value.isEmpty) return 'Please repeat the password';
    if (value != _passwordController.text) return 'Passwords do not match';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: AutofillGroup(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AuthHeader(
                    title: 'Create account',
                    message: 'Set up ColdSnap for your shop.',
                  ),
                  const SizedBox(height: 32),
                  if (_errorMessage != null) AuthErrorBanner(_errorMessage!),
                  EmailField(controller: _emailController),
                  const SizedBox(height: 16),
                  PasswordField(
                    controller: _passwordController,
                    validator: AuthValidators.password,
                    textInputAction: TextInputAction.next,
                    isNewPassword: true,
                  ),
                  const SizedBox(height: 16),
                  PasswordField(
                    controller: _confirmController,
                    label: 'Repeat password',
                    validator: _validateConfirmation,
                    onSubmitted: _signUp,
                    isNewPassword: true,
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Create Account',
                    isLoading: _isLoading,
                    onPressed: _signUp,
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
