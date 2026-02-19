import 'package:flutter/material.dart';
import '../style.dart';
import '../services/account_service.dart';
import '../constants.dart';

class CreateAdminAccountScreen extends StatefulWidget {
  const CreateAdminAccountScreen({super.key});

  @override
  State<CreateAdminAccountScreen> createState() =>
      _CreateAdminAccountScreenState();
}

class _CreateAdminAccountScreenState extends State<CreateAdminAccountScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _adminIdController = TextEditingController();
  final _passwordController = TextEditingController();
  final _securityKeyController = TextEditingController();

  bool _isSubmitting = false;
  final _accountService = AccountService();

  @override
  void dispose() {
    _nameController.dispose();
    _adminIdController.dispose();
    _passwordController.dispose();
    _securityKeyController.dispose();
    super.dispose();
  }

  Future<void> _handleCreateAdmin() async {
    if (!_formKey.currentState!.validate()) return;

    if (_securityKeyController.text != kAdminSecurityKey) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid security key')),
      );
      return;
    }

    final name = _nameController.text.trim();
    final adminId = _adminIdController.text.trim();
    final password = _passwordController.text.trim();

    setState(() {
      _isSubmitting = true;
    });

    try {
      await _accountService.createAdminAccount(
        adminName: name,
        adminId: adminId,
        password: password,
      );

      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Admin Account Created'),
          content: Text(
            'Admin account for $name has been created.\n\n'
                'Share Admin ID: $adminId and the chosen password with the admin.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'OK',
                style: TextStyle(color: AppColors.primaryRed),
              ),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create admin account: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Admin Account'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Admin Details',
                  style: AppTextStyles.heading2(context),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  decoration: AppDecorations.inputDecoration(
                    label: 'Admin Name',
                    context: context,
                  ),
                  validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter name' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _adminIdController,
                  decoration: AppDecorations.inputDecoration(
                    label: 'Admin ID',
                    context: context,
                  ),
                  validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter Admin ID' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordController,
                  decoration: AppDecorations.inputDecoration(
                    label: 'Password',
                    context: context,
                  ),
                  obscureText: true,
                  validator: (v) =>
                  v == null || v.length < 6 ? 'Min 6 characters' : null,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _securityKeyController,
                  decoration: AppDecorations.inputDecoration(
                    label: 'Security Key',
                    context: context,
                  ),
                  obscureText: true,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Enter security key'
                      : null,
                ),
                const SizedBox(height: 24),
                AppButtons.primaryButton(
                  text: 'Create Admin',
                  onPressed: _isSubmitting ? () {} : _handleCreateAdmin,
                  context: context,
                  isLoading: _isSubmitting,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
