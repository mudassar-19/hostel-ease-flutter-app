import 'package:flutter/material.dart';
import '../style.dart';

class ResidentDetailScreen extends StatelessWidget {
  const ResidentDetailScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final r = ModalRoute.of(context)!.settings.arguments as Map<String, String>? ??
        {'name': 'Ahmed Khan', 'room': 'A-204', 'initials': 'AK'};
    return Scaffold(
      appBar: AppBar(title:const Text('Resident Details')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: AppColors.primaryRed,
              child: Text(r['initials'] ?? 'US', style: AppTextStyles.heading2(context).copyWith(color:Colors.white)),
            ),
            const SizedBox(height:24),
            Text(r['name'] ?? '', style: AppTextStyles.heading1(context)),
            const SizedBox(height:8),
            Text('Room: ${r['room']}', style: AppTextStyles.bodyMedium(context)),
            const SizedBox(height:32),
            AppButtons.primaryButton(
              text:'Edit Info',
              onPressed: ()=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Edit coming soon'))),
              context:context,
            ),
          ],
        ),
      ),
    );
  }
}
