import 'package:flutter/material.dart';
import '../widgets/modern_ui.dart';
import '../services/api_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRole = 'Employee';
  bool _isLoading = false;

  final List<String> _roles = [
    'Employee',
    'Inspector',
    'Supervisor',
    'Recipient',
  ];

  void _register() async {
    setState(() => _isLoading = true);

    final result = await ApiService.register(
      _nameController.text,
      _emailController.text,
      _passwordController.text,
      role: _selectedRole,
    );

    setState(() => _isLoading = false);

    if (result['success'] == true) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account created successfully!')),
        );
        Navigator.pop(context); // Return to Login
      }
    } else {
      if (mounted) {
        String msg = 'Failed to create account. Try again.';
        // Handle explicit "Email already exists"
        if (result['message'].toString().contains('Email already exists')) {
          msg = 'Email already exists';
        } else {
          // Show whatever error the server returned (useful for debugging)
          // or keep it generic if preferred. Let's add the server message for clarity.
          // Clean it up a bit if it's too long? usually it's short.
          // msg = 'فشل: ${result['message']}';
          // For user friendliness:
          if (result['message'].toString().isNotEmpty) {
            msg = 'Error: ${result['message']}';
            if (result['message'].toString().contains('Email already exists')) {
              msg = 'Email already exists';
            }
          }
        }

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(msg)));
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
              // Header
              const Icon(
                Icons.person_add_outlined,
                size: 64,
                color: Colors.white,
              ),
              const SizedBox(height: 16),
              const Text(
                'Create New Account',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 48),

              // Inputs
              GlassTextField(
                hint: 'Full Name',
                icon: Icons.person,
                controller: _nameController,
              ),
              const SizedBox(height: 16),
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
              const SizedBox(height: 16),

              // Role Dropdown (Glassy Style)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    dropdownColor: const Color(
                      0xFF2A2D3E,
                    ), // Dark background for menu
                    value: _selectedRole,
                    isExpanded: true,
                    icon: const Icon(
                      Icons.arrow_drop_down,
                      color: Colors.white,
                    ),
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    items: _roles.map((String role) {
                      return DropdownMenuItem<String>(
                        value: role,
                        child: Text(
                          role == 'Employee'
                              ? 'Employee'
                              : role == 'Inspector'
                              ? 'Inspector'
                              : role == 'Supervisor'
                              ? 'Supervisor'
                              : role == 'Recipient'
                              ? 'Recipient'
                              : 'Employee',
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedRole = newValue!;
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Button
              _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : GradientButton(text: 'Register', onPressed: _register),

              const SizedBox(height: 24),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Already have an account? Login',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
