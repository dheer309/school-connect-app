import 'package:flutter/material.dart';
import 'package:school_connect_app/auth/auth.dart';
import 'package:school_connect_app/screens/home_page.dart';
import 'package:school_connect_app/screens/login_page.dart';

class WidgetTree extends StatefulWidget {
  const WidgetTree({Key? key}) : super(key: key);

  @override
  State<WidgetTree> createState() => _WidgetTreeState();
}

class _WidgetTreeState extends State<WidgetTree> {
  @override
  Widget build(BuildContext context) {
    // Listen to the changes in the user's authentication state.
    return StreamBuilder(
        stream: Auth().authStateChanges,
        builder: (context, snapshot) {
          // If a user is currently signed in
          if (snapshot.hasData) {
            // Navigate to the HomePage
            return HomePage();
          } else {
            // If no user is signed in, navigate to the LoginPage
            return LoginPage();
          }
        });
  }
}
