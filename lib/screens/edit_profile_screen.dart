import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../style.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _roomController = TextEditingController();
  final _cnicController = TextEditingController();
  final _guardianNameController = TextEditingController();
  final _guardianPhoneController = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  bool _hasChanges = false;

  Map<String, dynamic> _originalData = {};

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
    _attachListeners();
  }

  void _attachListeners() {
    void markChanged() {
      if (!_hasChanges) {
        setState(() {
          _hasChanges = true;
        });
      }
    }

    _nameController.addListener(markChanged);
    _phoneController.addListener(markChanged);
    _roomController.addListener(markChanged);
    _cnicController.addListener(markChanged);
    _guardianNameController.addListener(markChanged);
    _guardianPhoneController.addListener(markChanged);
  }

  Future<void> _loadCurrentUser() async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      final data = doc.data();
      if (data == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User profile not found')),
        );
        Navigator.pop(context);
        return;
      }

      _originalData = data;

      _nameController.text = data['name'] ?? '';
      _phoneController.text = data['phone'] ?? '';
      _roomController.text = data['roomNumber'] ?? '';
      _cnicController.text = data['cnic'] ?? '';
      _guardianNameController.text = data['guardianName'] ?? '';
      _guardianPhoneController.text = data['guardianPhone'] ?? '';

      setState(() {
        _loading = false;
        _hasChanges = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load profile: $e')),
      );
      Navigator.pop(context);
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
    });

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'roomNumber': _roomController.text.trim(),
        'cnic': _cnicController.text.trim(),
        'guardianName': _guardianNameController.text.trim(),
        'guardianPhone': _guardianPhoneController.text.trim(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update profile: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _roomController.dispose();
    _cnicController.dispose();
    _guardianNameController.dispose();
    _guardianPhoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text('Edit Profile')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: AppDecorations.inputDecoration(
                  label: 'Full Name',
                  context: context,
                ),
                validator: (v) =>
                v == null || v.trim().isEmpty ? 'Enter name' : null,
              ),
              const SizedBox(height: 18),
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
              const SizedBox(height: 18),
              TextFormField(
                controller: _roomController,
                decoration: AppDecorations.inputDecoration(
                  label: 'Room Number',
                  context: context,
                ),
                validator: (v) =>
                v == null || v.trim().isEmpty ? 'Enter room number' : null,
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _cnicController,
                decoration: AppDecorations.inputDecoration(
                  label: 'CNIC',
                  context: context,
                ),
                validator: (v) =>
                v == null || v.trim().isEmpty ? 'Enter CNIC' : null,
              ),
              const SizedBox(height: 18),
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
              const SizedBox(height: 18),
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
              const SizedBox(height: 30),
              AppButtons.primaryButton(
                text: 'Save Changes',
                onPressed: (!_hasChanges || _saving) ? () {} : _saveChanges,
                context: context,
                isLoading: _saving,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
