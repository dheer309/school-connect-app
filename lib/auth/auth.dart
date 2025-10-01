import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Auth {
  // Initialize Firebase Auth and Firestore
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _firebaseAuth.currentUser;

  // Stream to listen for authentication state changes
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  // Sign in with email and password
  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Create a new user with email and password, and store user data in Firestore
  Future<void> createUserWithEmailAndPassword({
    required String email,
    required String password,
    required String fullname,
    required String role,
    required List<String> grade,
    required List<String> subjects,
  }) async {
    final currentUser = _firebaseAuth.currentUser;
    final currentUserEmail = currentUser?.email;

    // Create user with email and password
    UserCredential userCredential =
        await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Get user ID
    String uid = userCredential.user!.uid;

    // Store user data in Firestore
    await _firestore.collection('users').doc(uid).set({
      'fullname': fullname,
      'email': email,
      'role': role,
      'grade': grade,
      'subjects': subjects,
    });

    // Sign out the newly created user
    await _firebaseAuth.signOut();

    // Sign in the original user if they exist
    if (currentUserEmail != null && password.isNotEmpty) {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: currentUserEmail,
        password: password,
      );
    }
  }

  // Sign out the current user
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}
