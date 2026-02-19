import 'package:flutter/material.dart';
import '../style.dart';
import '../main.dart';
import '../routes.dart';
import '../services/auth_service.dart';

class ResidentSettingsScreen extends StatefulWidget {
  const ResidentSettingsScreen({super.key});

  @override
  State<ResidentSettingsScreen> createState() =>
      _ResidentSettingsScreenState();
}

class _ResidentSettingsScreenState extends State<ResidentSettingsScreen> {
  bool _isDarkMode = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isDarkMode = Theme.of(context).brightness == Brightness.dark;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            title: Text(
              'Dark Mode',
              style: AppTextStyles.bodyMedium(context),
            ),
            value: _isDarkMode,
            onChanged: (v) {
              setState(() => _isDarkMode = v);
              HostelEaseApp.themeNotifier.value =
              v ? ThemeMode.dark : ThemeMode.light;
            },
          ),
          ListTile(
            title: Text(
              'Edit Profile',
              style: AppTextStyles.bodyMedium(context),
            ),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () =>
                Navigator.pushNamed(context, AppRoutes.editProfile),
          ),
          ListTile(
            title: Text(
              'Change Password',
              style: AppTextStyles.bodyMedium(context),
            ),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () =>
                Navigator.pushNamed(context, AppRoutes.changePassword),
          ),
          ListTile(
            title: Text(
              'About Us',
              style: AppTextStyles.bodyMedium(context),
            ),
            trailing: const Icon(Icons.info),
            onTap: () {
              // optional: about dialog
            },
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: AppButtons.primaryButton(
              text: 'Logout',
              onPressed: () => _showLogoutDialog(context),
              context: context,
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await AuthService().logout();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.mainDashboardPreLogin, // Resident login
                    (r) => false,
              );
            },
            child: const Text(
              'Yes',
              style: TextStyle(color: AppColors.primaryRed),
            ),
          ),
        ],
      ),
    );
  }
}
