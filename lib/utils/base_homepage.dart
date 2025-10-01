import 'package:flutter/material.dart';
import 'package:school_connect_app/auth/auth.dart';
import 'package:school_connect_app/screens/announcement_list_page.dart';
import 'package:school_connect_app/screens/login_page.dart';

class BaseHomePage extends StatefulWidget {
  final List<Widget> pages;
  final List<NavigationDestination> destinations;
  final String role;
  final int selectedIndex;
  final Function(int)? onDestinationSelected;

  const BaseHomePage({
    super.key,
    required this.pages,
    required this.destinations,
    required this.role,
    required this.selectedIndex,
    this.onDestinationSelected,
  });

  @override
  State<BaseHomePage> createState() => _BaseHomePageState();
}

class _BaseHomePageState extends State<BaseHomePage> {
  late int currentPageIndex;
  bool hasUnreadAnnouncements = false;

  @override
  void initState() {
    super.initState();
    currentPageIndex =
        widget.selectedIndex; // Initialize with the provided selected index
  }

  Future<void> signOut() async {
    // Sign out the current user
    await Auth().signOut();
    // Navigate to the login page and clear the navigation stack (clear all navigation history)
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("School Connect"),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.notifications,
                  color: Colors.amber,
                ),
                onPressed: () async {
                  // Navigate to announcement list page when the notification icon is pressed
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AnnouncementListPage(
                        role: widget
                            .role, // pass user role to the announcement list page (to determine which announcements to show)
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        onDestinationSelected: (int index) {
          if (widget.onDestinationSelected != null) {
            // Call the callback function for navigation changes
            widget.onDestinationSelected!(index);
          }
          setState(() {
            currentPageIndex = index; // Update the current page index
          });
        },
        indicatorColor: Colors.amber,
        selectedIndex: currentPageIndex,
        destinations: widget.destinations,
      ),
      body: IndexedStack(
        index:
            currentPageIndex, // Display the page corresponding to the current index
        children: widget.pages,
      ),
    );
  }
}
