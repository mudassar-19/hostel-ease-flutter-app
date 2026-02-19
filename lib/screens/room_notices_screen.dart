import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../style.dart';
import '../routes.dart';

class RoomNoticesScreen extends StatefulWidget {
  const RoomNoticesScreen({super.key});

  @override
  State<RoomNoticesScreen> createState() => _RoomNoticesScreenState();
}

class _RoomNoticesScreenState extends State<RoomNoticesScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  String? _roomNumber;
  bool _loadingUser = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _controller.forward();
    _loadUserRoom();
  }

  Future<void> _loadUserRoom() async {
    try {
      final user = FirebaseAuth.instance.currentUser; // current auth user [web:176]
      if (user == null) {
        setState(() {
          _error = 'User not logged in';
          _loadingUser = false;
        });
        return;
      }

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get(); // read user doc by uid [web:175]

      if (!userDoc.exists) {
        setState(() {
          _error = 'User profile not found';
          _loadingUser = false;
        });
        return;
      }

      final data = userDoc.data() as Map<String, dynamic>;
      final room = data['roomNumber'] as String?;

      setState(() {
        _roomNumber = room;
        _loadingUser = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load user data: $e';
        _loadingUser = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _noticesStream() {
    // If room number is null, only show global notices.
    if (_roomNumber == null || _roomNumber!.trim().isEmpty) {
      return FirebaseFirestore.instance
          .collection('notices')
          .where('audienceType', isEqualTo: 'all')
          .orderBy('createdAt', descending: true)
          .snapshots(); // simple query [web:147]
    }

    // Firestore doesn't support OR directly, so use two streams and merge in UI
    // but to keep it simple & index-friendly, create a single stream
    // by querying all and filtering client-side.
    return FirebaseFirestore.instance
        .collection('notices')
        .orderBy('createdAt', descending: true)
        .snapshots(); // then filter in builder [web:147]
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingUser) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Hostel Notices'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Hostel Notices'),
        ),
        body: Center(
          child: Text(
            _error!,
            style: AppTextStyles.bodyMedium(context),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hostel Notices'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _noticesStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading notices',
                style: AppTextStyles.bodyMedium(context),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          // Apply client-side filter for OR condition:
          // audienceType == 'all' OR (audienceType == 'room' && roomNumber == userRoom) [web:170]
          final filtered = docs.where((doc) {
            final data = doc.data();
            final audienceType = data['audienceType'] as String? ?? 'all';
            final roomNumber = data['roomNumber'] as String?;
            if (audienceType == 'all') return true;
            if (audienceType == 'room' &&
                roomNumber != null &&
                _roomNumber != null &&
                roomNumber.trim() == _roomNumber!.trim()) {
              return true;
            }
            return false;
          }).toList();

          if (filtered.isEmpty) {
            return Center(
              child: Text(
                'No notices for your room yet.',
                style: AppTextStyles.bodyMedium(context),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final doc = filtered[index];
              return _buildAnimatedNoticeCard(doc, index);
            },
          );
        },
      ),
    );
  }

  Widget _buildAnimatedNoticeCard(
      QueryDocumentSnapshot<Map<String, dynamic>> doc,
      int index,
      ) {
    final data = doc.data();
    final title = data['title'] as String? ?? 'Notice';
    final message = data['message'] as String? ?? '';
    final createdAt = data['createdAt'] as Timestamp?;
    final dateStr = createdAt == null ? '' : _formatDate(createdAt.toDate());

    final notice = <String, String>{
      'title': title,
      'date': dateStr,
      'full': message,
    };

    return FadeTransition(
      opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(
            index * 0.1,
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
              index * 0.1,
              1.0,
              curve: Curves.easeOut,
            ),
          ),
        ),
        child: GestureDetector(
          onTap: () {
            Navigator.pushNamed(
              context,
              AppRoutes.noticeDetail,
              arguments: notice,
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 16.0),
            padding: const EdgeInsets.all(20.0),
            decoration: AppDecorations.cardDecoration(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: AppColors.primaryRed.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.notifications_active,
                        color: AppColors.primaryRed,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: AppTextStyles.heading3(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (dateStr.isNotEmpty)
                  Text(
                    dateStr,
                    style: AppTextStyles.bodySmall(context).copyWith(
                      color: AppColors.secondaryGrey,
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  message.length > 90
                      ? '${message.substring(0, 90)}...'
                      : message,
                  style: AppTextStyles.bodyMedium(context),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Text(
                  'Read more →',
                  style: AppTextStyles.bodySmall(context).copyWith(
                    color: AppColors.primaryRed,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }
}
