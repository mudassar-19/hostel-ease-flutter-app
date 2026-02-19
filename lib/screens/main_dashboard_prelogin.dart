import 'package:flutter/material.dart';
import '../style.dart';
import '../routes.dart';

class MainDashboardPreLogin extends StatefulWidget {
  const MainDashboardPreLogin({super.key});

  @override
  State<MainDashboardPreLogin> createState() => _MainDashboardPreLoginState();
}

class _MainDashboardPreLoginState extends State<MainDashboardPreLogin>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Spacer(),
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.primaryRed,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryRed.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.home_work_rounded,
                      size: 50,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    'HostelEase',
                    style: AppTextStyles.heading1(context).copyWith(
                      fontSize: 32,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Your hostel life, simplified.',
                    style: AppTextStyles.bodyLarge(context).copyWith(
                      color: AppColors.secondaryGrey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),
                  AppButtons.primaryButton(
                    text: 'Login as Resident',
                    onPressed: () {
                      Navigator.pushNamed(context, AppRoutes.loginUser);
                    },
                    context: context,
                  ),
                  const SizedBox(height: 16),
                  AppButtons.secondaryButton(
                    text: 'Login as Admin',
                    onPressed: () {
                      Navigator.pushNamed(context, AppRoutes.loginAdmin);
                    },
                    context: context,
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
