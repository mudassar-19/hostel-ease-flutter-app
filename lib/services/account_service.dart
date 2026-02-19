import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';


class AccountService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Create a resident account with full details.
  Future<void> createResidentAccount({
    required String fullName,
    required String email,          // real email, used for login
    required String phone,
    required String cnic,
    required String guardianName,
    required String guardianPhone,
    required String roomNumber,
    required DateTime joinDate,
    required String password,
  }) async {
    // Auth user
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Firestore profile
    await _db.collection('users').doc(cred.user!.uid).set({
      'name': fullName,
      'email': email,
      'phone': phone,
      'cnic': cnic,
      'guardianName': guardianName,
      'guardianPhone': guardianPhone,
      'roomNumber': roomNumber,
      'joinDate': Timestamp.fromDate(joinDate),
      'role': 'resident',
      'active': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Create an admin account.
  /// Admin signs in with Admin ID (mapped to internal email adminId@admin.hostel.com).
  Future<void> createAdminAccount({
    required String adminName,
    required String adminId,
    required String password,
  }) async {
    final email = '$adminId@admin.hostel.com';

    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await _db.collection('users').doc(cred.user!.uid).set({
      'name': adminName,
      'adminId': adminId,
      'email': email,
      'role': 'admin',
      'active': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
