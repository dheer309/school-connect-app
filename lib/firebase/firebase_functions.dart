import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreServices {
  // Initialize Firestore instance
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Save user data to Firestore
  static saveUser(
      String fullname, String email, String? role, String uid) async {
    await _db
        .collection('users')
        .doc(uid)
        .set({'email': email, 'fullname': fullname, 'role': role});
  }

  // Get user's role from Firestore
  static Future<String?> getUserRole(String uid) async {
    DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
    return doc['role'];
  }

  // Get student's subjects from Firestore
  static Future<List<String>> getStudentSubjects(String uid) async {
    DocumentSnapshot doc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    return List<String>.from(doc['subjects'] ?? []);
  }

  // Get admin's subjects from Firestore
  static Future<List<String>> getAdminSubjects(String uid) async {
    DocumentSnapshot userDoc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    return List<String>.from(userDoc.get('subjects'));
  }

  // Get student's grades from Firestore
  static Future<List<String>> getStudentGrades(String uid) async {
    DocumentSnapshot userDoc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    return List<String>.from(userDoc.get('grade'));
  }

  // Get admin's grades from Firestore
  static Future<List<String>> getAdminGrades(String uid) async {
    DocumentSnapshot userDoc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    return List<String>.from(userDoc.get('grade'));
  }
}
