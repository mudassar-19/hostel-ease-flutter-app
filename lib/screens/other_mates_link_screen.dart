import 'package:flutter/material.dart';
import '../style.dart';

class OtherMatesLinkScreen extends StatelessWidget {
const OtherMatesLinkScreen({super.key});

final String _groupCode = 'ROOM-A204-XYZ';
final List<Map<String, String>> _groupMembers = const [
{'name': 'Ahmed Khan', 'initials': 'AK', 'role': 'Admin'},
{'name': 'Ali Raza', 'initials': 'AR', 'role': 'Member'},
{'name': 'Hassan Malik', 'initials': 'HM', 'role': 'Member'},
{'name': 'Usman Ahmed', 'initials': 'UA', 'role': 'Member'},
];

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: const Text('Manage Group'),
),
body: SafeArea(
child: SingleChildScrollView(
padding: const EdgeInsets.all(16.0),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Container(
padding: const EdgeInsets.all(20.0),
decoration: AppDecorations.cardDecoration(context).copyWith(
color: AppColors.primaryRed.withOpacity(0.1),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
children: [
Icon(
Icons.qr_code,
color: AppColors.primaryRed,
size: 32,
),
const SizedBox(width: 12),
Text(
'Group Invite Code',
style: AppTextStyles.heading3(context),
),
],
),
const SizedBox(height: 16),
Container(
padding: const EdgeInsets.all(16.0),
decoration: BoxDecoration(
color: Colors.white,
borderRadius: BorderRadius.circular(8.0),
border: Border.all(
color: AppColors.primaryRed,
width: 2,
),
),
child: Center(
child: Text(
_groupCode,
style: AppTextStyles.heading2(context).copyWith(
color: AppColors.primaryRed,
fontWeight: FontWeight.bold,
letterSpacing: 2,
),
),
),
),
const SizedBox(height: 16),
SizedBox(
width: double.infinity,
child: ElevatedButton.icon(
onPressed: () {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text('Invite code copied to clipboard!'),
backgroundColor: AppColors.successGreen,
),
);
},
icon: const Icon(Icons.share),
label: const Text('Share Code'),
style: ElevatedButton.styleFrom(
backgroundColor: AppColors.primaryRed,
foregroundColor: Colors.white,
padding: const EdgeInsets.symmetric(vertical: 12.0),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(8.0),
),
),
),
),
],
),
),
const SizedBox(height: 32),
Text(
'Current Members (${_groupMembers.length})',
style: AppTextStyles.heading2(context),
),
const SizedBox(height: 16),
ListView.builder(
shrinkWrap: true,
physics: const NeverScrollableScrollPhysics(),
itemCount: _groupMembers.length,
itemBuilder: (context, index) {
final member = _groupMembers[index];
return Container(
margin: const EdgeInsets.only(bottom: 12.0),
decoration: AppDecorations.cardDecoration(context),
child: ListTile(
contentPadding: const EdgeInsets.all(12.0),
leading: CircleAvatar(
backgroundColor: AppColors.primaryRed,
child: Text(
member['initials']!,
style: AppTextStyles.bodyMedium(context).copyWith(
color: Colors.white,
fontWeight: FontWeight.bold,
),
),
),
title: Text(
member['name']!,
style: AppTextStyles.bodyMedium(context).copyWith(
fontWeight: FontWeight.w600,
),
),
trailing: Container(
padding: const EdgeInsets.symmetric(
horizontal: 12.0,
vertical: 6.0,
),
decoration: BoxDecoration(
color: member['role'] == 'Admin'
? AppColors.primaryRed.withOpacity(0.2)
    : AppColors.secondaryGrey.withOpacity(0.2),
borderRadius: BorderRadius.circular(12.0),
),
child: Text(
member['role']!,
style: AppTextStyles.bodySmall(context).copyWith(
color: member['role'] == 'Admin'
? AppColors.primaryRed
    : AppColors.secondaryGrey,
fontWeight: FontWeight.w600,
),
),
),
),
);
},
),
const SizedBox(height: 24),
AppButtons.secondaryButton(
text: 'Leave Group',
onPressed: () {
showDialog(
context: context,
builder: (context) => AlertDialog(
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(12.0),
),
title: const Text('Leave Group?'),
content: const Text(
'Are you sure you want to leave this expense group?',
),
actions: [
TextButton(
onPressed: () => Navigator.pop(context),
child: const Text('Cancel'),
),
TextButton(
onPressed: () {
Navigator.pop(context);
Navigator.pop(context);
},
child: const Text(
'Leave',
style: TextStyle(color: AppColors.primaryRed),
),
),
],
),
);
},
context: context,
),
],
),
),
),
);
}
}
