import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<void> addLog(String action,
    {String details = '', String status = 'Success', String? email}) async {
  final user = FirebaseAuth.instance.currentUser;
  try {
    await FirebaseFirestore.instance.collection('activity_logs').add({
      'userId': user?.uid,
      'email': email ?? user?.email ?? '',
      'action': action,
      'details': details,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
    });
  } catch (_) {
    // A logging error should not stop the app
  }
}