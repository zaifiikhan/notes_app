import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/auth_widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetEmail() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await _authService.sendPasswordReset(_emailController.text);
      if (mounted) setState(() => _emailSent = true);
    } catch (e) {
      if (mounted) showAuthError(context, AuthService.friendlyError(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AuthHeader(
                    title: 'Forgot Password',
                    subtitle:
                        'Enter your email and we will send you a password reset link',
                  ),
                  const SizedBox(height: 30),
                  if (_emailSent) ...[
                    const Icon(Icons.mark_email_read,
                        size: 64, color: Colors.green),
                    const SizedBox(height: 16),
                    Text(
                      'Password reset email sent to ${_emailController.text.trim()}. '
                      'Please check your inbox (and spam folder).',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15),
                    ),
                    const SizedBox(height: 24),
                    AuthButton(
                      label: 'Back to Login',
                      isLoading: false,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ] else ...[
                    AuthTextField(
                      controller: _emailController,
                      label: 'Email',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: validateEmail,
                    ),
                    const SizedBox(height: 24),
                    AuthButton(
                      label: 'Send Reset Email',
                      isLoading: _isLoading,
                      onPressed: _sendResetEmail,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
