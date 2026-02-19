import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../style.dart';
import '../routes.dart';
import '../constants.dart'; // for kAdminSecurityKey

class MainDashboardAdmin extends StatefulWidget {
  const MainDashboardAdmin({super.key});

  @override
  State<MainDashboardAdmin> createState() => _MainDashboardAdminState();
}

class _MainDashboardAdminState extends State<MainDashboardAdmin>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  final List<AdminDashboardItem> _adminItems = [
    AdminDashboardItem(
      icon: Icons.report,
      title: 'Check Complaints',
      route: AppRoutes.checkComplaints,
      color: const Color(0xFFE53E3E),
      protected: false,
    ),
    AdminDashboardItem(
      icon: Icons.announcement,
      title: 'Notices',
      route: AppRoutes.adminNotices,
      color: const Color(0xFF4299E1),
      protected: false,
    ),
    AdminDashboardItem(
      icon: Icons.restaurant,
      title: 'Update Mess Menu',
      route: AppRoutes.messUpdatation,
      color: const Color(0xFF48BB78),
      protected: false,
    ),
    AdminDashboardItem(
      icon: Icons.people,
      title: 'Manage Residents',
      route: AppRoutes.manageResidents,
      color: const Color(0xFF9F7AEA),
      protected: true, // secure with key
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openProtectedScreen(
      BuildContext context,
      String routeName,
      ) async {
    final keyController = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter Security Key'),
        content: TextField(
          controller: keyController,
          decoration: const InputDecoration(labelText: 'Security Key'),
          obscureText: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final ok = keyController.text == kAdminSecurityKey;
              Navigator.pop(context, ok);
            },
            child: const Text(
              'Confirm',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (!mounted) return;

    if (result == true) {
      Navigator.pushNamed(context, routeName);
    } else if (result == false) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid security key')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.adminSettings);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary Cards
              Row(
                children: [
                  // New Complaints card (all complaints except resolved/verified)
                  Expanded(
                    child: _buildAnimatedCard(
                      delay: 100,
                      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                        stream: FirebaseFirestore.instance
                            .collection('complaints')
                            .where(
                          'status',
                          whereNotIn: ['resolved', 'verified'],
                        )
                            .snapshots(),
                        builder: (context, snapshot) {
                          String valueText;

                          if (snapshot.hasError) {
                            valueText = '—';
                          } else if (!snapshot.hasData) {
                            valueText = '…';
                          } else {
                            final count = snapshot.data!.docs.length;
                            valueText = count.toString();
                          }

                          return _buildSummaryCard(
                            title: 'New Complaints',
                            value: valueText,
                            icon: Icons.report_problem,
                            color: AppColors.primaryRed,
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Total Residents card
                  Expanded(
                    child: _buildAnimatedCard(
                      delay: 200,
                      child: StreamBuilder<
                          QuerySnapshot<Map<String, dynamic>>>(
                        stream: FirebaseFirestore.instance
                            .collection('users')
                            .where('role', isEqualTo: 'resident')
                            .where('active', isEqualTo: true)
                            .snapshots(),
                        builder: (context, snapshot) {
                          String valueText;

                          if (snapshot.hasError) {
                            valueText = '—';
                          } else if (!snapshot.hasData) {
                            valueText = '…';
                          } else {
                            final count = snapshot.data!.docs.length;
                            valueText = count.toString();
                          }

                          return _buildSummaryCard(
                            title: 'Total Residents',
                            value: valueText,
                            icon: Icons.people,
                            color: const Color(0xFF4299E1),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Admin Controls',
                style: AppTextStyles.heading2(context),
              ),
              const SizedBox(height: 16),
              // Admin Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.1,
                ),
                itemCount: _adminItems.length,
                itemBuilder: (context, index) {
                  return _buildAnimatedCard(
                    delay: 300 + (index * 100),
                    child: _buildAdminCard(_adminItems[index]),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedCard({required int delay, required Widget child}) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(
            delay / 1200,
            1.0,
            curve: Curves.easeOut,
          ),
        ),
      ),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Interval(
              delay / 1200,
              1.0,
              curve: Curves.easeOut,
            ),
          ),
        ),
        child: child,
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: AppDecorations.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 12),
          Text(
            value,
            style: AppTextStyles.heading1(context).copyWith(
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: AppTextStyles.bodySmall(context),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminCard(AdminDashboardItem item) {
    return GestureDetector(
      onTap: () {
        if (item.protected) {
          _openProtectedScreen(context, item.route);
        } else {
          Navigator.pushNamed(context, item.route);
        }
      },
      child: Container(
        decoration: AppDecorations.cardDecoration(context),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: item.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                item.icon,
                size: 40,
                color: item.color,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                item.title,
                style: AppTextStyles.bodyMedium(context).copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminDashboardItem {
  final IconData icon;
  final String title;
  final String route;
  final Color color;
  final bool protected;

  AdminDashboardItem({
    required this.icon,
    required this.title,
    required this.route,
    required this.color,
    this.protected = false,
  });
}
