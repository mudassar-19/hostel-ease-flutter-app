import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../style.dart';

class FileComplaintScreen extends StatefulWidget {
  const FileComplaintScreen({super.key});

  @override
  State<FileComplaintScreen> createState() => _FileComplaintScreenState();
}

class _FileComplaintScreenState extends State<FileComplaintScreen> {
  final _descriptionController = TextEditingController();
  String _selectedCategory = 'Mess';
  bool _submitAnonymously = false;
  bool _isSubmitting = false;

  final List<String> _categories = ['Mess', 'Room', 'Wi-Fi', 'Other'];

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitComplaint() async {
    if (_descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please describe your issue'),
          backgroundColor: AppColors.primaryRed,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      final db = FirebaseFirestore.instance;

      String? residentName;
      String? roomNumber;
      String? residentId;

      if (!_submitAnonymously && user != null) {
        residentId = user.uid;
        final userDoc =
        await db.collection('users').doc(user.uid).get();
        final data = userDoc.data();
        residentName = (data?['name'] ?? data?['fullName']) as String?;
        roomNumber = data?['roomNumber'] as String?;
      }

      await db.collection('complaints').add({
        'residentId': residentId,
        'residentName':
        _submitAnonymously ? null : (residentName ?? 'Resident'),
        'roomNumber': _submitAnonymously ? null : roomNumber,
        'category': _selectedCategory,
        'description': _descriptionController.text.trim(),
        'status': 'new',
        'anonymous': _submitAnonymously,
        'createdAt': FieldValue.serverTimestamp(),
        'verified': false,
      });

      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
      });

      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: AppColors.successGreen.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: AppColors.successGreen,
                  ),
                ),
                const SizedBox(width: 12),
                const Text('Success!'),
              ],
            ),
            content: const Text(
              'Your complaint has been submitted successfully. The admin will review it shortly.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text(
                  'OK',
                  style: TextStyle(color: AppColors.primaryRed),
                ),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit complaint: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('File a Complaint'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'We\'re here to help',
                style: AppTextStyles.heading2(context),
              ),
              const SizedBox(height: 8),
              Text(
                'Please provide details about your issue',
                style: AppTextStyles.bodyMedium(context).copyWith(
                  color: AppColors.secondaryGrey,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Category',
                style: AppTextStyles.bodyMedium(context).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: AppDecorations.inputDecoration(
                  label: 'Select Category',
                  context: context,
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value!;
                  });
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Description',
                style: AppTextStyles.bodyMedium(context).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _descriptionController,
                maxLines: 6,
                decoration: AppDecorations.inputDecoration(
                  label: 'Describe your issue in detail',
                  context: context,
                ),
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                value: _submitAnonymously,
                onChanged: (value) {
                  setState(() {
                    _submitAnonymously = value!;
                  });
                },
                title: Text(
                  'Submit Anonymously',
                  style: AppTextStyles.bodyMedium(context),
                ),
                subtitle: Text(
                  'Your identity will be hidden',
                  style: AppTextStyles.bodySmall(context),
                ),
                activeColor: AppColors.primaryRed,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 32),
              AppButtons.primaryButton(
                text:
                _isSubmitting ? 'Submitting...' : 'Submit Complaint',
                onPressed: () {
                  if (_isSubmitting) return;
                  _submitComplaint();
                },
                context: context,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
