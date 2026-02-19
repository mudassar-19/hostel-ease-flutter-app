import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../style.dart';
import '../routes.dart';

class CheckComplaintsScreen extends StatelessWidget {
  const CheckComplaintsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Now three tabs
    final List<String> tabs = ['New', 'In Progress', 'Resolved'];

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Complaints'),
          bottom: TabBar(
            tabs: tabs.map((t) => Tab(text: t)).toList(),
          ),
        ),
        body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('complaints')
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

            return TabBarView(
              children: tabs.map((tab) {
                // map tab label → status value stored in Firestore
                String status;
                if (tab == 'New') {
                  status = 'new';
                } else if (tab == 'In Progress') {
                  status = 'in_progress';
                } else {
                  status = 'resolved';
                }

                var filtered = docs.where((d) {
                  final data = d.data();
                  return (data['status'] ?? 'new') == status;
                }).toList();

                // For Resolved tab, hide complaints verified by resident
                if (tab == 'Resolved') {
                  filtered = filtered.where((d) {
                    final data = d.data();
                    final verified = data['verified'] as bool? ?? false;
                    return !verified;
                  }).toList();
                }

                if (filtered.isEmpty) {
                  return Center(
                    child: Text(
                      'No $status complaints',
                      style: AppTextStyles.bodyMedium(context),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final doc = filtered[index];
                    final data = doc.data();
                    final id = doc.id;
                    final category =
                        data['category'] as String? ?? 'Complaint';
                    final issue = data['description'] as String? ?? '';
                    final submittedBy = data['anonymous'] == true
                        ? 'Anonymous'
                        : (data['residentName'] as String? ?? 'Resident');
                    final createdAt =
                    data['createdAt'] as Timestamp?;
                    final dateStr = createdAt == null
                        ? ''
                        : _formatDate(createdAt.toDate());

                    final complaintMap = {
                      'id': id,
                      'category': category,
                      'issue': issue,
                      'status': status,
                      'submittedBy': submittedBy,
                      'date': dateStr,
                    };

                    return GestureDetector(
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.complaintDetail,
                        arguments: complaintMap,
                      ),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration:
                        AppDecorations.cardDecoration(context),
                        child: ListTile(
                          title: Text(
                            category,
                            style: AppTextStyles.heading3(context),
                          ),
                          subtitle: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                issue.length > 40
                                    ? '${issue.substring(0, 40)}...'
                                    : issue,
                                style: AppTextStyles.bodyMedium(context),
                              ),
                              Text(
                                'By: $submittedBy${dateStr.isNotEmpty ? ' | $dateStr' : ''}',
                                style: AppTextStyles.bodySmall(context),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
            );
          },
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
