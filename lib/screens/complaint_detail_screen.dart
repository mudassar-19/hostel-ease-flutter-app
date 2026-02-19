import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../style.dart';

class ComplaintDetailScreen extends StatefulWidget {
  const ComplaintDetailScreen({super.key});

  @override
  State<ComplaintDetailScreen> createState() => _ComplaintDetailScreenState();
}

class _ComplaintDetailScreenState extends State<ComplaintDetailScreen> {
  late String _complaintId;
  late String _category;
  late String _issue;
  late String _submittedBy;
  late String _createdDate;
  String _status = 'new';
  bool _isUpdating = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>? ??
            {
              'id': null,
              'category': 'Mess',
              'date': 'Oct 29',
              'issue': 'Food quality',
              'status': 'new',
              'submittedBy': 'Resident',
            };

    _complaintId = args['id'] as String? ?? '';
    _category = args['category'] as String? ?? 'Complaint';
    _issue = args['issue'] as String? ?? '';
    _submittedBy = args['submittedBy'] as String? ?? 'Resident';
    _createdDate = args['date'] as String? ?? '';
    _status = args['status'] as String? ?? 'new';
  }

  Color _getStatusColor(String s) {
    switch (s) {
      case 'resolved':
        return AppColors.successGreen;
      case 'in_progress':
        return AppColors.warningYellow;
      case 'new':
      default:
        return AppColors.primaryRed;
    }
  }

  Future<void> _updateStatus(String newStatus) async {
    if (_complaintId.isEmpty) {
      setState(() {
        _status = newStatus;
      });
      return;
    }

    setState(() {
      _isUpdating = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('complaints')
          .doc(_complaintId)
          .update({
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      setState(() {
        _status = newStatus;
        _isUpdating = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status updated to $newStatus')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isUpdating = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update status: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusLabel = _status == 'in_progress'
        ? 'In Progress'
        : _status[0].toUpperCase() + _status.substring(1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Complaint Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_category, style: AppTextStyles.heading2(context)),
            if (_createdDate.isNotEmpty)
              Text(
                _createdDate,
                style: AppTextStyles.bodySmall(context),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(_status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    statusLabel,
                    style: AppTextStyles.bodySmall(context).copyWith(
                      color: _getStatusColor(_status),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppDecorations.cardDecoration(context),
              child: Text(
                _issue,
                style: AppTextStyles.bodyMedium(context),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'By: $_submittedBy',
              style: AppTextStyles.bodySmall(context),
            ),
            const SizedBox(height: 30),
            if (_status != 'resolved') ...[
              AppButtons.primaryButton(
                text: _isUpdating
                    ? 'Updating...'
                    : 'Mark as In Progress',
                onPressed: _isUpdating
                    ? () {}
                    : () => _updateStatus('in_progress'),
                context: context,
              ),
              const SizedBox(height: 10),
              AppButtons.secondaryButton(
                text: _isUpdating ? 'Updating...' : 'Mark as Resolved',
                onPressed:
                _isUpdating ? () {} : () => _updateStatus('resolved'),
                context: context,
              ),
            ] else ...[
              Text(
                'Resolved',
                style: AppTextStyles.bodyMedium(context).copyWith(
                  color: AppColors.successGreen,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
