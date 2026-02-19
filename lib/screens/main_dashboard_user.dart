import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../style.dart';
import '../routes.dart';

class MainDashboardUser extends StatefulWidget {
  const MainDashboardUser({super.key});

  @override
  State<MainDashboardUser> createState() => _MainDashboardUserState();
}

class _MainDashboardUserState extends State<MainDashboardUser>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  String? _fullName;
  String? _initials;
  bool _loadingUser = true;

  String? _todayMealTitle;      // e.g. "Today's Lunch"
  String? _todayMealItems;      // e.g. "Chicken Biryani, Raita & Salad"
  bool _loadingMeal = true;

  final List<DashboardItem> _dashboardItems = [
    DashboardItem(
      icon: Icons.restaurant_menu,
      title: 'Mess Menu',
      route: AppRoutes.messMenu,
      color: const Color(0xFF4299E1),
    ),
    DashboardItem(
      icon: Icons.attach_money,
      title: 'Roommate Expenses',
      route: AppRoutes.expenseDivision,
      color: const Color(0xFF48BB78),
    ),
    DashboardItem(
      icon: Icons.report_problem,
      title: 'Your Complaints',
      route: AppRoutes.residentComplaints,
      color: const Color(0xFFED8936),
    ),
    DashboardItem(
      icon: Icons.notifications,
      title: 'Hostel Notices',
      route: AppRoutes.roomNotices,
      color: const Color(0xFF9F7AEA),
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
    _loadCurrentUser();
    _loadTodayMeal();
  }

  Future<void> _loadCurrentUser() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        if (!mounted) return;
        setState(() {
          _fullName = 'Resident';
          _initials = 'R';
          _loadingUser = false;
        });
        return;
      }

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final data = doc.data();
      final rawName = (data?['name'] ?? data?['fullName']) as String?;
      final name = (rawName == null || rawName.trim().isEmpty)
          ? 'Resident'
          : rawName.trim();

      final parts = name.split(RegExp(r'\s+'));
      String initials;
      if (parts.length == 1) {
        initials = parts[0][0].toUpperCase();
      } else {
        initials =
            (parts[0].isNotEmpty ? parts[0][0] : 'R') +
                (parts[1].isNotEmpty ? parts[1][0] : 'E');
        initials = initials.toUpperCase();
      }

      if (!mounted) return;
      setState(() {
        _fullName = name;
        _initials = initials;
        _loadingUser = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _fullName = 'Resident';
        _initials = 'R';
        _loadingUser = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load profile: $e')),
      );
    }
  }

  /// Decide which meal is "upcoming" based on current time and read it from messMenu.
  Future<void> _loadTodayMeal() async {
    setState(() {
      _loadingMeal = true;
    });

    try {
      final now = DateTime.now(); // device local time (PKT on your phone)
      final hour = now.hour;

      // Choose meal slot based on time
      String mealField;
      String mealTitlePrefix;

      if (hour >= 22 || hour < 10) {
        // 10 PM – 10 AM → upcoming breakfast
        mealField = 'breakfast';
        mealTitlePrefix = "Tomorrow's Breakfast";
      } else if (hour >= 10 && hour < 15) {
        // 10 AM – 3 PM → upcoming lunch
        mealField = 'lunch';
        mealTitlePrefix = "Today's Lunch";
      } else {
        // 3 PM – 10 PM → upcoming dinner
        mealField = 'dinner';
        mealTitlePrefix = "Today's Dinner";
      }

      // Map weekday to our doc IDs (Mon, Tue, ...)
      const dayKeys = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      final dayIndex = (now.weekday - 1).clamp(0, 6); // 1=Mon..7=Sun
      final dayKey = dayKeys[dayIndex];

      final doc = await FirebaseFirestore.instance
          .collection('messMenu')
          .doc(dayKey)
          .get();

      String mealText = '';
      if (doc.exists) {
        final data = doc.data()!;
        final raw = (data[mealField] as String? ?? '').trim();
        mealText = raw.isEmpty ? 'Not set yet' : raw;
      } else {
        mealText = 'Not set yet';
      }

      if (!mounted) return;
      setState(() {
        _todayMealTitle = mealTitlePrefix;
        _todayMealItems = mealText;
        _loadingMeal = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _todayMealTitle = "Today's Meal";
        _todayMealItems = 'Unable to load mess menu';
        _loadingMeal = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final titleText =
    _loadingUser ? 'Welcome' : 'Welcome, ${_fullName ?? 'Resident'}';
    final avatarText = _loadingUser ? '…' : (_initials ?? 'R');

    final mealTitle =
        _todayMealTitle ?? "Today's Meal";
    final mealItems =
        _todayMealItems ?? 'Mess menu not set yet';

    return Scaffold(
      appBar: AppBar(
        title: Text(titleText),
        automaticallyImplyLeading: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.residentSettings);
              },
              child: CircleAvatar(
                backgroundColor: AppColors.primaryRed,
                child: Text(
                  avatarText,
                  style: AppTextStyles.bodyMedium(context).copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadTodayMeal,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAnimatedCard(
                  delay: 100,
                  child: Container(
                    padding: const EdgeInsets.all(20.0),
                    decoration: AppDecorations.cardDecoration(context),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12.0),
                          decoration: BoxDecoration(
                            color: AppColors.primaryRed.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.restaurant,
                            color: AppColors.primaryRed,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _loadingMeal
                              ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 14,
                                width: 120,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius:
                                  BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                height: 18,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius:
                                  BorderRadius.circular(4),
                                ),
                              ),
                            ],
                          )
                              : Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                mealTitle,
                                style:
                                AppTextStyles.bodySmall(context),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                mealItems,
                                style:
                                AppTextStyles.heading3(context),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Quick Access',
                  style: AppTextStyles.heading2(context),
                ),
                const SizedBox(height: 16),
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
                  itemCount: _dashboardItems.length,
                  itemBuilder: (context, index) {
                    return _buildAnimatedCard(
                      delay: 200 + (index * 100),
                      child: _buildDashboardCard(_dashboardItems[index]),
                    );
                  },
                ),
              ],
            ),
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

  Widget _buildDashboardCard(DashboardItem item) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, item.route);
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
            Text(
              item.title,
              style: AppTextStyles.bodyMedium(context).copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardItem {
  final IconData icon;
  final String title;
  final String route;
  final Color color;

  DashboardItem({
    required this.icon,
    required this.title,
    required this.route,
    required this.color,
  });
}
