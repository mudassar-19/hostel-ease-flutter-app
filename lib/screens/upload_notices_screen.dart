import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../style.dart';

class UploadNoticesScreen extends StatefulWidget {
  const UploadNoticesScreen({super.key});

  @override
  State<UploadNoticesScreen> createState() => _UploadNoticesScreenState();
}

class _UploadNoticesScreenState extends State<UploadNoticesScreen> {
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();

  String _selectedAudience = 'All';
  bool _isPosting = false;
  bool _loadingRooms = true;

  // First item is always 'All', then actual room numbers from Firestore.
  List<String> _audiences = ['All'];

  @override
  void initState() {
    super.initState();
    _loadRooms();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadRooms() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .where('roomNumber', isNotEqualTo: null)
          .get(); // one-time read is fine here [web:159]

      final Set<String> rooms = {};
      for (final doc in snap.docs) {
        final data = doc.data();
        final room = data['roomNumber'];
        if (room is String && room.trim().isNotEmpty) {
          rooms.add(room.trim());
        }
      }

      final sortedRooms = rooms.toList()..sort();

      if (!mounted) return;
      setState(() {
        _audiences = ['All', ...sortedRooms];
        _selectedAudience = 'All';
        _loadingRooms = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingRooms = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load rooms: $e')),
      );
    }
  }

  Future<void> _postNotice() async {
    if (_titleController.text.trim().isEmpty ||
        _messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all fields'),
          backgroundColor: AppColors.primaryRed,
        ),
      );
      return;
    }

    if (_loadingRooms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please wait, loading rooms…'),
          backgroundColor: AppColors.primaryRed,
        ),
      );
      return;
    }

    setState(() {
      _isPosting = true;
    });

    try {
      final bool isAll = _selectedAudience == 'All';
      final audienceType = isAll ? 'all' : 'room';
      final room = isAll ? null : _selectedAudience; // dropdown holds roomNumber

      await FirebaseFirestore.instance.collection('notices').add({
        'title': _titleController.text.trim(),
        'message': _messageController.text.trim(),
        'audienceType': audienceType,
        'roomNumber': room,
        'createdAt': FieldValue.serverTimestamp(),
      }); // standard write pattern [web:51]

      if (!mounted) return;

      setState(() {
        _isPosting = false;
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
                const Text('Notice Posted!'),
              ],
            ),
            content: Text(
              isAll
                  ? 'Your notice has been posted to all residents successfully.'
                  : 'Your notice has been posted to room $_selectedAudience successfully.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // close dialog
                  Navigator.pop(context); // go back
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
        _isPosting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to post notice: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = _isPosting || _loadingRooms;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Notice'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Post a New Notice',
                style: AppTextStyles.heading2(context),
              ),
              const SizedBox(height: 8),
              Text(
                'Notify residents about important updates',
                style: AppTextStyles.bodyMedium(context).copyWith(
                  color: AppColors.secondaryGrey,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Notice Title',
                style: AppTextStyles.bodyMedium(context).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _titleController,
                decoration: AppDecorations.inputDecoration(
                  label: 'Enter notice title',
                  context: context,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Notice Message',
                style: AppTextStyles.bodyMedium(context).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _messageController,
                maxLines: 8,
                decoration: AppDecorations.inputDecoration(
                  label: 'Enter detailed message',
                  context: context,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Target Audience',
                style: AppTextStyles.bodyMedium(context).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              _loadingRooms
                  ? Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.grey.shade400,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Loading rooms…',
                      style: AppTextStyles.bodyMedium(context),
                    ),
                  ],
                ),
              )
                  : DropdownButtonFormField<String>(
                value: _selectedAudience,
                decoration: AppDecorations.inputDecoration(
                  label: 'Select Audience',
                  context: context,
                ),
                items: _audiences.map((audience) {
                  final label = audience == 'All'
                      ? 'All Residents'
                      : 'Room $audience';
                  return DropdownMenuItem(
                    value: audience,
                    child: Text(label),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedAudience = value!;
                  });
                },
              ),
              const SizedBox(height: 24),
              AppButtons.primaryButton(
                text: isBusy ? 'Posting...' : 'Post Notice',
                onPressed: isBusy ? () {} : _postNotice,
                context: context,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
