import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../style.dart';

class InfoDisplayScreen extends StatelessWidget {
  const InfoDisplayScreen({super.key});

  Future<Map<String, dynamic>> _loadUserAndRoommates() async {
    final authUser = FirebaseAuth.instance.currentUser;
    if (authUser == null) {
      throw Exception('User not logged in');
    }

    // Current user doc
    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(authUser.uid)
        .get();

    if (!userDoc.exists) {
      throw Exception('User profile not found');
    }

    final userData = userDoc.data() as Map<String, dynamic>;
    final roomNumber = userData['roomNumber'] as String?;

    if (roomNumber == null || roomNumber.trim().isEmpty) {
      return {
        'user': userData,
        'roommates': <Map<String, dynamic>>[],
      };
    }

    // All users in same room
    final roommatesSnap = await FirebaseFirestore.instance
        .collection('users')
        .where('roomNumber', isEqualTo: roomNumber.trim())
        .where('role', isEqualTo: 'resident')
        .get();

    // Map docs and keep docId with data
    final allInRoom = roommatesSnap.docs
        .map((d) => {
      'id': d.id,           // doc id
      ...d.data(),          // spread Firestore fields
    })
        .toList();

    // Self = doc whose id == authUser.uid
    final self = allInRoom.firstWhere(
          (u) => u['id'] == authUser.uid,
      orElse: () => {
        'id': authUser.uid,
        ...userData,
      },
    );

    // Roommates = everyone else
    final mates =
    allInRoom.where((u) => u['id'] != authUser.uid).toList();

    return {
      'user': self,
      'roommates': mates,
    };
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your Room')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _loadUserAndRoommates(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                snapshot.error.toString(),
                style: AppTextStyles.bodyMedium(context),
              ),
            );
          }
          if (!snapshot.hasData) {
            return Center(
              child: Text(
                'No data found',
                style: AppTextStyles.bodyMedium(context),
              ),
            );
          }

          final user =
          snapshot.data!['user'] as Map<String, dynamic>; // contains name, roomNumber, phone
          final roommates =
          snapshot.data!['roommates'] as List<Map<String, dynamic>>;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your Profile', style: AppTextStyles.heading2(context)),
                  const SizedBox(height: 12),
                  _profileCard(context, user),
                  const SizedBox(height: 30),
                  Text('Roommates', style: AppTextStyles.heading2(context)),
                  const SizedBox(height: 12),
                  if (roommates.isEmpty)
                    Text(
                      'No roommates found for your room.',
                      style: AppTextStyles.bodyMedium(context),
                    )
                  else
                    ...roommates
                        .map((mate) => _profileCard(context, mate))
                        .toList(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _profileCard(BuildContext context, Map<String, dynamic> user) {
    final String name = (user['name'] ?? user['fullName'] ?? '') as String;
    final String room = (user['roomNumber'] ?? '') as String;
    final String phone = (user['phone'] ?? user['phoneNumber'] ?? '') as String;

    final initials = name.trim().isEmpty
        ? '?'
        : name
        .trim()
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16.0),
      decoration: AppDecorations.cardDecoration(context),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primaryRed,
            child: Text(
              initials,
              style: AppTextStyles.bodyMedium(context).copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTextStyles.bodyMedium(context)),
                if (room.isNotEmpty)
                  Text(
                    'Room: $room',
                    style: AppTextStyles.bodySmall(context),
                  ),
                if (phone.isNotEmpty)
                  Text(
                    'Phone: $phone',
                    style: AppTextStyles.bodySmall(context),
                  ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
