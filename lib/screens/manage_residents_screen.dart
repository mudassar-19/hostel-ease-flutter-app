import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../style.dart';
import '../routes.dart';

class ManageResidentsScreen extends StatelessWidget {
  const ManageResidentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Residents'),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .where('role', isEqualTo: 'resident')
                  .where('active', isEqualTo: true)
                  .orderBy('name')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  debugPrint('ManageResidents error: ${snapshot.error}');
                  return Center(
                    child: Text(
                      'Error loading residents',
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
                      'No residents found.',
                      style: AppTextStyles.bodyMedium(context),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data();
                    final id = doc.id;
                    final name = data['name'] ?? 'No name';
                    final email = data['email'] ?? 'No email';
                    final room = data['roomNumber'] ?? 'N/A';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: AppDecorations.cardDecoration(context),
                      child: ListTile(
                        title: Text(
                          name,
                          style: AppTextStyles.bodyMedium(context)
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'Email: $email\nRoom: $room',
                          style: AppTextStyles.bodySmall(context),
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          tooltip: 'Deactivate',
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () =>
                              _confirmDeactivateResident(context, id, name),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 24.0),
            child: Row(
              children: [
                Expanded(
                  child: AppButtons.primaryButton(
                    text: 'View past residents',
                    onPressed: () {
                      Navigator.pushNamed(context, AppRoutes.pastResidents);
                    },
                    context: context,
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 56,
                  width: 56,
                  child: FloatingActionButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.createResidentAccount,
                      );
                    },
                    backgroundColor: AppColors.primaryRed,
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),

        ],
      ),
    );
  }

  void _confirmDeactivateResident(
      BuildContext context, String userId, String name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Deactivate Resident'),
        content: Text('Are you sure you want to deactivate $name?'),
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
                    .doc(userId)
                    .update({'active': false});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Resident deactivated')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed: $e')),
                );
              }
            },
            child: const Text(
              'Deactivate',
              style: TextStyle(color: AppColors.primaryRed),
            ),
          ),
        ],
      ),
    );
  }
}
