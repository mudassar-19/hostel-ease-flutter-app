import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../style.dart';
import '../routes.dart';

class AdminNoticesScreen extends StatelessWidget {
  const AdminNoticesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hostel Notices'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('notices')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading notices',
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
                'No notices posted yet.',
                style: AppTextStyles.bodyMedium(context),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();
              final title = data['title'] as String? ?? 'Notice';
              final message = data['message'] as String? ?? '';
              final createdAt = data['createdAt'] as Timestamp?;
              final audienceType =
                  data['audienceType'] as String? ?? 'all';
              final roomNumber = data['roomNumber'] as String?;
              final dateStr = createdAt == null
                  ? ''
                  : _formatDate(createdAt.toDate());

              String audienceLabel;
              if (audienceType == 'room' && roomNumber != null) {
                audienceLabel = 'Room $roomNumber';
              } else {
                audienceLabel = 'All';
              }

              final noticeMap = <String, String>{
                'title': title,
                'date': dateStr,
                'full': message,
              };

              return Container(
                margin: const EdgeInsets.only(bottom: 16.0),
                padding: const EdgeInsets.all(20.0),
                decoration: AppDecorations.cardDecoration(context),
                child: InkWell(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.noticeDetail,
                      arguments: noticeMap,
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8.0),
                            decoration: BoxDecoration(
                              color: AppColors.primaryRed
                                  .withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.notifications_active,
                              color: AppColors.primaryRed,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              title,
                              style: AppTextStyles.heading3(context),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (dateStr.isNotEmpty)
                            Text(
                              dateStr,
                              style:
                              AppTextStyles.bodySmall(context).copyWith(
                                color: AppColors.secondaryGrey,
                              ),
                            ),
                          const Spacer(),
                          Text(
                            audienceLabel,
                            style:
                            AppTextStyles.bodySmall(context).copyWith(
                              color: AppColors.secondaryGrey,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        message.length > 90
                            ? '${message.substring(0, 90)}...'
                            : message,
                        style: AppTextStyles.bodyMedium(context),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Read more →',
                        style: AppTextStyles.bodySmall(context).copyWith(
                          color: AppColors.primaryRed,
                          fontWeight: FontWeight.w600,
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
          Navigator.pushNamed(context, AppRoutes.uploadNotices);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }
}
