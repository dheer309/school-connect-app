import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ForgotPasswordPage extends StatefulWidget {
  @override
  _ForgotPasswordPageState createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController _emailController = TextEditingController();
  String? errorMessage = '';

  Future<void> resetPassword() async {
    // Sends a password reset email
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: _emailController.text,
      );
      setState(() {
        errorMessage = 'Password reset email sent!';
      });
    } on FirebaseAuthException catch (e) {
      // Handle Firebase Auth errors
      setState(() {
        if (e.code == 'invalid-email') {
          errorMessage =
              'Please provide a valid email!'; // Invalid email formatting
        } else if (e.code == 'user-not-found') {
          errorMessage =
              'No user found with this email!'; // User not registered with email
        } else {
          errorMessage = e.message;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Forgot Password'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Input field for email
            TextField(
              controller: _emailController,
              decoration: InputDecoration(labelText: 'Email'),
            ),
            SizedBox(height: 20),
            // Display error or success message
            if (errorMessage != null && errorMessage!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Text(
                  errorMessage!,
                  style: TextStyle(
                    color: errorMessage == 'Password reset email sent!'
                        ? Colors.green
                        : Colors.red, // Green for success, red for errors
                  ),
                ),
              ),
            ElevatedButton(
              onPressed: resetPassword,
              child: Text('Reset Password'),
            ),
          ],
        ),
      ),
    );
  }
}
