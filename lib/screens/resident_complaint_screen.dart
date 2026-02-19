import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../style.dart';
import '../routes.dart';

class ResidentComplaintsScreen extends StatelessWidget {
  const ResidentComplaintsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Complaints'),
      ),
      body: uid == null
          ? Center(
        child: Text(
          'Please sign in to view your complaints.',
          style: AppTextStyles.bodyMedium(context),
        ),
      )
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('complaints')
            .where('residentId', isEqualTo: uid)
            .where('verified', isEqualTo: false)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading complaints',
                style: AppTextStyles.bodyMedium(context),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return Center(
              child: Text(
                'You have not submitted any complaints yet.',
                style: AppTextStyles.bodyMedium(context),
                textAlign: TextAlign.center,
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();
              final category =
                  data['category'] as String? ?? 'Complaint';
              final description =
                  data['description'] as String? ?? '';
              final status =
                  data['status'] as String? ?? 'new';
              final createdAt =
              data['createdAt'] as Timestamp?;
              final dateStr = createdAt == null
                  ? ''
                  : _formatDate(createdAt.toDate());

              final isResolved = status == 'resolved';

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: AppDecorations.cardDecoration(context),
                child: Padding(
                  padding: const EdgeInsets.only(
                      left: 8, right: 8, top: 4, bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              category,
                              style:
                              AppTextStyles.heading3(context),
                            ),
                            _buildStatusChip(status, context),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              description.length > 60
                                  ? '${description.substring(0, 60)}...'
                                  : description,
                              style:
                              AppTextStyles.bodyMedium(context),
                            ),
                            if (dateStr.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(
                                    top: 4.0),
                                child: Text(
                                  dateStr,
                                  style: AppTextStyles
                                      .bodySmall(context),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (isResolved)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () async {
                              try {
                                await doc.reference.update({
                                  'verified': true,
                                  'verifiedAt':
                                  FieldValue.serverTimestamp(),
                                });
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        'Complaint marked as verified'),
                                  ),
                                );
                              } catch (e) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        'Failed to verify: $e'),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(
                              Icons.check_circle_outline,
                              size: 18,
                              color: AppColors.successGreen,
                            ),
                            label: Text(
                              'Mark as Verified',
                              style: AppTextStyles
                                  .bodySmall(context)
                                  .copyWith(
                                color: AppColors.successGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryRed,
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.fileComplaint);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStatusChip(String status, BuildContext context) {
    String label;
    Color color;

    switch (status) {
      case 'resolved':
        label = 'Resolved';
        color = AppColors.successGreen;
        break;
      case 'in_progress':
        label = 'In Progress';
        color = AppColors.warningYellow;
        break;
      case 'new':
      default:
        label = 'New';
        color = AppColors.primaryRed;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: AppTextStyles.bodySmall(context).copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[dt.month - 1]} ${dt.day}';
  }
}
