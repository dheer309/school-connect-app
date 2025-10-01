import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:school_connect_app/screens/news_list.dart';
import 'package:school_connect_app/screens/calendar_page.dart';
import 'package:school_connect_app/screens/profile_page.dart';
import 'package:school_connect_app/utils/base_homepage.dart';
import 'package:school_connect_app/widgets/manage_students.dart';
import 'package:school_connect_app/widgets/manage_subjects.dart';
import 'package:school_connect_app/widgets/manage_admins.dart';
import 'package:school_connect_app/widgets/send_announcement.dart';

class PrincipalHomePage extends StatefulWidget {
  const PrincipalHomePage({super.key});

  @override
  State<PrincipalHomePage> createState() => _PrincipalHomePageState();
}

class _PrincipalHomePageState extends State<PrincipalHomePage> {
  int _selectedIndex = 0;
  final _user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return BaseHomePage(
      key: UniqueKey(),
      role: 'Principal',
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) {
        setState(() {
          _selectedIndex = index; // update the selected tab on bottom navbar
        });
      },
      // Navigation destinations on bottom navigation bar
      destinations: const <NavigationDestination>[
        NavigationDestination(
          selectedIcon: Icon(Icons.home),
          icon: Icon(Icons.home_outlined),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.newspaper),
          label: 'News',
        ),
        NavigationDestination(
          icon: Icon(Icons.calendar_month),
          label: 'Calendar',
        ),
        NavigationDestination(
          icon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
      // Pages corresponding to the navigation tabs
      pages: [
        Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Displaying the logged-in user's name
                  StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(_user?.uid)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const CircularProgressIndicator();
                      }
                      if (snapshot.hasError) {
                        return Text(
                            'Error: ${snapshot.error}'); // error message
                      }
                      if (!snapshot.hasData) {
                        return const Text('User not found');
                      }

                      // Extracts the user's full name from Firestore
                      final userData =
                          snapshot.data!.data() as Map<String, dynamic>;
                      final fullName = userData['fullname'];

                      return Text(
                        'Hello $fullName!', // personalized greeting
                        style:
                            Theme.of(context).textTheme.headlineLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).primaryColor,
                                ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  // Widgets for principal specific actions
                  SendAnnouncementWidget(senderRole: 'Principal'),
                  ManageAdminsWidget(),
                  ManageStudentsWidget(),
                  ManageSubjectsWidget(),
                ],
              ),
            ),
          ),
        ),
        NewsListPage(),
        CalendarPage(),
        ProfilePage(user: _user),
      ],
    );
  }
}
