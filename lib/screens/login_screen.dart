import 'package:flutter/material.dart';
import '../widgets/modern_ui.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  void _login() async {
    setState(() => _isLoading = true);

    final email = _emailController.text;
    final password = _passwordController.text;

    // Call API
    final result = await ApiService.login(email, password);

    setState(() => _isLoading = false);

    if (result != null) {
      // Login Success
      final role = result['role'];
      final fullName = result['fullName'] ?? 'User';
      final email = result['email'] ?? '';

      // Navigate to Dashboard with Arguments
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              DashboardScreen(fullName: fullName, email: email, role: role),
        ),
      );
    } else {
      // Login Failed
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Login failed: Check your credentials')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: HSETheme.primaryGreen.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.security,
                  size: 80,
                  color: HSETheme.primaryGreen,
                ),
              ),
              const SizedBox(height: 32),

              // Title
              Text(
                'HSE System',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Safety First, Always',
                style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 48),

              // Inputs
              GlassTextField(
                hint: 'Email',
                icon: Icons.email,
                controller: _emailController,
              ),
              const SizedBox(height: 16),
              GlassTextField(
                hint: 'Password',
                icon: Icons.lock,
                isPassword: true,
                controller: _passwordController,
              ),

              const SizedBox(height: 32),

              // Button
              _isLoading
                  ? const CircularProgressIndicator(
                      color: HSETheme.primaryGreen,
                    )
                  : Column(
                      children: [
                        GradientButton(text: 'Login', onPressed: _login),
                        const SizedBox(height: 16),
                        // Microsoft Login Button
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Logging in with Microsoft will be available soon',
                                  ),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              height: 55,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.grey.withOpacity(0.3),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Simple Microsoft Icon Representation (4 squares)
                                  SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: GridView.count(
                                      crossAxisCount: 2,
                                      mainAxisSpacing: 2,
                                      crossAxisSpacing: 2,
                                      padding: EdgeInsets.zero,
                                      children: [
                                        Container(
                                          color: const Color(0xFFF25022),
                                        ), // Red
                                        Container(
                                          color: const Color(0xFF7FBA00),
                                        ), // Green
                                        Container(
                                          color: const Color(0xFF00A4EF),
                                        ), // Blue
                                        Container(
                                          color: const Color(0xFFFFB900),
                                        ), // Yellow
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Flexible(
                                    child: Text(
                                      'Login with Microsoft',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/register');
                    },
                    child: const Text(
                      'Create New Account',
                      style: TextStyle(color: HSETheme.primaryGreen),
                    ),
                  ),
                  Text(
                    '|',
                    style: TextStyle(color: Theme.of(context).disabledColor),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'Forgot Password?',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
