import 'package:flutter/material.dart';
import '../style.dart';

class NoticeDetailScreen extends StatelessWidget {
  const NoticeDetailScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final Map<String, String> notice = ModalRoute.of(context)!.settings.arguments as Map<String, String>? ?? {
      'title':'Hostel Maintenance Notice',
      'date':'Oct 29, 2025',
      'full':'Routine maintenance will occur...',
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Notice Details')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notice['title']!, style: AppTextStyles.heading1(context)),
            const SizedBox(height: 10),
            Text(notice['date']!, style: AppTextStyles.bodySmall(context)),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: AppDecorations.cardDecoration(context),
              child: Text(notice['full']!, style: AppTextStyles.bodyMedium(context)),
            ),
            const SizedBox(height:30),
            AppButtons.primaryButton(
                text:'Back',
                onPressed:()=>Navigator.pop(context),
                context:context),
          ],
        ),
      ),
    );
  }
}
