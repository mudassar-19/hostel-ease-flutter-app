import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../style.dart';
import '../routes.dart';
import '../services/auth_service.dart';
import '../constants.dart';

class LoginAdminScreen extends StatefulWidget {
  const LoginAdminScreen({super.key});

  @override
  State<LoginAdminScreen> createState() => _LoginAdminScreenState();
}

class _LoginAdminScreenState extends State<LoginAdminScreen> {
  final _adminIdController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  final _authService = AuthService();

  @override
  void dispose() {
    _adminIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleAdminLogin() async {
    if (_adminIdController.text.isEmpty || _passwordController.text.isEmpty) {
      return;
    }

    final adminId = _adminIdController.text.trim();
    final email = '$adminId@admin.hostel.com';
    final password = _passwordController.text.trim();

    try {
      await _authService.login(email, password);

      final uid = FirebaseAuth.instance.currentUser!.uid;
      final userDoc =
      await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final data = userDoc.data();
      final role = data?['role'];
      final active = (data?['active'] ?? true) as bool;

      if (!mounted) return;

      if (role == 'admin' && active) {
        Navigator.pushReplacementNamed(context, AppRoutes.mainDashboardAdmin);
      } else {
        await _authService.logout();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Not an admin account or inactive.'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login failed: $e')),
      );
    }
  }

  Future<void> _loginWithSecurityKey() async {
    final keyController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Super Admin Login'),
        content: TextField(
          controller: keyController,
          decoration: const InputDecoration(labelText: 'Security Key'),
          obscureText: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final ok = keyController.text == kAdminSecurityKey;
              Navigator.pop(context, ok);
            },
            child: const Text(
              'Login',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (!mounted) return;

    if (result != true) {
      if (result == false) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid security key')),
        );
      }
      return;
    }

    // Security key is correct → sign in as the fixed super-admin account
    try {
      const superAdminEmail = 'admin@admin.hostel.com';
      // Use the real password you set for this admin user in Firebase Auth:
      const superAdminPassword = '12345678';

      await _authService.login(superAdminEmail, superAdminPassword);

      final uid = FirebaseAuth.instance.currentUser!.uid;
      final userDoc =
      await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final data = userDoc.data();
      final role = data?['role'];
      final active = (data?['active'] ?? true) as bool;

      if (!mounted) return;

      if (role == 'admin' && active) {
        Navigator.pushReplacementNamed(context, AppRoutes.mainDashboardAdmin);
      } else {
        await _authService.logout();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Super admin account is not active / admin.'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Security key login failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Login'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                'Welcome Back!',
                style: AppTextStyles.heading1(context),
              ),
              const SizedBox(height: 8),
              Text(
                'Please login to continue',
                style: AppTextStyles.bodyMedium(context).copyWith(
                  color: AppColors.secondaryGrey,
                ),
              ),
              const SizedBox(height: 40),
              TextField(
                controller: _adminIdController,
                decoration: AppDecorations.inputDecoration(
                  label: 'Admin ID',
                  context: context,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: AppDecorations.inputDecoration(
                  label: 'Password',
                  context: context,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Forgot Password'),
                        content: const Text(
                          'Password reset is not enabled in the prototype.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text(
                              'OK',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  child: Text(
                    'Forgot Password?',
                    style: AppTextStyles.bodyMedium(context).copyWith(
                      color: AppColors.primaryRed,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              AppButtons.primaryButton(
                text: 'Login',
                onPressed: _handleAdminLogin,
                context: context,
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: _loginWithSecurityKey,
                  child: Text(
                    'Login using Security Key',
                    style: AppTextStyles.bodyMedium(context).copyWith(
                      color: AppColors.primaryRed,
                      fontWeight: FontWeight.w600,
                    ),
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
