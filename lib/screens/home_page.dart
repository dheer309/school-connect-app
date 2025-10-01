import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:school_connect_app/firebase/firebase_functions.dart';
import 'package:school_connect_app/screens/login_page.dart';
import 'package:school_connect_app/screens/principal_home_page.dart';
import 'package:school_connect_app/screens/student_home_page.dart';
import 'package:school_connect_app/screens/admin_home_page.dart';

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    // Get the currently logged-in user from Firebase Auth
    final user = FirebaseAuth.instance.currentUser;

    // If no user is logged in, redirect to the login page
    if (user == null) {
      return LoginPage();
    }

    // Use futurebuilder to get the user role (asynchronously)
    return FutureBuilder<String?>(
        future: FirestoreServices.getUserRole(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // Show a progress indicator while waiting for the user role
            return Scaffold(
                body: Center(
              child: CircularProgressIndicator(),
            ));
          } else if (snapshot.hasError) {
            // Show a progress indicator while handling errors
            return Scaffold(
                body: Center(
              child: CircularProgressIndicator(),
            ));
          } else if (snapshot.hasData) {
            String? role = snapshot.data;
            // Navigate to the appropriate home page based on the user role
            if (role == 'Principal') {
              return PrincipalHomePage();
            } else if (role == 'Admin') {
              return AdminHomePage();
            } else if (role == 'Student') {
              return StudentHomePage();
            } else {
              // Handle edge case
              return Scaffold(
                body: Center(
                  child: Text("Unknown role"),
                ),
              );
            }
          } else {
            // Handle cases where no user role data is found
            return Scaffold(
                body: Center(
              child: Text("No user role found"),
            ));
          }
        });
  }
}
