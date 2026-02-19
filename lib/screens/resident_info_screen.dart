import 'package:flutter/material.dart';
import '../style.dart';
import '../routes.dart';

class ResidentInfoScreen extends StatefulWidget {
  const ResidentInfoScreen({super.key});

  @override
  State<ResidentInfoScreen> createState() => _ResidentInfoScreenState();
}

class _ResidentInfoScreenState extends State<ResidentInfoScreen> {
  final List<Map<String, String>> residents = [
    {'name': 'Ahmed Khan', 'room': 'A-204', 'initials': 'AK'},
    {'name': 'Ali Raza', 'room': 'A-204', 'initials': 'AR'},
    {'name': 'Hassan Malik', 'room': 'B-105', 'initials': 'HM'},
  ];
  final searchController = TextEditingController();
  String filter = '';
  @override
  Widget build(BuildContext context) {
    final filtered = residents.where((r) =>
    r['name']!.toLowerCase().contains(filter) || r['room']!.toLowerCase().contains(filter)
    ).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Residents')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              decoration: AppDecorations.inputDecoration(
                  label: 'Search by name/room', context: context, suffixIcon: const Icon(Icons.search)),
              onChanged: (v) => setState(() => filter = v.toLowerCase()),
            ),
          ),
          Expanded(
            child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal:16),
                itemCount: filtered.length,
                itemBuilder: (_, i) {
                  final r = filtered[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom:12),
                    decoration: AppDecorations.cardDecoration(context),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primaryRed,
                        child: Text(r['initials']!, style: AppTextStyles.bodyMedium(context).copyWith(color:Colors.white)),
                      ),
                      title: Text(r['name']!, style: AppTextStyles.bodyMedium(context)),
                      subtitle: Text('Room: ${r['room']}', style: AppTextStyles.bodySmall(context)),
                      onTap: ()=>Navigator.pushNamed(context, AppRoutes.residentDetail, arguments: r),
                    ),
                  );
                }
            ),
          ),
        ],
      ),
    );
  }
}
