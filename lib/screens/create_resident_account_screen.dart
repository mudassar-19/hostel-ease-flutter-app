import 'package:flutter/material.dart';
import '../style.dart';
import '../services/account_service.dart';
import '../constants.dart';

class CreateResidentAccountScreen extends StatefulWidget {
  const CreateResidentAccountScreen({super.key});

  @override
  State<CreateResidentAccountScreen> createState() =>
      _CreateResidentAccountScreenState();
}

class _CreateResidentAccountScreenState
    extends State<CreateResidentAccountScreen> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cnicController = TextEditingController();
  final _guardianNameController = TextEditingController();
  final _guardianPhoneController = TextEditingController();
  final _roomController = TextEditingController();
  final _passwordController = TextEditingController();
  final _securityKeyController = TextEditingController();

  DateTime? _joinDate;
  bool _isSubmitting = false;

  final _accountService = AccountService();

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _cnicController.dispose();
    _guardianNameController.dispose();
    _guardianPhoneController.dispose();
    _roomController.dispose();
    _passwordController.dispose();
    _securityKeyController.dispose();
    super.dispose();
  }

  Future<void> _pickJoinDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
      initialDate: _joinDate ?? now,
    );
    if (picked != null) {
      setState(() {
        _joinDate = picked;
      });
    }
  }

  Future<void> _handleCreateResident() async {
    if (!_formKey.currentState!.validate()) return;

    if (_securityKeyController.text != kAdminSecurityKey) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid security key')),
      );
      return;
    }

    if (_joinDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a joining date')),
      );
      return;
    }

    final fullName = _fullNameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final cnic = _cnicController.text.trim();
    final guardianName = _guardianNameController.text.trim();
    final guardianPhone = _guardianPhoneController.text.trim();
    final roomNumber = _roomController.text.trim();
    final password = _passwordController.text.trim();

    setState(() {
      _isSubmitting = true;
    });

    try {
      await _accountService.createResidentAccount(
        fullName: fullName,
        email: email,
        phone: phone,
        cnic: cnic,
        guardianName: guardianName,
        guardianPhone: guardianPhone,
        roomNumber: roomNumber,
        joinDate: _joinDate!,
        password: password,
      );

      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Resident Account Created'),
          content: Text(
            'Account for $fullName has been created.\n\n'
                'Share email: $email and the chosen password with the resident.',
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
        SnackBar(content: Text('Failed to create resident account: $e')),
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
    final joinDateLabel = _joinDate == null
        ? 'Select joining date'
        : _joinDate!.toIso8601String().split('T').first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Resident Account'),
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
                  'Resident Details',
                  style: AppTextStyles.heading2(context),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _fullNameController,
                  decoration: AppDecorations.inputDecoration(
                    label: 'Full Name',
                    context: context,
                  ),
                  validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter full name' : null,
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _emailController,
                  decoration: AppDecorations.inputDecoration(
                    label: 'Email',
                    context: context,
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter email' : null,
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _phoneController,
                  decoration: AppDecorations.inputDecoration(
                    label: 'Phone Number',
                    context: context,
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter phone' : null,
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _cnicController,
                  decoration: AppDecorations.inputDecoration(
                    label: 'CNIC',
                    context: context,
                  ),
                  validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter CNIC' : null,
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _guardianNameController,
                  decoration: AppDecorations.inputDecoration(
                    label: 'Guardian Name',
                    context: context,
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Enter guardian name'
                      : null,
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _guardianPhoneController,
                  decoration: AppDecorations.inputDecoration(
                    label: 'Guardian Phone Number',
                    context: context,
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Enter guardian phone'
                      : null,
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _roomController,
                  decoration: AppDecorations.inputDecoration(
                    label: 'Room Number',
                    context: context,
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Enter room number'
                      : null,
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
                const SizedBox(height: 16),

                Text(
                  'Joining Date',
                  style: AppTextStyles.bodyMedium(context),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _pickJoinDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 14.0,
                    ),
                    decoration: AppDecorations.cardDecoration(context),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          joinDateLabel,
                          style: AppTextStyles.bodyMedium(context),
                        ),
                        const Icon(Icons.calendar_today, size: 18),
                      ],
                    ),
                  ),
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
                  text: 'Create Resident',
                  onPressed:
                  _isSubmitting ? () {} : _handleCreateResident,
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
