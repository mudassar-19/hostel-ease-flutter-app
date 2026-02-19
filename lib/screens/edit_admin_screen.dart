import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../style.dart';

class EditAdminScreen extends StatefulWidget {
  final String adminUserId; // Firestore doc id (same as auth uid)

  const EditAdminScreen({
    super.key,
    required this.adminUserId,
  });

  @override
  State<EditAdminScreen> createState() => _EditAdminScreenState();
}

class _EditAdminScreenState extends State<EditAdminScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _adminIdController = TextEditingController();
  bool _active = true;
  String _email = '';
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadAdmin();
  }

  Future<void> _loadAdmin() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.adminUserId)
          .get();

      final data = doc.data();
      if (data == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Admin not found')),
        );
        Navigator.pop(context);
        return;
      }

      _nameController.text = data['name'] ?? '';
      _adminIdController.text = data['adminId'] ?? '';
      _email = data['email'] ?? '';
      _active = (data['active'] ?? true) as bool;

      setState(() {
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load admin: $e')),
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
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.adminUserId)
          .update({
        'name': _nameController.text.trim(),
        'adminId': _adminIdController.text.trim(),
        'active': _active,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Admin updated')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update admin: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  Future<void> _confirmDelete() async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Deactivate Admin'),
        content: const Text(
            'Are you sure you want to deactivate this admin account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(widget.adminUserId)
                    .update({'active': false});
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Admin deactivated')),
                );
                Navigator.pop(context);
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed: $e')),
                );
              }
            },
            child: const Text(
              'Deactivate',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _adminIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Edit Admin'),
        ),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Admin'),
        actions: [
          IconButton(
            tooltip: 'Deactivate admin',
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: _confirmDelete,
          ),
        ],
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
                  enabled: false,
                  initialValue: _email,
                  decoration: AppDecorations.inputDecoration(
                    label: 'Email (login)',
                    context: context,
                  ),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Active',
                    style: AppTextStyles.bodyMedium(context),
                  ),
                  value: _active,
                  onChanged: (v) {
                    setState(() => _active = v);
                  },
                ),
                const SizedBox(height: 24),
                AppButtons.primaryButton(
                  text: 'Save Changes',
                  onPressed: _saving ? () {} : _saveChanges,
                  context: context,
                  isLoading: _saving,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
