import 'package:flutter/material.dart';
import '../style.dart';
import '../main.dart';
import '../routes.dart';
import '../services/auth_service.dart';
import '../constants.dart';


class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  bool _isDarkMode = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isDarkMode = Theme.of(context).brightness == Brightness.dark;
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
                AppRoutes.mainDashboardPreLogin, // back to Admin login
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Settings')),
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
              'Manage Residents',
              style: AppTextStyles.bodyMedium(context),
            ),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () =>
                _openProtectedScreen(context, AppRoutes.manageResidents),
          ),
          ListTile(
            title: Text(
              'Manage Admins',
              style: AppTextStyles.bodyMedium(context),
            ),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () =>
                _openProtectedScreen(context, AppRoutes.manageAdmins),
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
}
